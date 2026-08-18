import QtQuick 2.15

/**
 * UsageRow – one row of the data usage table.
 *
 * Properties:
 *   label   : string  e.g. "今日"
 *   txVal   : real    upload bytes
 *   rxVal   : real    download bytes
 *   fmtFn   : var     reference to the parent's fmtBytes() function
 */
Row {
    id: usageRow

    property string label: "---"
    property real   txVal: 0
    property real   rxVal: 0
    property var    fmtFn: null   // set to root.fmtBytes

    property int fontSize: 12

    property color cMuted:  "#8b949e"
    property color cText:   "#e6edf3"
    property color cAccent: "#00d4aa"
    property color cAmber:  "#ff9500"

    function _fmt(v) {
        return fmtFn ? fmtFn(v) : v.toString()
    }

    spacing: 0

    Text {
        text: label
        color: usageRow.cMuted
        font.pixelSize: usageRow.fontSize
        width: usageRow.width * 0.28
        anchors.verticalCenter: parent.verticalCenter
    }

    Row {
        spacing: 4
        width: usageRow.width * 0.36
        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: "▲"
            color: usageRow.cAmber
            font.pixelSize: usageRow.fontSize - 2
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: usageRow._fmt(txVal)
            color: usageRow.cText
            font.pixelSize: usageRow.fontSize
            font.family: "monospace"
        }
    }

    Row {
        spacing: 4
        width: usageRow.width * 0.36
        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: "▼"
            color: usageRow.cAccent
            font.pixelSize: usageRow.fontSize - 2
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: usageRow._fmt(rxVal)
            color: usageRow.cText
            font.pixelSize: usageRow.fontSize
            font.family: "monospace"
        }
    }
}
