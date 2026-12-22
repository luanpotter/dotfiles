import QtQuick
import qs
import qs.components

// LevelRow for a pipewire node's volume; Enter or clicking the value mutes.
LevelRow {
    id: root

    required property var node
    readonly property var audio: node?.audio ?? null

    value: audio?.volume ?? 0
    active: !(audio?.muted ?? false)
    valueText: audio?.muted ? "mute" : Theme.num(value)
    valueColor: audio?.muted ? Theme.dim : Theme.fg
    valueClickable: true

    onMoved: value => {
        if (root.audio)
            root.audio.volume = value;
    }
    onNudged: dir => {
        if (root.audio)
            root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + dir * 0.05));
    }
    onClicked: {
        if (root.audio)
            root.audio.muted = !root.audio.muted;
    }
}
