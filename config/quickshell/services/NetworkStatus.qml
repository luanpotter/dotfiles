pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

// The wifi device, a connected wired one, and the wifi network in use.
// (Quickshell.Networking already has a `Network` type, hence the name.)
Singleton {
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var network: wifi?.networks.values.find(n => n.connected) ?? null
}
