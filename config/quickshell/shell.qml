//@ pragma UseQApplication
// UseQApplication is needed for system tray menus.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.bar
import qs.launcher

ShellRoot {
    // `qs ipc call shell reload`: Hyprland config and this shell together,
    // so colors.json changes reach both
    IpcHandler {
        target: "shell"

        function reload(): void {
            Quickshell.execDetached(["hyprctl", "reload"]);
            Quickshell.reload(false);
        }
    }

    // `qs ipc call clock refresh`: called by scripts/set_tz after changing
    // the timezone, so the bar clock doesn't wait for the next minute
    IpcHandler {
        target: "clock"

        function refresh(): void {
            Global.clockTick++;
        }
    }

    Variants {
        id: bars
        model: Quickshell.screens

        Bar {}
    }

    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Lock {}

    // #menu shows the bar's widgets; every screen's bar has the same ones
    Launcher {
        widgetItems: (bars.instances[0] as Bar)?.widgetItems ?? []
    }
}
