pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs

// A text label on the bar; left click toggles a dropdown showing its widget,
// when it has one (`widget: NetworkWidget {}`).
Item {
    id: root

    property alias text: label.text
    property color color: Theme.fg
    property Component widget: null
    readonly property Dropdown dropdown: dropdownLoader.item as Dropdown
    readonly property var window: QsWindow.window
    readonly property bool hovered: area.containsMouse

    signal clicked(var mouse)
    signal scrolled(int delta)

    implicitWidth: label.implicitWidth + Theme.pad * 2
    implicitHeight: Theme.barHeight

    LazyLoader {
        id: dropdownLoader
        active: root.widget !== null

        Dropdown {
            owner: root
            widget: root.widget
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.hover
        visible: area.containsMouse || (root.dropdown?.visible ?? false)
    }

    Text {
        id: label
        anchors.centerIn: parent
        color: root.color
        textFormat: Text.StyledText
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (root.dropdown && mouse.button === Qt.LeftButton)
                root.dropdown.toggle();
            root.clicked(mouse);
        }
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    }
}
