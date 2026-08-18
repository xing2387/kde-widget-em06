import QtQuick 2.15

/**
 * Card – rounded container for sections in the full view.
 * Place content as direct children; they land in the inner Item.
 */
Item {
    id: card
    default property alias content: inner.data

    property color cCard: "#161b22"
    property color cBorder: "#30363d"
    property bool showBorder: true
    property real bgOpacity: 1.0

    // Callers set width; height grows to fit content + padding
    implicitHeight: inner.implicitHeight + 28

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Qt.rgba(card.cCard.r, card.cCard.g, card.cCard.b, card.bgOpacity)
        border.color: card.cBorder
        border.width: card.showBorder ? 1 : 0
    }

    Item {
        id: inner
        anchors { fill: parent; margins: 14 }
        implicitHeight: childrenRect.height
    }
}
