import QtQuick
import QtQuick.Layouts
import qs

// Label, slider and value, selectable as one control: ←/→ nudge, Home/End
// (or Ctrl+←/→) set 0 and 1. Enter/Space, or clicking the value when
// valueClickable, is a click (e.g. mute).
Selectable {
    id: root

    property string label
    property real value: 0
    // dimmed fill, e.g. when muted
    property bool active: true
    property string valueText: Theme.num(value)
    property color valueColor: Theme.fg
    property bool valueClickable: false

    signal moved(real value)
    signal nudged(int dir)

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Keys.onPressed: event => {
        const ctrl = event.modifiers & Qt.ControlModifier;
        if (event.key === Qt.Key_Home || (ctrl && event.key === Qt.Key_Left))
            root.moved(0);
        else if (event.key === Qt.Key_End || (ctrl && event.key === Qt.Key_Right))
            root.moved(1);
        else if (event.key === Qt.Key_Left)
            root.nudged(-1);
        else if (event.key === Qt.Key_Right)
            root.nudged(1);
        else
            return;
        event.accepted = true;
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -2
        color: root.selected ? Theme.hover : "transparent"
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 10

        Txt {
            Layout.preferredWidth: 28
            text: root.label
            color: Theme.muted
        }

        LevelBar {
            value: root.value
            active: root.active
            highlighted: root.selected
            onMoved: value => root.moved(value)
            onNudged: dir => root.nudged(dir)
        }

        Txt {
            Layout.preferredWidth: 32
            horizontalAlignment: Text.AlignRight
            text: root.valueText
            color: root.valueColor

            MouseArea {
                anchors.fill: parent
                enabled: root.valueClickable
                cursorShape: Qt.PointingHandCursor
                onClicked: root.clicked()
            }
        }
    }
}
