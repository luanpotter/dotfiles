import QtQuick
import qs
import qs.widgets

BarItem {
    text: "sys"
    color: Theme.muted

    name: "sys"
    detail: "power, system"
    widget: PowerWidget {}
}
