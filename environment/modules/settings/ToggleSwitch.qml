import QtQuick
import qs.config

// Only reports clicks; "checked" always follows the real system state.
Rectangle {
    id: root

    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 46
    implicitHeight: 24
    radius: height / 2
    color: checked ? Theme.accent : Theme.surface
    opacity: enabled ? 1 : 0.4

    Rectangle {
        width: 18
        height: 18
        radius: 9
        y: 3
        x: root.checked ? root.width - width - 3 : 3
        color: Theme.text

        Behavior on x { NumberAnimation { duration: Theme.animMs } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
