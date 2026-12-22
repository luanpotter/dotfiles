import QtQuick
import qs
import qs.services
import qs.widgets

// Active keyboard layout (services/Keyboard.qml).
BarItem {
    text: Theme.tint("kbd", Theme.muted) + " " + (Keyboard.layouts[Keyboard.active]?.code ?? "")

    name: "kbd"
    detail: "keyboard layout"
    widget: KeyboardWidget {}
}
