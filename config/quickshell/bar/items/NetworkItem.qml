import QtQuick
import qs
import qs.services
import qs.widgets

BarItem {
    id: root

    text: {
        if (NetworkStatus.wired)
            return Theme.tint("eth", Theme.muted) + " " + NetworkStatus.wired.name;
        if (NetworkStatus.network)
            return Theme.tint("wlan", Theme.muted) + " " + NetworkStatus.network.name;
        return Theme.tint("offline", Theme.dim);
    }

    name: "net"
    detail: "wifi, networks"
    widget: NetworkWidget {}
}
