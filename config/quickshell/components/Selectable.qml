import QtQuick

// Base of the keyboard-selectable controls (MenuRow, PanelButton, LevelRow,
// StepperRow). The focused one is its widget's selection: the keys move it (see
// Widget), and so does moving the pointer onto one. Enter or Space clicks it,
// Delete right-clicks it.
Item {
    id: root

    // `focus` rather than `activeFocus`, so the selection still shows while
    // the window doesn't have the keyboard
    readonly property bool selected: focus

    signal clicked
    signal rightClicked

    activeFocusOnTab: true

    Keys.onReturnPressed: root.clicked()
    Keys.onEnterPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Keys.onDeletePressed: root.rightClicked()

    HoverHandler {
        onPointChanged: {
            if (hovered)
                root.forceActiveFocus();
        }
    }
}
