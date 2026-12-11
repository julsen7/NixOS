import QtQuick
import qs.components
import qs.config

// Icon with optional label and tooltip.
Item {
    id: root

    property string icon: ""
    property color iconColor: Theme.accent
    property string label: ""
    property real iconWidth: 0          // fixed width for icons that change
    property string tooltip: ""
    readonly property bool hovered: mouse.containsMouse

    signal clicked()
    signal rightClicked()

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: Theme.spacing

        StyledText {
            text: root.icon
            color: root.iconColor
            font.pixelSize: 18
            width: root.iconWidth || implicitWidth
            horizontalAlignment: Text.AlignHCenter
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledText {
            visible: text !== ""
            text: root.label
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }

    HoverTip {
        target: root
        text: root.tooltip
        shown: root.hovered
    }
}
