import QtQuick

// Shows a widget from its component (sourceComponent): drives its `open` and
// passes on its close requests.
Loader {
    id: root

    property bool open: false
    readonly property Widget widget: item as Widget

    signal closeRequested

    // pass the keyboard on to the widget
    focus: true

    Binding {
        when: root.widget !== null
        target: root.widget
        property: "open"
        value: root.open
    }

    Connections {
        target: root.widget
        function onClose() {
            root.closeRequested();
        }
    }
}
