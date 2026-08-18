import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami

Kirigami.FormLayout {
    id: root

    // Config entries bound in this page
    property alias cfg_fullThemeStyle:        themeStyleCombo.currentIndex
    property alias cfg_fullBgOpacity:         bgOpacitySpinBox.value
    property alias cfg_fullShowBorder:        showBorderCheck.checked

    property alias cfg_panelFontSize:          panelFontSizeSpinBox.value
    property alias cfg_panelBarWidth:          panelBarWidthSpinBox.value
    property alias cfg_panelBarHeight:         panelBarHeightSpinBox.value
    property alias cfg_panelSpacing:           panelSpacingSpinBox.value

    property alias cfg_fullHeaderFontSize:     fullHeaderFontSizeSpinBox.value
    property alias cfg_fullCardTitleFontSize: fullCardTitleFontSizeSpinBox.value
    property alias cfg_fullBodyFontSize:      fullBodyFontSizeSpinBox.value
    property alias cfg_fullSpeedValueFontSize: fullSpeedValueFontSizeSpinBox.value
    property alias cfg_fullMetricBarHeight:    fullMetricBarHeightSpinBox.value
    property alias cfg_fullSpeedGraphHeight:   fullSpeedGraphHeightSpinBox.value

    // Other KConfig XT entries (to prevent setSource from failing in Plasma)
    property var cfg_networkInterface
    property var cfg_atPort
    property var cfg_signalRefreshInterval
    property var cfg_showSpeedGraph
    property var cfg_monthlyResetDay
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

    // ── 桌面与弹窗主题外观 ─────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("桌面 / 弹窗主题风格与背景外观") }

    ComboBox {
        id: themeStyleCombo
        Kirigami.FormData.label: i18n("整体主题风格:")
        model: [i18n("深色风格 (Dark Theme)"), i18n("浅色风格 (Light Theme)")]
    }

    SpinBox {
        id: bgOpacitySpinBox
        Kirigami.FormData.label: i18n("背景不透明度 (%):")
        from: 0; to: 100; stepSize: 5
    }

    CheckBox {
        id: showBorderCheck
        Kirigami.FormData.label: i18n("显示背景外框与卡片边框:")
        text: i18n("开启外边框与卡片分割线")
    }

    // ── 任务栏 (Compact View) 尺寸 ──────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("任务栏 (Panel) 显示与字体尺寸") }

    SpinBox {
        id: panelFontSizeSpinBox
        Kirigami.FormData.label: i18n("任务栏字体大小 (pt):")
        from: 6; to: 24; stepSize: 1
    }

    SpinBox {
        id: panelBarWidthSpinBox
        Kirigami.FormData.label: i18n("信号柱宽度 (px):")
        from: 2; to: 12; stepSize: 1
    }

    SpinBox {
        id: panelBarHeightSpinBox
        Kirigami.FormData.label: i18n("信号柱最大高度 (px):")
        from: 10; to: 40; stepSize: 1
    }

    SpinBox {
        id: panelSpacingSpinBox
        Kirigami.FormData.label: i18n("任务栏元素间距 (px):")
        from: 0; to: 30; stepSize: 1
    }

    // ── 弹窗 (Full View) 尺寸 ────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("弹窗 (Popup Window) 显示与字体尺寸") }

    SpinBox {
        id: fullHeaderFontSizeSpinBox
        Kirigami.FormData.label: i18n("顶部标题字体大小 (pt):")
        from: 10; to: 28; stepSize: 1
    }

    SpinBox {
        id: fullCardTitleFontSizeSpinBox
        Kirigami.FormData.label: i18n("卡片标题字体大小 (pt):")
        from: 10; to: 24; stepSize: 1
    }

    SpinBox {
        id: fullBodyFontSizeSpinBox
        Kirigami.FormData.label: i18n("正文/指标字体大小 (pt):")
        from: 8; to: 20; stepSize: 1
    }

    SpinBox {
        id: fullSpeedValueFontSizeSpinBox
        Kirigami.FormData.label: i18n("网速大数字字体大小 (pt):")
        from: 14; to: 40; stepSize: 1
    }

    SpinBox {
        id: fullMetricBarHeightSpinBox
        Kirigami.FormData.label: i18n("信号指标进度条高度 (px):")
        from: 2; to: 16; stepSize: 1
    }

    SpinBox {
        id: fullSpeedGraphHeightSpinBox
        Kirigami.FormData.label: i18n("网速历史图表高度 (px):")
        from: 30; to: 200; stepSize: 5
    }
}
