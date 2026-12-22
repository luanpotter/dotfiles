pragma ComponentBehavior: Bound

import QtQuick
import qs
import qs.components
import qs.services

// Switches to a specific keyboard layout.
Widget {
    id: root

    spacing: 2

    Repeater {
        model: Keyboard.layouts

        MenuRow {
            required property var modelData
            required property int index
            implicitWidth: 140
            text: modelData.code
            detail: modelData.variant
            color: index === Keyboard.active ? Theme.accent : Theme.fg
            onClicked: {
                root.close();
                Keyboard.select(index);
            }
        }
    }
}
