import QtQuick
import qs

// Small outlined text button used inside widgets.
Selectable {
    id: root

    property string text

    implicitWidth: label.implicitWidth + 14
    implicitHeight: label.implicitHeight + 8

    Rectangle {
        anchors.fill: parent
        color: root.selected ? Theme.hover : "transparent"
        border.color: Theme.border
        border.width: 1
    }

    Txt {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.selected ? Theme.fg : Theme.muted
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
