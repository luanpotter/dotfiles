import QtQuick
import Quickshell
import Quickshell.Io
import qs
import "LauncherMatch.js" as Match

// "#notes" mode (SUPER+N): text files in ~/notes (created by the shell
// module, not synced); Enter copies the file's contents, or, on the
// "new note" row for a name not taken yet, opens it in $EDITOR.
Scope {
    id: root

    required property int limit

    signal finished

    readonly property string dir: Quickshell.env("HOME") + "/notes"

    property var files: []

    // re-list the folder in the background (called when the launcher opens)
    function refresh() {
        listProc.running = true;
    }

    Process {
        id: listProc
        running: true
        command: ["find", root.dir, "-maxdepth", "1", "-type", "f", "-printf", "%f\\n"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.files = text.split("\n").filter(f => f.length > 0).sort();
                root.finished();
            }
        }
    }

    // searchable items, built once (not per keystroke)
    readonly property var items: files.map(f => ({ name: f, nameLc: f.toLowerCase(), kwLc: "" }))

    readonly property var cache: ({})

    function rows(text) {
        const q = text.trim().toLowerCase();
        // no query: the whole list, alphabetically
        const hits = q ? Match.ranked(cache, items, q).map(h => h.item) : items;

        // a name no note has yet: offer to create it, after the matches
        const name = text.trim();
        const creatable = name && !name.includes("/") && name !== "." && name !== ".." && !files.includes(name);

        const out = hits.slice(0, creatable ? limit - 1 : limit).map(item => ({
            label: item.name,
            detail: "note",
            // through stdin, so the contents arrive byte for byte
            run: () => Quickshell.execDetached(["sh", "-c", "wl-copy < \"$1\"", "sh", root.dir + "/" + item.name])
        }));
        if (creatable)
            out.push({ label: name, detail: "new note", run: () => edit(name) });
        return out;
    }

    // opens the note in $EDITOR (interactive bash, as in #exec, so the
    // bashrc's $EDITOR applies); saving there creates the file
    function edit(name) {
        Global.term(["bash", "-ic", '${EDITOR:-vi} "$1"', "bash", root.dir + "/" + name]);
    }
}
