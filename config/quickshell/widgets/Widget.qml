import QtQuick
import QtQuick.Layouts
import qs
import qs.components

// Base of every widget: the content of a bar item's dropdown, also shown in
// the launcher's #menu. A widget reads
// its data from services (qs.services) itself and takes no other inputs, so
// any host can show it through WidgetHost.
//
// A widget just lays out its controls (components/Selectable); the keyboard
// is handled here, the same for all: the first control starts selected,
// ↑/↓ or j/k move the selection, Ctrl+J/K, PgUp/PgDn or Home/End jump to
// either end, Esc closes. Tab/Shift+Tab also move, and the controls handle
// Enter, Space, Delete and their own keys (sliders: ←/→).
ColumnLayout {
    id: root

    // whether the host is showing it; set by the host
    property bool open: false

    // asks the host to hide it, e.g. after picking an entry
    signal close

    // an "open the full app" button: hides the widget, wherever it's hosted
    function expand(cmd) {
        root.close();
        Global.run(cmd);
    }

    // holds the keyboard when no control does (e.g. nothing selectable)
    focus: true

    function inside(item) {
        for (let p = item.parent; p; p = p.parent) {
            if (p === root)
                return true;
        }
        return false;
    }

    // this widget's selectable controls, in tab order; other focusable items
    // (e.g. Qt's own controls) aren't selections
    function controls() {
        const items = [];
        const seen = [];
        let item = root.nextItemInFocusChain(true);
        while (item && !seen.includes(item)) {
            seen.push(item);
            if (item instanceof Selectable && inside(item))
                items.push(item);
            item = item.nextItemInFocusChain(true);
        }
        return items;
    }

    // selects the control at `index`; negative counts from the end
    function select(index) {
        const items = controls();
        if (!items.length)
            return;
        const i = index < 0 ? items.length + index : index;
        items[Math.max(0, Math.min(items.length - 1, i))].forceActiveFocus();
    }

    // moves the selection one step, stopping at either end; with nothing
    // selected yet, down starts at the first control and up at the last
    function step(dir) {
        const items = controls();
        const current = items.findIndex(i => i.focus);
        if (current < 0)
            select(dir > 0 ? 0 : -1);
        else
            select(Math.max(0, current + dir));
    }

    onOpenChanged: {
        if (open)
            Qt.callLater(() => select(0));
    }

    Keys.onPressed: event => {
        const ctrl = event.modifiers & Qt.ControlModifier;
        const key = event.key;
        if (key === Qt.Key_Escape)
            root.close();
        else if (key === Qt.Key_PageDown || key === Qt.Key_End || (ctrl && key === Qt.Key_J))
            root.select(-1);
        else if (key === Qt.Key_PageUp || key === Qt.Key_Home || (ctrl && key === Qt.Key_K))
            root.select(0);
        else if (key === Qt.Key_Down || key === Qt.Key_J)
            root.step(1);
        else if (key === Qt.Key_Up || key === Qt.Key_K)
            root.step(-1);
        else
            return;
        event.accepted = true;
    }
}
