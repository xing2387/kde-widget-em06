#!/usr/bin/env python3
"""
EM06 LTE Signal Monitor - AT Command Reader
Queries /dev/ttyUSB2 (or specified port) for signal quality metrics
and outputs a single JSON line to stdout.

Usage: python3 get_signal.py [/dev/ttyUSBx]
Output: {"rsrp":-75,"rsrq":-7,"rssi":-48,"sinr":19,"state":"NOCONN",
         "technology":"FDD LTE","band":"LTE BAND 1","plmn":"46001",
         "channel":100,"rat":"LTE","error":null}
"""

import os
import sys
import json
import time
import termios
import re
import signal as _signal

AT_PORT  = sys.argv[1] if len(sys.argv) > 1 else "/dev/ttyUSB2"
BAUD     = termios.B115200
TIMEOUT  = 2.0   # per-command read timeout (seconds)
MAX_TIME = 8     # SIGALRM overall script timeout (seconds)


# ── Timeout handler ────────────────────────────────────────────────────────────
def _alarm_handler(signum, frame):
    raise TimeoutError("script overall timeout")

_signal.signal(_signal.SIGALRM, _alarm_handler)
_signal.alarm(MAX_TIME)


# ── Port helpers ───────────────────────────────────────────────────────────────
def open_port(port: str) -> int:
    fd = os.open(port, os.O_RDWR | os.O_NOCTTY | os.O_NONBLOCK)
    attrs = termios.tcgetattr(fd)
    # cfmakeraw equivalent ─ clear all special processing
    attrs[0] &= ~(termios.IGNBRK | termios.BRKINT | termios.PARMRK |
                  termios.ISTRIP | termios.INLCR | termios.IGNCR |
                  termios.ICRNL | termios.IXON)
    attrs[1] &= ~termios.OPOST
    attrs[3] &= ~(termios.ECHO | termios.ECHONL | termios.ICANON |
                  termios.ISIG | termios.IEXTEN)
    attrs[2] &= ~(termios.CSIZE | termios.PARENB)
    attrs[2] |= termios.CS8 | termios.CREAD | termios.CLOCAL
    attrs[4] = BAUD
    attrs[5] = BAUD
    attrs[6][termios.VMIN]  = 0
    attrs[6][termios.VTIME] = 0
    termios.tcsetattr(fd, termios.TCSANOW, attrs)
    termios.tcflush(fd, termios.TCIOFLUSH)
    return fd


def drain(fd: int):
    """Discard any bytes already sitting in the receive buffer."""
    try:
        while os.read(fd, 512):
            pass
    except BlockingIOError:
        pass


def read_response(fd: int) -> str:
    """Read bytes until 'OK\\r' or 'ERROR\\r' appear, or TIMEOUT expires."""
    buf = b""
    deadline = time.monotonic() + TIMEOUT
    while time.monotonic() < deadline:
        try:
            chunk = os.read(fd, 512)
            buf += chunk
            if b"OK\r" in buf or b"ERROR\r" in buf:
                break
        except BlockingIOError:
            time.sleep(0.02)
    return buf.decode("ascii", errors="replace")


def send_at(fd: int, cmd: str, wait: float = 0.3) -> str:
    """Send an AT command and return the modem's response."""
    drain(fd)
    os.write(fd, (cmd + "\r\n").encode())
    time.sleep(wait)
    return read_response(fd)


# ── Response parsers ───────────────────────────────────────────────────────────
def parse_qeng_lte(text: str) -> dict | None:
    """
    Parse AT+QENG="servingcell" for LTE.

    Confirmed live output:
      +QENG: "servingcell","NOCONN","LTE","FDD",460,01,6063F16,326,
              100,1,5,5,7529,-75,-7,-48,19,-

    Field order (after "servingcell"):
      state, rat, duplex, mcc, mnc, cellID, pcid,
      earfcn, band_idx, ul_bw, dl_bw, tac,
      rsrp(dBm), rsrq(dB), rssi(dBm), sinr(dB)
    """
    pat = (
        r'\+QENG:\s*"servingcell",'
        r'"([^"]+)",'   # 1  state   (NOCONN/CONNECT)
        r'"([^"]+)",'   # 2  rat     (LTE)
        r'"([^"]+)",'   # 3  duplex  (FDD/TDD)
        r'(\w+),'       # 4  mcc
        r'(\w+),'       # 5  mnc
        r'(\w+),'       # 6  cellID (hex)
        r'(\d+),'       # 7  pcid
        r'(\d+),'       # 8  earfcn
        r'(\d+),'       # 9  freq_band_ind
        r'(\d+),'       # 10 ul_bandwidth
        r'(\d+),'       # 11 dl_bandwidth
        r'(\w+),'       # 12 tac
        r'(-?\d+),'     # 13 rsrp  (dBm)
        r'(-?\d+),'     # 14 rsrq  (dB)
        r'(-?\d+),'     # 15 rssi  (dBm)
        r'(-?\d+)'      # 16 sinr  (dB)
    )
    m = re.search(pat, text)
    if not m:
        return None
    return {
        "state":     m.group(1),
        "rat":       m.group(2),
        "duplex":    m.group(3),
        "mcc":       m.group(4),
        "mnc":       m.group(5),
        "band_idx":  int(m.group(9)),
        "rsrp":      int(m.group(13)),
        "rsrq":      int(m.group(14)),
        "rssi":      int(m.group(15)),
        "sinr":      int(m.group(16)),
    }


def parse_qnwinfo(text: str) -> dict | None:
    """
    Parse AT+QNWINFO.

    Confirmed live output:
      +QNWINFO: "FDD LTE","46001","LTE BAND 1",100
    """
    m = re.search(
        r'\+QNWINFO:\s*"([^"]+)","([^"]+)","([^"]+)",(\d+)',
        text
    )
    if not m:
        return None
    return {
        "technology": m.group(1),
        "plmn":       m.group(2),
        "band":       m.group(3),
        "channel":    int(m.group(4)),
    }


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    result = {
        "rsrp":       -999,
        "rsrq":       -999,
        "rssi":       -999,
        "sinr":       -999,
        "state":      "---",
        "rat":        "---",
        "duplex":     "---",
        "technology": "---",
        "band":       "---",
        "plmn":       "---",
        "channel":    0,
        "error":      None,
    }

    try:
        fd = open_port(AT_PORT)

        # Sync / wake the modem
        send_at(fd, "AT", wait=0.2)

        # Primary data: serving cell (rsrp/rsrq/rssi/sinr + state)
        resp = send_at(fd, 'AT+QENG="servingcell"', wait=0.8)
        qeng = parse_qeng_lte(resp)
        if qeng:
            result.update(qeng)

        # Network info: technology label + operator PLMN + band name
        resp = send_at(fd, "AT+QNWINFO", wait=0.5)
        nwinfo = parse_qnwinfo(resp)
        if nwinfo:
            result["technology"] = nwinfo["technology"]
            result["band"]       = nwinfo["band"]
            result["plmn"]       = nwinfo["plmn"]
            result["channel"]    = nwinfo["channel"]

        os.close(fd)
        _signal.alarm(0)   # cancel timeout

    except TimeoutError:
        result["error"] = "timeout"
    except PermissionError:
        result["error"] = f"permission denied: {AT_PORT}"
    except FileNotFoundError:
        result["error"] = f"port not found: {AT_PORT}"
    except OSError as e:
        result["error"] = str(e)

    print(json.dumps(result))


if __name__ == "__main__":
    main()
