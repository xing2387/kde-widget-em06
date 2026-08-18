import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Dialogs 1.3 as QtDialogs
import org.kde.kirigami 2.20 as Kirigami

Kirigami.FormLayout {
    id: root

    // Config entries bound in this page
    property alias cfg_panelShowSignal:          showSignalCheck.checked
    property alias cfg_panelShowSpeed:           showSpeedCheck.checked
    property alias cfg_panelShowUsage:           showUsageCheck.checked
    property alias cfg_panelOrientation:         orientationCombo.currentIndex
    property alias cfg_panelSpeedLayout:         speedLayoutCombo.currentIndex
    property alias cfg_panelUsageLayout:         usageLayoutCombo.currentIndex
    property alias cfg_panelUsageType:           usageTypeCombo.currentIndex
    property alias cfg_panelSpeedFormat:         speedFormatField.text
    property alias cfg_panelUsageFormat:         usageFormatField.text
    property alias cfg_panelTextColorMode:       textColorModeCombo.currentIndex
    property alias cfg_panelTextColor:           textColorField.text
    property alias cfg_panelCustomWidth:         customWidthCheck.checked
    property alias cfg_panelWidthValue:          widthValueSpinBox.value
    property alias cfg_panelFixedWidth:          fixedWidthCheck.checked
    property alias cfg_panelSpeedWidth:          speedWidthSpinBox.value
    property alias cfg_panelUsageWidth:          usageWidthSpinBox.value
    property alias cfg_panelSpeedAlign:          speedAlignCombo.currentIndex
    property alias cfg_panelUsageAlign:          usageAlignCombo.currentIndex
    property alias cfg_panelSpacing:             panelSpacingSpinBox.value
    property alias cfg_panelCustomHeight:        customHeightCheck.checked
    property alias cfg_panelHeightValue:         heightValueSpinBox.value
    property alias cfg_panelCustomArrowColors:   customArrowColorsCheck.checked
    property alias cfg_panelColorTx:             colorTxField.text
    property alias cfg_panelColorRx:             colorRxField.text
    property alias cfg_panelCustomSignalColors:  customColorsCheck.checked
    property alias cfg_panelColorGood:           colorGoodField.text
    property alias cfg_panelColorFair:           colorFairField.text
    property alias cfg_panelColorPoor:           colorPoorField.text
    property alias cfg_panelColorMuted:          colorMutedField.text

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
    property var cfg_panelFontSize
    property var cfg_panelBarWidth
    property var cfg_panelBarHeight
    property var cfg_fullHeaderFontSize
    property var cfg_fullCardTitleFontSize
    property var cfg_fullBodyFontSize
    property var cfg_fullSpeedValueFontSize
    property var cfg_fullMetricBarHeight
    property var cfg_fullSpeedGraphHeight
    property var cfg_fullThemeStyle
    property var cfg_fullBgOpacity
    property var cfg_fullShowBorder

    // ── 调色盘弹窗 ──────────────────────────────────────────
    QtDialogs.ColorDialog {
        id: colorPicker
        title: i18n("选择颜色")
        showAlphaChannel: false
        property var targetField: null
        onAccepted: {
            if (targetField) {
                targetField.text = colorPicker.color.toString()
            }
        }
    }

    // ── 显示项目 ──────────────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("任务栏显示项目") }

    CheckBox {
        id: showSignalCheck
        Kirigami.FormData.label: i18n("显示信号强度:")
        text: i18n("启用 5 柱信号强度显示")
    }

    CheckBox {
        id: showSpeedCheck
        Kirigami.FormData.label: i18n("显示实时网速:")
        text: i18n("启用实时网速显示")
    }

    CheckBox {
        id: showUsageCheck
        Kirigami.FormData.label: i18n("显示累计流量:")
        text: i18n("启用累计流量显示")
    }

    // ── 排列与布局 ───────────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("排列、间距与固定宽度对齐") }

    ComboBox {
        id: orientationCombo
        Kirigami.FormData.label: i18n("任务栏主排列方向:")
        model: [i18n("自动 (Auto - 依据任务栏方向)"), i18n("水平排列 (Horizontal - 左右分布)"), i18n("垂直排列 (Vertical - 上下分布)")]
    }

    SpinBox {
        id: panelSpacingSpinBox
        Kirigami.FormData.label: i18n("各模块间距 (px):")
        from: 0; to: 30; stepSize: 1
    }

    ComboBox {
        id: speedLayoutCombo
        Kirigami.FormData.label: i18n("网速文本排列方式:")
        model: [i18n("单行 / 水平 (Single Line)"), i18n("双行 / 垂直 (Double Line)")]
    }

    ComboBox {
        id: speedAlignCombo
        Kirigami.FormData.label: i18n("网速文本对齐方式:")
        model: [i18n("左对齐 (Left)"), i18n("居中对齐 (Center)"), i18n("右对齐 (Right)")]
    }

    ComboBox {
        id: usageLayoutCombo
        Kirigami.FormData.label: i18n("流量文本排列方式:")
        model: [i18n("单行 / 水平 (Single Line)"), i18n("双行 / 垂直 (Double Line)")]
    }

    ComboBox {
        id: usageAlignCombo
        Kirigami.FormData.label: i18n("流量文本对齐方式:")
        model: [i18n("左对齐 (Left)"), i18n("居中对齐 (Center)"), i18n("右对齐 (Right)")]
    }

    ComboBox {
        id: usageTypeCombo
        Kirigami.FormData.label: i18n("流量数据类型:")
        model: [i18n("今日流量"), i18n("本月流量"), i18n("本次会话流量")]
    }

    CheckBox {
        id: fixedWidthCheck
        Kirigami.FormData.label: i18n("固定网速与流量模块宽度:")
        text: i18n("固定宽度 (推荐开启，防止数值跳动时左右晃动)")
    }

    SpinBox {
        id: speedWidthSpinBox
        Kirigami.FormData.label: i18n("网速模块宽度 (px):")
        enabled: fixedWidthCheck.checked
        from: 40; to: 250; stepSize: 5
    }

    SpinBox {
        id: usageWidthSpinBox
        Kirigami.FormData.label: i18n("流量模块宽度 (px):")
        enabled: fixedWidthCheck.checked
        from: 40; to: 250; stepSize: 5
    }

    CheckBox {
        id: customWidthCheck
        Kirigami.FormData.label: i18n("自定义任务栏最小宽度:")
        text: i18n("手动限制横向任务栏最小宽度 (防止与其他图标重叠)")
    }

    SpinBox {
        id: widthValueSpinBox
        Kirigami.FormData.label: i18n("任务栏最小宽度 (px):")
        enabled: customWidthCheck.checked
        from: 50; to: 500; stepSize: 5
    }

    CheckBox {
        id: customHeightCheck
        Kirigami.FormData.label: i18n("自定义任务栏最小高度:")
        text: i18n("手动限制垂直/侧边任务栏最小高度 (防止上下图标重叠)")
    }

    SpinBox {
        id: heightValueSpinBox
        Kirigami.FormData.label: i18n("任务栏最小高度 (px):")
        enabled: customHeightCheck.checked
        from: 30; to: 500; stepSize: 5
    }

    // ── 文本格式与颜色配置 ────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("文本格式与颜色配置 (multiload 风格)") }

    ComboBox {
        id: textColorModeCombo
        Kirigami.FormData.label: i18n("任务栏字体颜色:")
        model: [i18n("随系统主题 (System Theme - 自动适应深浅任务栏)"), i18n("自定义颜色 (Custom Color)")]
    }

    RowLayout {
        Kirigami.FormData.label: i18n("自定义字体颜色:")
        enabled: textColorModeCombo.currentIndex === 1
        TextField {
            id: textColorField
            placeholderText: "#e6edf3"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: textColorField.text !== "" ? textColorField.text : "#e6edf3"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = textColorField
                    colorPicker.open()
                }
            }
        }
    }

    CheckBox {
        id: customArrowColorsCheck
        Kirigami.FormData.label: i18n("自定义上下行箭头颜色:")
        text: i18n("自定义 ▲ 上行与 ▼ 下行箭头颜色")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("▲ 上行箭头颜色 (TX):")
        enabled: customArrowColorsCheck.checked
        TextField {
            id: colorTxField
            placeholderText: "#9f9f9f"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorTxField.text !== "" ? colorTxField.text : "#9f9f9f"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorTxField
                    colorPicker.open()
                }
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("▼ 下行箭头颜色 (RX):")
        enabled: customArrowColorsCheck.checked
        TextField {
            id: colorRxField
            placeholderText: "#00d4aa"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorRxField.text !== "" ? colorRxField.text : "#00d4aa"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorRxField
                    colorPicker.open()
                }
            }
        }
    }

    TextField {
        id: speedFormatField
        Kirigami.FormData.label: i18n("实时网速格式:")
        placeholderText: "▲ $(tx)  ▼ $(rx)"
        Layout.minimumWidth: 280
    }

    Label {
        Kirigami.FormData.label: ""
        text: i18n("网速占位符：$(tx) 或 %u (上行网速)，$(rx) 或 %d (下行网速)")
        wrapMode: Text.WordWrap
        font.italic: true
        opacity: 0.7
    }

    TextField {
        id: usageFormatField
        Kirigami.FormData.label: i18n("累计流量格式:")
        placeholderText: "今日 ▲ $(today_tx) ▼ $(today_rx)"
        Layout.minimumWidth: 280
    }

    Label {
        Kirigami.FormData.label: ""
        text: i18n("流量占位符：$(today_tx), $(today_rx), $(today_total), $(month_tx), $(month_rx), $(month_total), $(session_tx), $(session_rx), $(session_total)")
        wrapMode: Text.WordWrap
        font.italic: true
        opacity: 0.7
    }

    // ── 信号柱颜色配置 ───────────────────────────────────────
    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("信号强度颜色配置") }

    CheckBox {
        id: customColorsCheck
        Kirigami.FormData.label: i18n("启用自定义颜色:")
        text: i18n("覆盖系统默认信号柱颜色")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("良好信号颜色 (Good):")
        enabled: customColorsCheck.checked
        TextField {
            id: colorGoodField
            placeholderText: "#2ed573"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorGoodField.text !== "" ? colorGoodField.text : "#2ed573"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorGoodField
                    colorPicker.open()
                }
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("一般信号颜色 (Fair):")
        enabled: customColorsCheck.checked
        TextField {
            id: colorFairField
            placeholderText: "#ffd32a"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorFairField.text !== "" ? colorFairField.text : "#ffd32a"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorFairField
                    colorPicker.open()
                }
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("较弱信号颜色 (Poor):")
        enabled: customColorsCheck.checked
        TextField {
            id: colorPoorField
            placeholderText: "#ff4757"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorPoorField.text !== "" ? colorPoorField.text : "#ff4757"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorPoorField
                    colorPicker.open()
                }
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("未激活/无信号颜色:")
        enabled: customColorsCheck.checked
        TextField {
            id: colorMutedField
            placeholderText: "#8b949e"
            Layout.preferredWidth: 100
        }
        Rectangle {
            width: 24; height: 24; radius: 4
            color: colorMutedField.text !== "" ? colorMutedField.text : "#8b949e"
            border.color: "#30363d"
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    colorPicker.color = parent.color
                    colorPicker.targetField = colorMutedField
                    colorPicker.open()
                }
            }
        }
    }
}
