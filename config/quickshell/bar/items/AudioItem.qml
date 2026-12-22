import QtQuick
import qs
import qs.services
import qs.widgets

// Scroll to change volume, middle click to mute.
BarItem {
    id: root

    function level(node, name) {
        if (!node?.audio)
            return Theme.tint(name + " -", Theme.dim);
        if (node.audio.muted)
            return Theme.tint(name + " mute", Theme.dim);
        return Theme.tint(name, Theme.muted) + " " + Theme.num(node.audio.volume);
    }

    text: level(Audio.sink, "vol") + Theme.sep + level(Audio.source, "mic")

    onScrolled: delta => {
        const audio = Audio.sink?.audio;
        if (audio)
            audio.volume = Math.max(0, Math.min(1, audio.volume + (delta > 0 ? 0.05 : -0.05)));
    }

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton && Audio.sink?.audio)
            Audio.sink.audio.muted = !Audio.sink.audio.muted;
    }

    name: "audio"
    detail: "vol, mic"
    widget: AudioWidget {}
}
