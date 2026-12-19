import QtQuick
import Quickshell.Bluetooth

BarItem {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var device: adapter?.devices.values.find(d => d.connected) ?? null

    visible: adapter !== null

    text: {
        if (!adapter?.enabled)
            return Theme.tint("bt", Theme.dim);
        if (device)
            return Theme.tint("bt", Theme.muted) + " " + device.name;
        return Theme.tint("bt", Theme.muted);
    }

    dropdown: Dropdown {
        owner: root

        BluetoothPanel {
            adapter: root.adapter
        }
    }
}
