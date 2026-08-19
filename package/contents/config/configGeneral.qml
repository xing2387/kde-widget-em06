import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami

Kirigami.FormLayout {
    id: root

    // Config properties bound in this page
    property alias cfg_networkInterface:      ifaceField.text
    property alias cfg_atPort:                portField.text
    property alias cfg_signalRefreshInterval: signalIntervalSpinBox.value
    property alias cfg_showSpeedGraph:        graphCheck.checked
    property alias cfg_monthlyResetDay:       resetDaySpinBox.value

    // Other KConfig XT entries (to prevent setSource from failing in Plasma)
    property var cfg_usageSavedDate
    property var cfg_usageSavedMonth
    property var cfg_usageRxToday
    property var cfg_usageTxToday
    property var cfg_usageRxMonth
    property var cfg_usageTxMonth
    property var cfg_panelShowSignal
    property var cfg_panelShowSpeed
    property var cfg_panelShowUsage
    property var cfg_panelOrientation
    property var cfg_panelSpeedFormat
    property var cfg_panelUsageFormat
    property var cfg_panelSpeedLayout
    property var cfg_panelUsageLayout
    property var cfg_panelUsageType
    property var cfg_panelTextColorMode
    property var cfg_panelTextColor
    property var cfg_panelCustomWidth
    property var cfg_panelWidthValue
    property var cfg_panelFixedWidth
    property var cfg_panelSpeedWidth
    property var cfg_panelUsageWidth
    property var cfg_panelSpeedAlign
    property var cfg_panelUsageAlign
    property var cfg_panelCustomHeight
    property var cfg_panelHeightValue
    property var cfg_panelCustomArrowColors
    property var cfg_panelColorTx
    property var cfg_panelColorRx
    property var cfg_panelCustomSignalColors
    property var cfg_panelColorGood
    property var cfg_panelColorFair
    property var cfg_panelColorPoor
    property var cfg_panelColorMuted
    property var cfg_panelFontSize
    property var cfg_panelBarWidth
    property var cfg_panelBarHeight
    property var cfg_panelSpacing
    property var cfg_fullHeaderFontSize
    property var cfg_fullCardTitleFontSize
    property var cfg_fullBodyFontSize
    property var cfg_fullSpeedValueFontSize
    property var cfg_fullMetricBarHeight
    property var cfg_fullSpeedGraphHeight
    property var cfg_fullThemeStyle
    property var cfg_fullBgOpacity
    property var cfg_fullShowBorder

    // ── Hardware ────────────────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("硬件设置") }

    TextField {
        id: ifaceField
        Kirigami.FormData.label: i18n("网络接口名:")
        placeholderText: "auto"
        Layout.minimumWidth: 240
    }

    Label {
        Kirigami.FormData.label: ""
        text: i18n("填入 auto 将自动识别当前默认上网网卡（推荐），解决 4G 模组重启更改接口名的问题。")
        wrapMode: Text.WordWrap
        font.italic: true
        opacity: 0.7
    }

    TextField {
        id: portField
        Kirigami.FormData.label: i18n("AT 串口:")
        placeholderText: "/dev/ttyUSB2"
        Layout.minimumWidth: 240
    }

    Label {
        Kirigami.FormData.label: ""
        text: i18n("📌 ttyUSB 串口识别说明：\n" +
                   "移远 EM06 模组接入后通常生成 4 个串口 (/dev/ttyUSB0~3):\n" +
                   "  • ttyUSB0: DIAG/DM 诊断调试端口\n" +
                   "  • ttyUSB1: NMEA GPS 定位数据端口\n" +
                   "  • ttyUSB2: AT 指令交互端口 (默认推荐，Widget 使用此端口)\n" +
                   "  • ttyUSB3: PPP 拨号连接端口\n\n" +
                   "验证端口响应测试 (在终端运行):\n" +
                   "python3 -c \"import serial; s=serial.Serial('/dev/ttyUSB2',115200,timeout=1); s.write(b'AT\\r\\n'); print(s.read(100).decode())\"")
        wrapMode: Text.WordWrap
        font.italic: true
        opacity: 0.8
        Layout.maximumWidth: 380
    }

    // ── Refresh ─────────────────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("刷新设置") }

    SpinBox {
        id: signalIntervalSpinBox
        Kirigami.FormData.label: i18n("信号刷新间隔 (ms):")
        from: 2000
        to:   30000
        stepSize: 1000
    }

    CheckBox {
        id: graphCheck
        Kirigami.FormData.label: i18n("显示速度历史图表:")
    }

    // ── Usage ────────────────────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("流量统计") }

    SpinBox {
        id: resetDaySpinBox
        Kirigami.FormData.label: i18n("每月流量重置日 (1-28):")
        from: 1
        to:   28
    }

    Label {
        Kirigami.FormData.label: ""
        text: i18n("注意：月流量从 Widget 首次运行开始累计。")
        wrapMode: Text.WordWrap
        font.italic: true
        opacity: 0.7
    }
}
