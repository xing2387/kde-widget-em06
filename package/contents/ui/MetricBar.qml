import QtQuick 2.15

/**
 * MetricBar – one signal quality row: label | progress bar | value text
 *
 * Required properties (set by parent):
 *   label   : string  e.g. "RSRP"
 *   value   : int     raw dBm / dB value
 *   unit    : string  e.g. "dBm"
 *   pct     : real    0-100, drives bar width and color
 */
Row {
    id: metricBar

    property string label: "RSRP"
    property int    value: -999
    property string unit:  "dBm"
    property real   pct:   0

    // Configurable size & font
    property int fontSize:  11
    property int barHeight: 6

    // Colors – must match root's palette; passed as properties
    property color cMuted:  "#8b949e"
    property color cGood:   "#2ed573"
    property color cFair:   "#ffd32a"
    property color cPoor:   "#ff4757"
    property color cText:   "#e6edf3"

    function metricColor(p) {
        if (p >= 65) return cGood
        if (p >= 35) return cFair
        return cPoor
    }

    spacing: 8

    // Fixed-width label
    Text {
        text: label
        color: metricBar.cMuted
        font.pixelSize: metricBar.fontSize
        font.family: "monospace"
        width: 36
        anchors.verticalCenter: parent.verticalCenter
    }

    // Progress track + fill
    Rectangle {
        width: metricBar.width - 100
        height: metricBar.barHeight
        radius: metricBar.barHeight / 2
        color: Qt.rgba(1, 1, 1, 0.07)
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            width: parent.width * metricBar.pct / 100
            height: parent.height
            radius: parent.radius
            color: metricBar.metricColor(metricBar.pct)
            Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutQuad } }
            Behavior on color { ColorAnimation  { duration: 400 } }
        }
    }

    // Value text
    Text {
        text: metricBar.value <= -999 ? "---" : metricBar.value.toString() + " " + metricBar.unit
        color: metricBar.metricColor(metricBar.pct)
        font.pixelSize: metricBar.fontSize
        font.family: "monospace"
        width: 54
        horizontalAlignment: Text.AlignRight
        anchors.verticalCenter: parent.verticalCenter
    }
}
