import QtQuick
import QtQuick.Layouts
import qs

// A value between ‹ and › buttons, selectable as one control: ←/→ or the
// buttons step it; Enter/Space or clicking the value is a click.
Selectable {
    id: root

    property string text

    signal stepped(int dir)

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left)
            root.stepped(-1);
        else if (event.key === Qt.Key_Right)
            root.stepped(1);
        else
            return;
        event.accepted = true;
    }

    component Arrow: Rectangle {
        id: arrow

        property string glyph

        signal clicked

        implicitWidth: glyphLabel.implicitWidth + 14
        implicitHeight: glyphLabel.implicitHeight + 8
        color: "transparent"
        border.color: Theme.border
        border.width: 1

        Txt {
            id: glyphLabel
            anchors.centerIn: parent
            text: arrow.glyph
            color: Theme.muted
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: arrow.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.selected ? Theme.hover : "transparent"
    }

    RowLayout {
        id: row
        anchors.fill: parent

        Arrow {
            glyph: "‹"
            onClicked: root.stepped(-1)
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.text

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.clicked()
            }
        }

        Arrow {
            glyph: "›"
            onClicked: root.stepped(1)
        }
    }
}
