pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Networking

// Saved wifi networks in range; clicking one connects, anything else
// (new networks, VPNs, wired setup) goes to nmtui.
ColumnLayout {
    id: root

    required property var wifi
    required property var wired

    // fixed so the panel doesn't resize as networks are discovered;
    // long names are elided by MenuRow
    readonly property int rowWidth: 240

    readonly property var networks: {
        if (!wifi)
            return [];
        return Array.from(wifi.networks.values)
            .filter(n => n.name && n.known)
            .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
            .slice(0, 8);
    }

    // whether the dropdown is showing; passed in rather than read off
    // QsWindow.window, which didn't reliably track it
    required property bool open

    spacing: 2

    // the scanner alone can take a while to pick up new networks, so also
    // ask for a fresh scan right away, like nmtui's rescan does
    onOpenChanged: {
        if (open && wifi)
            rescan.running = true;
    }

    // `list --rescan yes` only exits once the scan is done, so `running`
    // doubles as the spinner's "scanning" flag
    Process {
        id: rescan
        command: ["nmcli", "device", "wifi", "list", "--rescan", "yes"]
    }

    // only scan while the panel is open
    Binding {
        when: root.wifi !== null
        target: root.wifi
        property: "scannerEnabled"
        value: root.open
    }

    MenuRow {
        visible: root.wired !== null
        implicitWidth: root.rowWidth
        text: "ethernet"
        detail: root.wired?.name ?? ""
        color: Theme.accent
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: 4
        visible: root.wifi !== null

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            text: "wifi"
            color: Theme.muted
        }

        Txt {
            id: spinner
            readonly property string frames: "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
            property int frame: 0
            visible: rescan.running
            text: frames[frame]
            color: Theme.muted

            Timer {
                interval: 80
                repeat: true
                running: spinner.visible
                onTriggered: spinner.frame = (spinner.frame + 1) % spinner.frames.length
            }
        }

        PanelButton {
            text: Networking.wifiEnabled ? "on" : "off"
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    Repeater {
        model: root.networks

        MenuRow {
            required property var modelData
            implicitWidth: root.rowWidth
            text: modelData.name
            detail: modelData.stateChanging ? "…" : Theme.num(modelData.signalStrength)
            color: modelData.connected ? Theme.accent : Theme.fg
            onClicked: {
                if (!modelData.connected)
                    modelData.connect();
            }
        }
    }

    PanelButton {
        Layout.alignment: Qt.AlignRight
        Layout.topMargin: 8
        text: "nmtui"
        onClicked: Global.expand(["ghostty", "-e", "nmtui"])
    }
}
