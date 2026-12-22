import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

// Backlight slider and the list of displays (DisplayList).
Widget {
    id: root

    spacing: 10

    Txt {
        text: Brightness.device
        color: Theme.dim
    }

    LevelRow {
        label: "lcd"
        value: Brightness.level
        onMoved: value => Brightness.setLevel(value)
        onNudged: dir => Brightness.setLevel(Brightness.level + dir * 0.05)
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        visible: displays.visible
        color: Theme.border
    }

    DisplayList {
        id: displays
        Layout.fillWidth: true
        open: root.open
    }
}
