#!/usr/bin/env python3
import sys
import os
import re
import json

def get_default_iface():
    try:
        with os.popen("ip -4 route show default 2>/dev/null") as p:
            out = p.read().strip()
            m = re.search(r"dev\s+([^\s]+)", out)
            if m:
                return m.group(1)
    except Exception:
        pass

    try:
        if os.path.exists("/proc/net/route"):
            with open("/proc/net/route", "r") as f:
                for line in f:
                    parts = line.strip().split()
                    if len(parts) >= 2 and parts[1] == "00000000":
                        return parts[0]
    except Exception:
        pass

    return "none"

def is_modem_iface(iface):
    if not iface or iface == "none":
        return False
    patterns = [r"^enx", r"^wwan", r"^usb", r"^rmnet", r"^cdc", r"^pdp", r"^ppp"]
    for pat in patterns:
        if re.search(pat, iface) and "wlan" not in iface:
            return True

    try:
        driver_link = os.readlink(f"/sys/class/net/{iface}/device/driver")
        driver = os.path.basename(driver_link).lower()
        if any(d in driver for d in ["qmi", "cdc", "rndis", "option", "mbim", "usb"]):
            return True
    except Exception:
        pass

    return False

def get_all_modem_ifaces():
    modems = []
    try:
        if os.path.exists("/sys/class/net"):
            for iface in os.listdir("/sys/class/net"):
                if iface == "lo" or "wlan" in iface:
                    continue
                if is_modem_iface(iface):
                    modems.append(iface)
    except Exception:
        pass
    return modems

def main():
    config_iface = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] else "auto"
    default_iface = get_default_iface()
    all_modems = get_all_modem_ifaces()

    target_iface = "none"
    status = "NO_MODEM"

    if config_iface != "auto":
        if os.path.exists(f"/sys/class/net/{config_iface}"):
            target_iface = config_iface
            if default_iface == config_iface or default_iface == "none":
                status = "MODEM_ACTIVE"
            else:
                status = "MODEM_INACTIVE_ROUTE"
        else:
            status = "NO_MODEM"
    else:
        if is_modem_iface(default_iface):
            target_iface = default_iface
            status = "MODEM_ACTIVE"
        elif len(all_modems) > 0:
            target_iface = all_modems[0]
            status = "MODEM_INACTIVE_ROUTE"
        else:
            target_iface = "none"
            status = "NO_MODEM"

    rx_bytes = 0
    tx_bytes = 0

    if status == "MODEM_ACTIVE" and target_iface != "none":
        try:
            with open(f"/sys/class/net/{target_iface}/statistics/rx_bytes") as f:
                rx_bytes = int(f.read().strip())
            with open(f"/sys/class/net/{target_iface}/statistics/tx_bytes") as f:
                tx_bytes = int(f.read().strip())
        except Exception:
            rx_bytes = 0
            tx_bytes = 0

    result = {
        "rx_bytes": rx_bytes,
        "tx_bytes": tx_bytes,
        "target_iface": target_iface,
        "status": status,
        "default_iface": default_iface
    }

    print(json.dumps(result))

if __name__ == "__main__":
    main()
