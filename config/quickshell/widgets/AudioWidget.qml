import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

// Output and input volume sliders, and a way out to pavucontrol.
Widget {
    id: root
    spacing: 6

    Txt {
        Layout.fillWidth: true
        Layout.preferredWidth: 0
        text: Audio.sink?.description ?? "no output"
        color: Theme.dim
        elide: Text.ElideRight
    }

    VolumeRow {
        node: Audio.sink
        label: "vol"
    }

    Txt {
        Layout.fillWidth: true
        Layout.preferredWidth: 0
        Layout.topMargin: 6
        text: Audio.source?.description ?? "no input"
        color: Theme.dim
        elide: Text.ElideRight
    }

    VolumeRow {
        node: Audio.source
        label: "mic"
    }

    PanelButton {
        Layout.alignment: Qt.AlignRight
        Layout.topMargin: 6
        text: "mixer"
        onClicked: root.expand(["pavucontrol"])
    }
}
