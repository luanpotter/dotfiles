import QtQuick
import QtQuick.Layouts
import qs

// Full-width selectable row with an optional dim detail on the right.
Selectable {
    id: root

    property string text
    property string detail
    property color color: Theme.fg

    Layout.fillWidth: true
    implicitWidth: Math.max(160, label.implicitWidth + detailLabel.implicitWidth + 32)
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        color: root.selected ? Theme.hover : "transparent"
    }

    Txt {
        id: label
        anchors {
            left: parent.left
            leftMargin: 6
            right: detailLabel.left
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: root.text
        color: root.color
        elide: Text.ElideRight
    }

    Txt {
        id: detailLabel
        anchors {
            right: parent.right
            rightMargin: 6
            verticalCenter: parent.verticalCenter
        }
        text: root.detail
        color: Theme.dim
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
