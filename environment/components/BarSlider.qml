import QtQuick
import QtQuick.Controls.Basic
import qs.config

// Slider with an icon in the handle. Shows the value while dragging.
Slider {
    id: root

    property string icon: ""
    property color trackColor: Theme.surfaceHigh
    signal rightClicked()

    implicitWidth: 150
    implicitHeight: 28
    from: 0
    to: 100
    stepSize: 1

    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + (root.availableHeight - height) / 2
        width: root.availableWidth
        height: 18
        radius: height / 2
        color: root.trackColor

        Rectangle {
            width: root.visualPosition * parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }

    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        implicitWidth: 28
        implicitHeight: 28
        radius: height / 2
        color: Theme.surfaceHigh

        StyledText {
            anchors.centerIn: parent
            text: root.pressed ? Math.round(root.value) : root.icon
            font.pixelSize: root.pressed ? 12 : 16
        }
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: root.rightClicked()
    }
}
