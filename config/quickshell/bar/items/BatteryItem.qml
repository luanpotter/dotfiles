import QtQuick
import qs
import qs.services
import qs.widgets

BarItem {
    readonly property real charge: Battery.charge

    visible: Battery.present
    color: Battery.dir > 0 ? Theme.fg : charge <= 0.15 ? Theme.bad : charge <= 0.3 ? Theme.warn : Theme.fg
    text: Theme.tint("pwr", Theme.muted) + " " + Theme.num(charge) + Theme.trend(Battery.dir, true)

    name: "pwr"
    detail: "battery"
    widget: BatteryWidget {}
}
