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

    RowLayout {
        spacing: 10

        Txt {
            Layout.preferredWidth: 28
            text: "lcd"
            color: Theme.muted
        }

        LevelBar {
            value: Brightness.level
            onMoved: value => Brightness.setLevel(value)
            onNudged: dir => Brightness.setLevel(Brightness.level + dir * 0.05)
        }

        Txt {
            Layout.preferredWidth: 32
            horizontalAlignment: Text.AlignRight
            text: Theme.num(Brightness.level)
        }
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
        shown: root.open
    }
}
