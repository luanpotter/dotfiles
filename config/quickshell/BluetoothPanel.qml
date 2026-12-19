pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

// Nearby bluetooth devices; clicking toggles the connection, pairing and
// trusting new ones first, right-clicking forgets one. Anything fancier
// (PIN pairing) goes to bluetui.
ColumnLayout {
    id: root

    required property var adapter

    // fixed so the panel doesn't resize as devices are discovered;
    // long names are elided by MenuRow
    readonly property int rowWidth: 240

    readonly property var devices: {
        if (!adapter)
            return [];
        return Array.from(adapter.devices.values)
            .filter(d => d.deviceName)
            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
            .slice(0, 8);
    }

    spacing: 2

    // only scan while the panel is open
    Binding {
        when: root.adapter?.enabled ?? false
        target: root.adapter
        property: "discovering"
        value: (root.QsWindow.window as QsWindow)?.visible ?? false
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: 4

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            text: "bluetooth"
            color: Theme.muted
        }

        PanelButton {
            text: root.adapter?.enabled ? "on" : "off"
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
    }

    Repeater {
        model: root.adapter?.enabled ? root.devices : []

        MenuRow {
            id: row
            required property var modelData
            readonly property bool busy: modelData.pairing
                || modelData.state === BluetoothDeviceState.Connecting
                || modelData.state === BluetoothDeviceState.Disconnecting

            implicitWidth: root.rowWidth
            text: modelData.name
            detail: {
                if (busy)
                    return "…";
                if (modelData.connected && modelData.batteryAvailable)
                    return Theme.num(modelData.battery);
                return modelData.paired ? "" : "new";
            }
            color: modelData.connected ? Theme.accent : modelData.paired ? Theme.fg : Theme.muted
            onClicked: {
                if (busy)
                    return;
                if (modelData.connected) {
                    modelData.disconnect();
                    return;
                }
                if (modelData.paired)
                    modelData.connect();
                else
                    modelData.pair();
            }
            // drops the device from bluez entirely, including failed
            // pairings bluetui doesn't list
            onRightClicked: modelData.forget()

            // once a fresh pairing completes, trust it (so it can reconnect on
            // its own later) and connect; trusting before pairing would make
            // bluez keep failed attempts around
            Connections {
                target: row.modelData
                function onPairedChanged() {
                    if (!row.modelData.paired)
                        return;
                    row.modelData.trusted = true;
                    if (!row.modelData.connected)
                        row.modelData.connect();
                }
            }
        }
    }

    PanelButton {
        Layout.alignment: Qt.AlignRight
        Layout.topMargin: 8
        text: "bluetui"
        onClicked: Global.expand(["ghostty", "-e", "bluetui"])
    }
}
