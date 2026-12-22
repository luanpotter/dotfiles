import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs
import qs.bar.items

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bg

    // the items with a widget, in bar order (left to right);
    // the launcher's #menu lists these
    readonly property var widgetItems: Array.from(left.children).concat(Array.from(right.children)).filter(c => c instanceof BarItem && c.widget !== null)

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: Theme.border
    }

    // left: system status / internals, then tray
    RowLayout {
        id: left
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
        spacing: 0

        SysStats {}
        BatteryItem {}
        Tray {}
    }

    Workspaces {
        anchors.centerIn: parent
        monitor: Hyprland.monitorFor(bar.screen)
    }

    // right: keyboard layout, brightness, audio, bluetooth, network, time
    RowLayout {
        id: right
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }
        spacing: 0

        KeyboardItem {}
        BrightnessItem {}
        AudioItem {}
        BluetoothItem {}
        NetworkItem {}
        ClockItem {}
        PowerItem {}
    }
}
