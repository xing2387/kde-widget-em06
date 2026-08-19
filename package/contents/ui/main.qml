import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore

Item {
    id: root

    // ════════════════════════════════════════════════════════════
    //  Theme & Design tokens for Popup / Desktop Widget
    // ════════════════════════════════════════════════════════════
    readonly property bool isDarkTheme: plasmoid.configuration.fullThemeStyle === 0
    readonly property color cBg:     isDarkTheme ? "#0d1117" : "#f6f8fa"
    readonly property color cCard:   isDarkTheme ? "#161b22" : "#ffffff"
    readonly property color cBorder: isDarkTheme ? "#30363d" : "#d0d7de"
    readonly property color cText:   isDarkTheme ? "#e6edf3" : "#1f2328"
    readonly property color cMuted:  isDarkTheme ? "#8b949e" : "#656d76"

    readonly property color cAccent: "#00d4aa"
    readonly property color cAmber:  "#ff9500"
    readonly property color cGood:   "#2ed573"
    readonly property color cFair:   "#ffd32a"
    readonly property color cPoor:   "#ff4757"

    // ════════════════════════════════════════════════════════════
    //  Signal state
    // ════════════════════════════════════════════════════════════
    property int    rsrp:        -999
    property int    rsrq:        -999
    property int    rssi:        -999
    property int    sinr:        -999
    property string modemState:  "---"
    property string rat:         "---"
    property string duplex:      "---"
    property string technology:  "---"
    property string band:        "---"
    property string plmn:        "---"
    property int    channel:     0
    property string signalError: ""
    property bool   signalBusy:  false

    // ════════════════════════════════════════════════════════════
    //  Speed / traffic state
    // ════════════════════════════════════════════════════════════
    property real rxBytes:    -1
    property real txBytes:    -1
    property real rxSpeed:    0
    property real txSpeed:    0
    property var  rxHistory:  []
    property var  txHistory:  []
    readonly property int maxHistory: 60

    // session totals
    property real rxSessionStart: -1
    property real txSessionStart: -1
    property real rxSession:      0
    property real txSession:      0

    // daily / monthly (persisted)
    property real rxToday: 0
    property real txToday: 0
    property real rxMonth: 0
    property real txMonth: 0

    property string activeIface:  ""
    property string defaultIface: "none"
    property string modemStatus:  "MODEM_ACTIVE"

    // Panel orientation helper: 0=Auto, 1=Horizontal, 2=Vertical
    readonly property bool isPanelVertical: plasmoid.configuration.panelOrientation === 2 ||
        (plasmoid.configuration.panelOrientation === 0 && plasmoid.formFactor === Plasmoid.Vertical)

    // ════════════════════════════════════════════════════════════
    //  Helper functions
    // ════════════════════════════════════════════════════════════
    function fmtBytes(b) {
        if (b < 0)          return "---"
        if (b < 1024)       return b.toFixed(0)          + " B"
        if (b < 1048576)    return (b/1024).toFixed(1)   + " KB"
        if (b < 1073741824) return (b/1048576).toFixed(1)+ " MB"
        return (b/1073741824).toFixed(2) + " GB"
    }
    function fmtSpeed(bps) {
        if (bps <= 0)         return "0 B/s"
        if (bps < 1024)       return bps.toFixed(0)          + " B/s"
        if (bps < 1048576)    return (bps/1024).toFixed(1)   + " KB/s"
        if (bps < 1073741824) return (bps/1048576).toFixed(1)+ " MB/s"
        return (bps/1073741824).toFixed(2) + " GB/s"
    }
    function sigBars(v) {
        if (v <= -999) return 0
        if (v >= -80)  return 5
        if (v >= -90)  return 4
        if (v >= -100) return 3
        if (v >= -110) return 2
        return 1
    }
    function sigColor(bars) {
        if (plasmoid.configuration.panelCustomSignalColors) {
            if (bars >= 4) return plasmoid.configuration.panelColorGood || cGood
            if (bars >= 3) return plasmoid.configuration.panelColorFair || cFair
            if (bars >= 1) return plasmoid.configuration.panelColorPoor || cPoor
            return plasmoid.configuration.panelColorMuted || cMuted
        }
        if (bars >= 4) return cGood
        if (bars >= 3) return cFair
        if (bars >= 1) return cPoor
        return cMuted
    }
    function sigMutedColor() {
        if (plasmoid.configuration.panelCustomSignalColors) {
            return plasmoid.configuration.panelColorMuted || cMuted
        }
        return Qt.rgba(1,1,1,0.18)
    }

    function getPanelTextColor() {
        if (plasmoid.configuration.panelTextColorMode === 1 && plasmoid.configuration.panelTextColor !== "") {
            return plasmoid.configuration.panelTextColor
        }
        return PlasmaCore.Theme.textColor
    }

    function getTxColor() {
        if (plasmoid.configuration.panelCustomArrowColors && plasmoid.configuration.panelColorTx !== "") {
            return plasmoid.configuration.panelColorTx
        }
        return cAmber
    }

    function getRxColor() {
        if (plasmoid.configuration.panelCustomArrowColors && plasmoid.configuration.panelColorRx !== "") {
            return plasmoid.configuration.panelColorRx
        }
        return cAccent
    }

    function parseFormat(fmt, isSpeed) {
        if (!fmt) return ""
        var s = fmt
        if (isSpeed) {
            var txStr = fmtSpeed(txSpeed >= 0 ? txSpeed : 0)
            var rxStr = fmtSpeed(rxSpeed >= 0 ? rxSpeed : 0)
            var totStr = fmtSpeed((txSpeed >= 0 ? txSpeed : 0) + (rxSpeed >= 0 ? rxSpeed : 0))
            s = s.replace(/\$\(tx\)/g, txStr).replace(/%u/g, txStr)
                 .replace(/\$\(rx\)/g, rxStr).replace(/%d/g, rxStr)
                 .replace(/\$\(total\)/g, totStr).replace(/%t/g, totStr)
        } else {
            var type = plasmoid.configuration.panelUsageType
            var uTx = type === 1 ? txMonth : (type === 2 ? txSession : txToday)
            var uRx = type === 1 ? rxMonth : (type === 2 ? rxSession : rxToday)

            s = s.replace(/\$\(tx\)/g, fmtBytes(uTx)).replace(/%u/g, fmtBytes(uTx))
                 .replace(/\$\(rx\)/g, fmtBytes(uRx)).replace(/%d/g, fmtBytes(uRx))
                 .replace(/\$\(total\)/g, fmtBytes(uTx + uRx)).replace(/%t/g, fmtBytes(uTx + uRx))
                 .replace(/\$\(today_tx\)/g, fmtBytes(txToday))
                 .replace(/\$\(today_rx\)/g, fmtBytes(rxToday))
                 .replace(/\$\(today_total\)/g, fmtBytes(txToday + rxToday))
                 .replace(/\$\(month_tx\)/g, fmtBytes(txMonth))
                 .replace(/\$\(month_rx\)/g, fmtBytes(rxMonth))
                 .replace(/\$\(month_total\)/g, fmtBytes(txMonth + rxMonth))
                 .replace(/\$\(session_tx\)/g, fmtBytes(txSession))
                 .replace(/\$\(session_rx\)/g, fmtBytes(rxSession))
                 .replace(/\$\(session_total\)/g, fmtBytes(txSession + rxSession))
        }
        return s
    }

    function rsrpPct(v) { return v <= -999 ? 0 : Math.max(0, Math.min(100, (v+120)*2)) }
    function rsrqPct(v) { return v <= -999 ? 0 : Math.max(0, Math.min(100, (v+20)/17*100)) }
    function sinrPct(v) { return v <= -999 ? 0 : Math.max(0, Math.min(100, (v+20)/50*100)) }
    function rssiPct(v) { return v <= -999 ? 0 : Math.max(0, Math.min(100, (v+100)*2)) }
    function metricColor(pct) {
        if (pct >= 65) return cGood
        if (pct >= 35) return cFair
        return cPoor
    }
    function qualLabel(bars) {
        var l = ["无信号","极弱","较弱","一般","良好","优秀"]
        return l[Math.max(0,Math.min(5,bars))]
    }

    // ════════════════════════════════════════════════════════════
    //  Startup
    // ════════════════════════════════════════════════════════════
    property string scriptPath: ""
    property string speedScriptPath: ""

    Component.onCompleted: {
        scriptPath = Qt.resolvedUrl("../scripts/get_signal.py")
                       .toString().replace("file://", "")
        speedScriptPath = Qt.resolvedUrl("../scripts/get_speed.py")
                           .toString().replace("file://", "")
        _initUsage()
        signalTimer.triggered()
        speedTimer.triggered()
    }

    function _initUsage() {
        var today = Qt.formatDate(new Date(), "yyyy-MM-dd")
        var month = Qt.formatDate(new Date(), "yyyy-MM")
        if (plasmoid.configuration.usageSavedDate !== today) {
            plasmoid.configuration.usageRxToday   = "0"
            plasmoid.configuration.usageTxToday   = "0"
            plasmoid.configuration.usageSavedDate = today
            rxToday = 0; txToday = 0
        } else {
            rxToday = parseFloat(plasmoid.configuration.usageRxToday) || 0
            txToday = parseFloat(plasmoid.configuration.usageTxToday) || 0
        }
        if (plasmoid.configuration.usageSavedMonth !== month) {
            plasmoid.configuration.usageRxMonth    = "0"
            plasmoid.configuration.usageTxMonth    = "0"
            plasmoid.configuration.usageSavedMonth = month
            rxMonth = 0; txMonth = 0
        } else {
            rxMonth = parseFloat(plasmoid.configuration.usageRxMonth) || 0
            txMonth = parseFloat(plasmoid.configuration.usageTxMonth) || 0
        }
    }

    // ════════════════════════════════════════════════════════════
    //  DataSource – signal
    // ════════════════════════════════════════════════════════════
    PlasmaCore.DataSource {
        id: signalDS
        engine: "executable"
        connectedSources: []
        onNewData: function(src, d) {
            disconnectSource(src)
            root.signalBusy = false
            var out = (d["stdout"] || "").trim()
            if (!out) return
            try {
                var info = JSON.parse(out)
                root.rsrp       = (info.rsrp  !== undefined) ? info.rsrp  : -999
                root.rsrq       = (info.rsrq  !== undefined) ? info.rsrq  : -999
                root.rssi       = (info.rssi  !== undefined) ? info.rssi  : -999
                root.sinr       = (info.sinr  !== undefined) ? info.sinr  : -999
                root.modemState = info.state      || "---"
                root.rat        = info.rat         || "---"
                root.duplex     = info.duplex      || "---"
                root.technology = info.technology  || "---"
                root.band       = info.band        || "---"
                root.plmn       = info.plmn        || "---"
                root.channel    = info.channel     || 0
                root.signalError = info.error      || ""
            } catch(e) { root.signalError = "parse error" }
        }
    }

    Timer {
        id: signalTimer
        interval: plasmoid.configuration.signalRefreshInterval
        running: true; repeat: true
        onTriggered: {
            if (root.signalBusy || !root.scriptPath) return
            root.signalBusy = true
            signalDS.connectSource(
                "python3 " + root.scriptPath + " " + plasmoid.configuration.atPort)
        }
    }

    Plasmoid.toolTipMainText: "EM06 4G 信号与流量监控"
    Plasmoid.toolTipSubText: root.modemStatus === "MODEM_ACTIVE"
                             ? ("4G 接口: " + (root.activeIface && root.activeIface !== "none" ? root.activeIface : "就绪") + " | RSRP: " + (root.rsrp > -999 ? root.rsrp + " dBm" : "查询中"))
                             : (root.modemStatus === "NO_MODEM"
                                ? ("未检测到 4G 模组网卡 (auto 出口网卡: " + root.defaultIface + "，已暂停统计)")
                                : ("非 4G 上网 (auto 出口网卡: " + root.defaultIface + "，4G 接口: " + root.activeIface + "，已暂停统计)"))

    // ════════════════════════════════════════════════════════════
    //  DataSource – network speed
    // ════════════════════════════════════════════════════════════
    PlasmaCore.DataSource {
        id: speedDS
        engine: "executable"
        connectedSources: []
        onNewData: function(src, d) {
            disconnectSource(src)
            var out = (d["stdout"] || "").trim()
            if (!out) return
            try {
                var info = JSON.parse(out)
                var newRx = info.rx_bytes || 0
                var newTx = info.tx_bytes || 0
                root.activeIface  = info.target_iface || ""
                root.modemStatus  = info.status || "NO_MODEM"
                root.defaultIface = info.default_iface || "none"

                if (root.modemStatus !== "MODEM_ACTIVE") {
                    root.rxSpeed = 0
                    root.txSpeed = 0
                    root.rxBytes = -1
                    root.txBytes = -1
                    return
                }

                if (root.rxBytes < 0) {
                    root.rxBytes = newRx; root.txBytes = newTx
                    root.rxSessionStart = newRx; root.txSessionStart = newTx
                    return
                }
                var dRx = Math.max(0, newRx - root.rxBytes)
                var dTx = Math.max(0, newTx - root.txBytes)
                root.rxSpeed = dRx; root.txSpeed = dTx
                root.rxToday += dRx; root.txToday += dTx
                root.rxMonth += dRx; root.txMonth += dTx
                root.rxSession = newRx - root.rxSessionStart
                root.txSession = newTx - root.txSessionStart
                root.rxBytes = newRx; root.txBytes = newTx
                plasmoid.configuration.usageRxToday = root.rxToday.toString()
                plasmoid.configuration.usageTxToday = root.txToday.toString()
                plasmoid.configuration.usageRxMonth = root.rxMonth.toString()
                plasmoid.configuration.usageTxMonth = root.txMonth.toString()
                var rh = root.rxHistory.slice(); rh.push(dRx)
                var th = root.txHistory.slice(); th.push(dTx)
                if (rh.length > root.maxHistory) rh.shift()
                if (th.length > root.maxHistory) th.shift()
                root.rxHistory = rh; root.txHistory = th
            } catch(e) {}
        }
    }

    Timer {
        id: speedTimer
        interval: 1000; running: true; repeat: true
        onTriggered: {
            if (!root.speedScriptPath) return
            var iface = plasmoid.configuration.networkInterface || "auto"
            speedDS.connectSource("python3 " + root.speedScriptPath + " " + iface)
        }
    }

    // ════════════════════════════════════════════════════════════
    //  COMPACT REPRESENTATION (TASKBAR / PANEL)
    // ════════════════════════════════════════════════════════════
    Plasmoid.compactRepresentation: Item {
        id: compactRoot

        readonly property real contentWidth: mainPanelLoader.item ? mainPanelLoader.item.implicitWidth : 0
        readonly property real contentHeight: mainPanelLoader.item ? mainPanelLoader.item.implicitHeight : 0

        readonly property real autoWidth: Math.max(30, contentWidth + 16)
        readonly property real autoHeight: Math.max(24, contentHeight + 8)

        readonly property real finalWidth: plasmoid.configuration.panelCustomWidth
                                           ? Math.max(plasmoid.configuration.panelWidthValue, autoWidth)
                                           : autoWidth

        readonly property real finalHeight: plasmoid.configuration.panelCustomHeight
                                            ? Math.max(plasmoid.configuration.panelHeightValue, autoHeight)
                                            : autoHeight

        implicitWidth: finalWidth
        implicitHeight: finalHeight

        Layout.minimumWidth: root.isPanelVertical ? -1 : finalWidth
        Layout.preferredWidth: root.isPanelVertical ? -1 : finalWidth
        Layout.minimumHeight: root.isPanelVertical ? finalHeight : -1
        Layout.preferredHeight: root.isPanelVertical ? finalHeight : -1

        MouseArea {
            anchors.fill: parent
            onClicked: plasmoid.expanded = !plasmoid.expanded
        }

        Loader {
            id: mainPanelLoader
            anchors.centerIn: parent
            sourceComponent: root.isPanelVertical ? verticalPanelComp : horizontalPanelComp
        }

        Component {
            id: horizontalPanelComp
            Row {
                id: hLayout
                spacing: plasmoid.configuration.panelSpacing
                anchors.verticalCenter: parent.verticalCenter

                Loader { active: plasmoid.configuration.panelShowSignal; sourceComponent: signalBarsComp; anchors.verticalCenter: parent.verticalCenter }
                Loader { active: plasmoid.configuration.panelShowSpeed; sourceComponent: speedComp; anchors.verticalCenter: parent.verticalCenter }
                Loader { active: plasmoid.configuration.panelShowUsage; sourceComponent: usageComp; anchors.verticalCenter: parent.verticalCenter }
            }
        }

        Component {
            id: verticalPanelComp
            Column {
                id: vLayout
                spacing: plasmoid.configuration.panelSpacing
                anchors.horizontalCenter: parent.horizontalCenter

                Loader { active: plasmoid.configuration.panelShowSignal; sourceComponent: signalBarsComp; anchors.horizontalCenter: parent.horizontalCenter }
                Loader { active: plasmoid.configuration.panelShowSpeed; sourceComponent: speedComp; anchors.horizontalCenter: parent.horizontalCenter }
                Loader { active: plasmoid.configuration.panelShowUsage; sourceComponent: usageComp; anchors.horizontalCenter: parent.horizontalCenter }
            }
        }

        // ── Sub-components for panel items ───────────────────
        Component {
            id: signalBarsComp
            Row {
                id: compactBars
                spacing: 2
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: 5
                    Rectangle {
                        property int bw: plasmoid.configuration.panelBarWidth
                        property int bh: plasmoid.configuration.panelBarHeight
                        width: bw
                        height: Math.max(3, Math.round(bh * (0.33 + index * 0.167)))
                        radius: 1
                        anchors.bottom: compactBars.bottom
                        color: index < root.sigBars(root.rsrp)
                               ? root.sigColor(root.sigBars(root.rsrp))
                               : root.sigMutedColor()
                        Behavior on color { ColorAnimation { duration: 400 } }
                    }
                }
            }
        }

        Component {
            id: speedComp
            Item {
                property real dynamicW: speedInnerCol.visible ? speedInnerCol.implicitWidth : speedSingleText.implicitWidth
                implicitWidth: plasmoid.configuration.panelFixedWidth ? Math.max(plasmoid.configuration.panelSpeedWidth, dynamicW) : dynamicW
                implicitHeight: speedInnerCol.visible ? speedInnerCol.implicitHeight : speedSingleText.implicitHeight
                anchors.verticalCenter: parent.verticalCenter

                // Alignment helper: 0=Left, 1=Center, 2=Right
                property int speedAlign: plasmoid.configuration.panelSpeedAlign

                Column {
                    id: speedInnerCol
                    visible: plasmoid.configuration.panelSpeedLayout === 1
                    spacing: 1
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.speedAlign === 0 ? parent.left : undefined
                    anchors.horizontalCenter: parent.speedAlign === 1 ? parent.horizontalCenter : undefined
                    anchors.right: parent.speedAlign === 2 ? parent.right : undefined

                    Row {
                        spacing: 3
                        Text { text:"▲"; color: root.getTxColor(); font.pixelSize: Math.max(6, plasmoid.configuration.panelFontSize - 1); font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: root.fmtSpeed(root.txSpeed); color: root.getPanelTextColor(); font.pixelSize: plasmoid.configuration.panelFontSize; font.family: "monospace" }
                    }
                    Row {
                        spacing: 3
                        Text { text:"▼"; color: root.getRxColor(); font.pixelSize: Math.max(6, plasmoid.configuration.panelFontSize - 1); font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: root.fmtSpeed(root.rxSpeed); color: root.getPanelTextColor(); font.pixelSize: plasmoid.configuration.panelFontSize; font.family: "monospace" }
                    }
                }

                Text {
                    id: speedSingleText
                    visible: plasmoid.configuration.panelSpeedLayout !== 1
                    text: root.parseFormat(plasmoid.configuration.panelSpeedFormat, true)
                    color: root.getPanelTextColor()
                    font.pixelSize: plasmoid.configuration.panelFontSize
                    font.family: "monospace"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.speedAlign === 0 ? parent.left : undefined
                    anchors.horizontalCenter: parent.speedAlign === 1 ? parent.horizontalCenter : undefined
                    anchors.right: parent.speedAlign === 2 ? parent.right : undefined
                }
            }
        }

        Component {
            id: usageComp
            Item {
                property real dynamicW: usageInnerCol.visible ? usageInnerCol.implicitWidth : usageSingleText.implicitWidth
                implicitWidth: plasmoid.configuration.panelFixedWidth ? Math.max(plasmoid.configuration.panelUsageWidth, dynamicW) : dynamicW
                implicitHeight: usageInnerCol.visible ? usageInnerCol.implicitHeight : usageSingleText.implicitHeight
                anchors.verticalCenter: parent.verticalCenter

                // Alignment helper: 0=Left, 1=Center, 2=Right
                property int usageAlign: plasmoid.configuration.panelUsageAlign

                Column {
                    id: usageInnerCol
                    visible: plasmoid.configuration.panelUsageLayout === 1
                    spacing: 1
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.usageAlign === 0 ? parent.left : undefined
                    anchors.horizontalCenter: parent.usageAlign === 1 ? parent.horizontalCenter : undefined
                    anchors.right: parent.usageAlign === 2 ? parent.right : undefined

                    property real curTx: plasmoid.configuration.panelUsageType === 1 ? root.txMonth : (plasmoid.configuration.panelUsageType === 2 ? root.txSession : root.txToday)
                    property real curRx: plasmoid.configuration.panelUsageType === 1 ? root.rxMonth : (plasmoid.configuration.panelUsageType === 2 ? root.rxSession : root.rxToday)

                    Row {
                        spacing: 3
                        Text { text:"▲"; color: root.getTxColor(); font.pixelSize: Math.max(6, plasmoid.configuration.panelFontSize - 1); font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: root.fmtBytes(usageInnerCol.curTx); color: root.getPanelTextColor(); font.pixelSize: plasmoid.configuration.panelFontSize; font.family: "monospace" }
                    }
                    Row {
                        spacing: 3
                        Text { text:"▼"; color: root.getRxColor(); font.pixelSize: Math.max(6, plasmoid.configuration.panelFontSize - 1); font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: root.fmtBytes(usageInnerCol.curRx); color: root.getPanelTextColor(); font.pixelSize: plasmoid.configuration.panelFontSize; font.family: "monospace" }
                    }
                }

                Text {
                    id: usageSingleText
                    visible: plasmoid.configuration.panelUsageLayout !== 1
                    text: root.parseFormat(plasmoid.configuration.panelUsageFormat, false)
                    color: root.getPanelTextColor()
                    font.pixelSize: plasmoid.configuration.panelFontSize
                    font.family: "monospace"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.usageAlign === 0 ? parent.left : undefined
                    anchors.horizontalCenter: parent.usageAlign === 1 ? parent.horizontalCenter : undefined
                    anchors.right: parent.usageAlign === 2 ? parent.right : undefined
                }
            }
        }
    }

    // ════════════════════════════════════════════════════════════
    //  FULL REPRESENTATION (POPUP WINDOW / DESKTOP WIDGET)
    // ════════════════════════════════════════════════════════════
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Plasmoid.fullRepresentation: Item {
        Layout.minimumWidth:   360
        Layout.preferredWidth: 400
        Layout.minimumHeight:  520
        Layout.preferredHeight: 580

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(root.cBg.r, root.cBg.g, root.cBg.b, plasmoid.configuration.fullBgOpacity / 100.0)
            border.color: root.cBorder
            border.width: plasmoid.configuration.fullShowBorder ? 1 : 0
            radius: 12
        }

        Flickable {
            anchors { fill: parent; margins: 1 }
            clip: true
            contentHeight: mainCol.implicitHeight + 24
            contentWidth: width

            Column {
                id: mainCol
                width: parent.width
                spacing: 0

                // ── Header ──────────────────────────────────────
                Item {
                    width: parent.width
                    height: 72

                    // Top accent stripe
                    Rectangle {
                        anchors { top: parent.top; left: parent.left; right: parent.right }
                        height: 3; color: root.cAccent; radius: 2
                    }

                    Row {
                        anchors {
                            left: parent.left; right: parent.right
                            verticalCenter: parent.verticalCenter
                            leftMargin: 20; rightMargin: 16
                        }
                        spacing: 12

                        // Signal bars (large)
                        Row {
                            id: headerBars
                            spacing: 3
                            anchors.verticalCenter: parent.verticalCenter
                            Repeater {
                                model: 5
                                Rectangle {
                                    property int bars: root.sigBars(root.rsrp)
                                    width: 5; height: 8 + index * 5; radius: 1
                                    anchors.bottom: headerBars.bottom
                                    color: index < bars ? root.sigColor(bars) : Qt.rgba(1,1,1,0.15)
                                    Behavior on color { ColorAnimation { duration: 500 } }
                                }
                            }
                        }

                        // Model + tech
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text {
                                text: "EM06-E  " + root.technology
                                color: root.cText; font.pixelSize: plasmoid.configuration.fullHeaderFontSize; font.bold: true
                            }
                            Text {
                                text: root.band + (root.plmn !== "---" ? "  ·  " + root.plmn : "")
                                color: root.cMuted; font.pixelSize: Math.max(8, plasmoid.configuration.fullHeaderFontSize - 4)
                            }
                        }

                        Item { width: 1; Layout.fillWidth: true }

                        // State indicator
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            Rectangle {
                                width: 10; height: 10; radius: 5
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: root.modemState === "CONNECT" ? root.cGood
                                     : root.modemState === "NOCONN"  ? root.cAmber
                                     : root.cMuted
                                Behavior on color { ColorAnimation { duration: 400 } }
                            }
                            Text {
                                text: root.modemState; color: root.cMuted; font.pixelSize: Math.max(8, plasmoid.configuration.fullHeaderFontSize - 6)
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }
                    }
                }

                // Error banner
                Rectangle {
                    visible: root.signalError !== ""
                    width: parent.width; height: visible ? 28 : 0
                    color: Qt.rgba(1,0.27,0.34,0.2)
                    Text {
                        anchors.centerIn: parent
                        text: "⚠  " + root.signalError
                        color: root.cPoor; font.pixelSize: plasmoid.configuration.fullBodyFontSize
                    }
                }

                // 4G Modem & Routing Status Banner
                Rectangle {
                    visible: root.modemStatus !== "MODEM_ACTIVE"
                    width: parent.width - 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: visible ? 32 : 0
                    radius: 6
                    color: root.modemStatus === "NO_MODEM" ? Qt.rgba(1, 0.27, 0.34, 0.15) : Qt.rgba(1, 0.58, 0, 0.15)
                    border.color: root.modemStatus === "NO_MODEM" ? root.cPoor : root.cAmber
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: root.modemStatus === "NO_MODEM" ? "⚠" : "ℹ"
                            color: root.modemStatus === "NO_MODEM" ? root.cPoor : root.cAmber
                            font.pixelSize: plasmoid.configuration.fullBodyFontSize
                        }
                        Text {
                            text: root.modemStatus === "NO_MODEM"
                                  ? ("未检测到 4G 模组网卡 (auto 检测到默认出口: " + root.defaultIface + "，已暂停流量统计)")
                                  : ("非 4G 上网 (auto 检测到默认出口网卡: " + root.defaultIface + "，4G 流量已暂停统计)")
                            color: root.modemStatus === "NO_MODEM" ? root.cPoor : root.cAmber
                            font.pixelSize: Math.max(9, plasmoid.configuration.fullBodyFontSize - 1)
                            font.bold: true
                        }
                    }
                }

                Item { width: 1; height: 8 }

                // ── Signal Quality Card ──────────────────────────
                Card {
                    width: parent.width - 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    cCard: root.cCard
                    cBorder: root.cBorder
                    showBorder: plasmoid.configuration.fullShowBorder
                    bgOpacity: plasmoid.configuration.fullBgOpacity / 100.0

                    Column {
                        width: parent.width
                        spacing: 12

                        Row {
                            spacing: 8
                            Text { text: "📶"; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: "信号质量"; color: root.cText; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                            Item { width: 8 }
                            Text {
                                text: root.qualLabel(root.sigBars(root.rsrp))
                                color: root.sigColor(root.sigBars(root.rsrp))
                                font.pixelSize: Math.max(8, plasmoid.configuration.fullCardTitleFontSize - 1); font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Rectangle { visible: plasmoid.configuration.fullShowBorder; width: parent.width; height: 1; color: root.cBorder; opacity: 0.5 }

                        MetricBar {
                            width: parent.width
                            label: "RSRP"; value: root.rsrp; unit: "dBm"; pct: root.rsrpPct(root.rsrp)
                            fontSize: plasmoid.configuration.fullBodyFontSize; barHeight: plasmoid.configuration.fullMetricBarHeight
                            cMuted: root.cMuted; cGood: root.cGood; cFair: root.cFair; cPoor: root.cPoor; cText: root.cText
                        }
                        MetricBar {
                            width: parent.width
                            label: "RSRQ"; value: root.rsrq; unit: "dB";  pct: root.rsrqPct(root.rsrq)
                            fontSize: plasmoid.configuration.fullBodyFontSize; barHeight: plasmoid.configuration.fullMetricBarHeight
                            cMuted: root.cMuted; cGood: root.cGood; cFair: root.cFair; cPoor: root.cPoor; cText: root.cText
                        }
                        MetricBar {
                            width: parent.width
                            label: "SINR"; value: root.sinr; unit: "dB";  pct: root.sinrPct(root.sinr)
                            fontSize: plasmoid.configuration.fullBodyFontSize; barHeight: plasmoid.configuration.fullMetricBarHeight
                            cMuted: root.cMuted; cGood: root.cGood; cFair: root.cFair; cPoor: root.cPoor; cText: root.cText
                        }
                        MetricBar {
                            width: parent.width
                            label: "RSSI"; value: root.rssi; unit: "dBm"; pct: root.rssiPct(root.rssi)
                            fontSize: plasmoid.configuration.fullBodyFontSize; barHeight: plasmoid.configuration.fullMetricBarHeight
                            cMuted: root.cMuted; cGood: root.cGood; cFair: root.cFair; cPoor: root.cPoor; cText: root.cText
                        }
                    }
                }

                Item { width: 1; height: 10 }

                // ── Network Speed Card ───────────────────────────
                Card {
                    width: parent.width - 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    cCard: root.cCard
                    cBorder: root.cBorder
                    showBorder: plasmoid.configuration.fullShowBorder
                    bgOpacity: plasmoid.configuration.fullBgOpacity / 100.0

                    Column {
                        width: parent.width
                        spacing: 12

                        Row {
                            spacing: 8
                            Text { text: "⚡"; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: "实时网速"; color: root.cText; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                            Item { width: 4 }
                            Text {
                                text: plasmoid.configuration.networkInterface === "auto"
                                      ? (root.activeIface ? root.activeIface + " (auto)" : "auto")
                                      : plasmoid.configuration.networkInterface
                                color: root.cMuted; font.pixelSize: Math.max(8, plasmoid.configuration.fullBodyFontSize - 1); font.family: "monospace"
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideMiddle
                            }
                        }

                        Rectangle { visible: plasmoid.configuration.fullShowBorder; width: parent.width; height: 1; color: root.cBorder; opacity: 0.5 }

                        Row {
                            width: parent.width

                            Column {
                                width: parent.width / 2
                                spacing: 4
                                Text { text: "▲ 上行"; color: root.cAmber; font.pixelSize: plasmoid.configuration.fullBodyFontSize; anchors.horizontalCenter: parent.horizontalCenter }
                                Text {
                                    text: root.fmtSpeed(root.txSpeed)
                                    color: root.cText; font.pixelSize: plasmoid.configuration.fullSpeedValueFontSize; font.bold: true; font.family: "monospace"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }

                            Rectangle { visible: plasmoid.configuration.fullShowBorder; width: 1; height: 50; color: root.cBorder; anchors.verticalCenter: parent.verticalCenter }

                            Column {
                                width: parent.width / 2
                                spacing: 4
                                Text { text: "▼ 下行"; color: root.cAccent; font.pixelSize: plasmoid.configuration.fullBodyFontSize; anchors.horizontalCenter: parent.horizontalCenter }
                                Text {
                                    text: root.fmtSpeed(root.rxSpeed)
                                    color: root.cText; font.pixelSize: plasmoid.configuration.fullSpeedValueFontSize; font.bold: true; font.family: "monospace"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }
                        }

                        // Speed graph
                        Item {
                            width: parent.width
                            height: plasmoid.configuration.showSpeedGraph ? plasmoid.configuration.fullSpeedGraphHeight : 0
                            visible: plasmoid.configuration.showSpeedGraph
                            clip: true

                            SpeedGraph {
                                anchors.fill: parent
                                rxHistory: root.rxHistory
                                txHistory: root.txHistory
                                maxSamples: root.maxHistory
                            }

                            // Legend
                            Row {
                                anchors { bottom: parent.bottom; right: parent.right; bottomMargin: 2; rightMargin: 4 }
                                spacing: 10
                                Row {
                                    spacing: 4
                                    Rectangle { width: 10; height: 2; color: root.cAccent; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "下行"; color: root.cMuted; font.pixelSize: Math.max(7, plasmoid.configuration.fullBodyFontSize - 2) }
                                }
                                Row {
                                    spacing: 4
                                    Rectangle { width: 10; height: 2; color: root.cAmber; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "上行"; color: root.cMuted; font.pixelSize: Math.max(7, plasmoid.configuration.fullBodyFontSize - 2) }
                                }
                            }
                        }
                    }
                }

                Item { width: 1; height: 10 }

                // ── Data Usage Card ──────────────────────────────
                Card {
                    width: parent.width - 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    cCard: root.cCard
                    cBorder: root.cBorder
                    showBorder: plasmoid.configuration.fullShowBorder
                    bgOpacity: plasmoid.configuration.fullBgOpacity / 100.0

                    Column {
                        width: parent.width
                        spacing: 12

                        Row {
                            spacing: 8
                            Text { text: "📊"; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: "流量统计"; color: root.cText; font.pixelSize: plasmoid.configuration.fullCardTitleFontSize; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                        }

                        Rectangle { visible: plasmoid.configuration.fullShowBorder; width: parent.width; height: 1; color: root.cBorder; opacity: 0.5 }

                        Column {
                            width: parent.width
                            spacing: 8

                            UsageRow {
                                width: parent.width
                                label: "本次会话"; txVal: root.txSession; rxVal: root.rxSession; fmtFn: root.fmtBytes
                                fontSize: plasmoid.configuration.fullBodyFontSize
                                cMuted: root.cMuted; cText: root.cText; cAccent: root.cAccent; cAmber: root.cAmber
                            }
                            UsageRow {
                                width: parent.width
                                label: "今日"; txVal: root.txToday; rxVal: root.rxToday; fmtFn: root.fmtBytes
                                fontSize: plasmoid.configuration.fullBodyFontSize
                                cMuted: root.cMuted; cText: root.cText; cAccent: root.cAccent; cAmber: root.cAmber
                            }
                            UsageRow {
                                width: parent.width
                                label: "本月"; txVal: root.txMonth; rxVal: root.rxMonth; fmtFn: root.fmtBytes
                                fontSize: plasmoid.configuration.fullBodyFontSize
                                cMuted: root.cMuted; cText: root.cText; cAccent: root.cAccent; cAmber: root.cAmber
                            }
                        }
                    }
                }

                Item { width: 1; height: 16 }
            }
        }
    }
}
