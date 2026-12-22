import QtQuick
import qs
import qs.services
import qs.widgets

// Screen backlight (services/Brightness.qml); scroll to change it.
BarItem {
    visible: Brightness.device !== ""
    text: Theme.tint("lcd", Theme.muted) + " " + Theme.num(Brightness.level)

    onScrolled: delta => Brightness.setLevel(Brightness.level + (delta > 0 ? 0.05 : -0.05))

    name: "lcd"
    detail: "brightness, displays"
    widget: BrightnessWidget {}
}
