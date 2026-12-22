import QtQuick
import QtQuick.Layouts

// Base of every widget: the content of a bar item's dropdown. A widget reads
// its data from services (qs.services) itself and takes no other inputs, so
// any host can show it through WidgetHost.
ColumnLayout {
    // whether the host is showing it; set by the host
    property bool open: false

    // asks the host to hide it, e.g. after picking an entry
    signal close
}
