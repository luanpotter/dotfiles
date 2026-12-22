import QtQuick
import Quickshell

// #menu mode: the bar's widgets (its items with one, in bar order, by their
// bar label); picking one shows it in the launcher (see Launcher's
// WidgetHost).
Scope {
    id: root

    // the bar items with a widget: each has name, detail and widget
    property var items: []

    // one of `items` was picked, to show its widget
    signal picked(var item)

    // matches the start of the name, or anywhere in the description; items
    // the bar hides (e.g. no battery) are left out
    function matches(item, query) {
        return item.visible && (item.name.startsWith(query) || item.detail.includes(query));
    }

    function row(item) {
        return {
            label: item.name,
            detail: item.detail,
            keepOpen: true,
            run: () => root.picked(item)
        };
    }

    function rows(text) {
        const q = text.trim().toLowerCase();
        return items.filter(i => matches(i, q)).map(row);
    }
}
