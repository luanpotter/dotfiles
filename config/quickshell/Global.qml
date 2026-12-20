pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // only one dropdown open at a time
    property var openDropdown: null

    // bumped by `qs ipc call clock refresh` (see shell.qml) so minute-precision
    // clocks redraw right after a timezone change instead of on the next minute
    property int clockTick: 0

    // launch through uwsm so apps get their own cgroup scope (see hyprland.lua)
    function run(cmd) {
        Quickshell.execDetached(["uwsm", "app", "--"].concat(cmd));
    }

    function term(cmd) {
        run(["ghostty", "-e"].concat(cmd));
    }

    // a dropdown's "open the full app" button
    function expand(cmd) {
        if (openDropdown)
            openDropdown.visible = false;
        run(cmd);
    }
}
