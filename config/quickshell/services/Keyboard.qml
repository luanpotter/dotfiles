pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The main keyboard's layouts and active one. Layouts come from Hyprland
// (kb_layout/kb_variant in hyprland.lua), so nothing is hardcoded here. Also
// cycled by scripts/toggle_keyboard_layout.
Singleton {
    id: root

    // [{code, variant}]
    property var layouts: []
    property int active: 0

    function select(index) {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", String(index)]);
    }

    Process {
        id: query
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const kb = JSON.parse(text).keyboards.find(k => k.main);
                if (!kb)
                    return;
                const variants = kb.variant.split(",");
                root.layouts = kb.layout.split(",").map((code, i) => ({ code, variant: variants[i] ?? "" }));
                root.active = kb.active_layout_index;
            }
        }
    }

    // re-query on layout switches (from anywhere) and config reloads
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout" || event.name === "configreloaded")
                query.running = true;
        }
    }
}
