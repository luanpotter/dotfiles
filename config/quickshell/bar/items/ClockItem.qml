import QtQuick
import Quickshell
import qs
import qs.widgets

BarItem {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // clock.date only changes on the minute; Global.clockTick forces a fresh
    // read when the timezone changes. Both are passed in just so the binding
    // depends on them.
    readonly property date now: readNow(clock.date, Global.clockTick)

    function readNow(minute: date, tick: int): date {
        return new Date();
    }

    text: Qt.formatDateTime(now, "ddd") + Theme.sep
        + Qt.formatDateTime(now, "yyyy-MM-dd") + Theme.sep
        + Qt.formatDateTime(now, "HH:mm")

    name: "time"
    detail: "date & time"
    widget: ClockWidget {}
}
