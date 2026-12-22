pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// The laptop battery, as UPower's combined display device.
Singleton {
    readonly property var dev: UPower.displayDevice
    readonly property bool present: dev.isLaptopBattery
    readonly property real charge: dev.percentage
    // 1 charging, -1 discharging, 0 neither
    readonly property int dir: dev.state === UPowerDeviceState.Charging ? 1
        : dev.state === UPowerDeviceState.Discharging ? -1 : 0
}
