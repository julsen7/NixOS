import QtQuick
import QtQuick.Controls.Basic
import qs.config

// Slider with an icon in the handle. Shows the value while dragging.
Slider {
    id: root

    property string icon: ""
    property color trackColor: Theme.surfaceHigh
    property bool centered: false       // fill from the middle, for balance
    signal rightClicked()
    signal middleClicked()

    implicitWidth: 240
    implicitHeight: 36
    from: 0
    to: 100
    stepSize: 1

    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + (root.availableHeight - height) / 2
        width: root.availableWidth
        height: 20
        radius: height / 2
        color: root.trackColor

        Rectangle {
            x: root.centered ? Math.min(root.visualPosition, 0.5) * parent.width : 0
            width: root.centered ? Math.abs(root.visualPosition - 0.5) * parent.width
                : root.visualPosition * parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }

    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        implicitWidth: 36
        implicitHeight: 36
        radius: height / 2
        color: root.pressed ? Theme.accent : Theme.text

        StyledText {
            anchors.centerIn: parent
            text: root.pressed ? Math.round(root.value) : root.icon
            color: Theme.surface
            font.pixelSize: root.pressed ? 15 : 20
            font.bold: root.pressed
        }
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: root.rightClicked()
    }
    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: root.middleClicked()
    }
}
