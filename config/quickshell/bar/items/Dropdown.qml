import QtQuick
import Quickshell
import qs
import qs.widgets

// Panel hanging flush under its bar item, showing the item's widget. A
// regular menu: takes the keyboard while open, closes on a click outside,
// Esc, or when its widget asks to.
PopupWindow {
    id: root

    required property var owner
    required property Component widget
    readonly property int padding: 10

    function open() {
        if (Global.openDropdown && Global.openDropdown !== root)
            Global.openDropdown.visible = false;
        Global.openDropdown = root;
        visible = true;
    }

    anchor.item: owner
    anchor.rect.width: owner.width
    anchor.rect.height: owner.height
    // valid, but the Qt 6.12 linter rejects it: quickshell's type info lacks
    // Edges::Flags; see https://github.com/quickshell-mirror/quickshell/pull/1220
    anchor.edges: Edges.Bottom // qmllint disable incompatible-type
    anchor.gravity: Edges.Bottom // qmllint disable incompatible-type

    implicitWidth: host.implicitWidth + padding * 2
    implicitHeight: host.implicitHeight + padding * 2
    color: "transparent"

    // a popup only gets the keyboard by grabbing it; the compositor then
    // also closes it on a click outside
    grabFocus: true

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.border
        border.width: 1

        WidgetHost {
            id: host
            focus: true
            anchors.fill: parent
            anchors.margins: root.padding
            sourceComponent: root.widget
            open: root.visible
            onCloseRequested: root.visible = false
        }
    }
}
