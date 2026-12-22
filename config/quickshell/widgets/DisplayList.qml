pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Io
import qs
import qs.components

// Read-only status of every output Hyprland knows about (disabled ones
// included): name, model, mode and scale. Part of BrightnessWidget; only
// queries hyprctl while that is open. Hidden when empty.
ColumnLayout {
    id: root

    // whether the containing widget is open; set by it
    property bool open: false
    property var monitors: []

    visible: monitors.length > 0

    function mode(m) {
        if (m.disabled)
            return "off";
        let s = `${m.width}x${m.height}@${Math.round(m.refreshRate)}`;
        if (m.scale !== 1)
            s += ` ×${Number(m.scale.toFixed(2))}`;
        return m.dpmsStatus ? s : s + " (asleep)";
    }

    spacing: 2

    onOpenChanged: {
        if (open)
            query.running = true;
    }

    Process {
        id: query
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.monitors = JSON.parse(text)
        }
    }

    // plugging or unplugging while open
    Connections {
        target: Hyprland
        enabled: root.open
        function onRawEvent(event) {
            if (event.name === "monitoraddedv2" || event.name === "monitorremovedv2" || event.name === "configreloaded")
                query.running = true;
        }
    }

    Txt {
        Layout.bottomMargin: 2
        text: "displays"
        color: Theme.muted
    }

    Repeater {
        model: root.monitors

        RowLayout {
            id: row
            required property var modelData

            Layout.fillWidth: true
            Layout.preferredWidth: 260
            spacing: 10

            Txt {
                text: row.modelData.name
                color: row.modelData.disabled ? Theme.dim : row.modelData.focused ? Theme.accent : Theme.fg
            }

            Txt {
                Layout.fillWidth: true
                text: row.modelData.model
                color: Theme.dim
                elide: Text.ElideRight
            }

            Txt {
                text: root.mode(row.modelData)
                color: row.modelData.disabled ? Theme.dim : Theme.muted
            }
        }
    }
}
