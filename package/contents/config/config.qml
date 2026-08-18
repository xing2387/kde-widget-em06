import QtQuick 2.15
import org.kde.plasma.configuration 2.0

ConfigModel {
    ConfigCategory {
        name: i18n("常规设置")
        icon: "configure"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: i18n("任务栏设置")
        icon: "preferences-desktop-display"
        source: "configPanel.qml"
    }
    ConfigCategory {
        name: i18n("显示与字体")
        icon: "preferences-desktop-font"
        source: "configDisplay.qml"
    }
}
