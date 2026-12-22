pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs
import qs.components
import qs.services

// Battery state, charge, time left and power draw.
Widget {
    id: root

    function duration(secs) {
        const h = Math.floor(secs / 3600);
        const m = Math.round((secs % 3600) / 60);
        return h > 0 ? `${h}h ${m}m` : `${m}m`;
    }

    spacing: 10

    Repeater {
        model: [
            ["state", UPowerDeviceState.toString(Battery.dev.state).toLowerCase()],
            ["charge", Theme.num(Battery.charge)],
            Battery.dev.timeToEmpty > 0 ? ["empty in", root.duration(Battery.dev.timeToEmpty)]
                : Battery.dev.timeToFull > 0 ? ["full in", root.duration(Battery.dev.timeToFull)]
                : null,
            ["rate", Math.abs(Battery.dev.changeRate).toFixed(1) + " W"],
        ].filter(row => row)

        RowLayout {
            id: row
            required property var modelData
            spacing: 16

            Txt {
                Layout.preferredWidth: 64
                text: row.modelData[0]
                color: Theme.muted
            }

            Txt {
                text: row.modelData[1]
            }
        }
    }
}
