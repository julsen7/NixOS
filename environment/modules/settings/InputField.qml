import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

Rectangle {
    id: root

    property alias text: input.text
    property alias echoMode: input.echoMode
    property string placeholder: ""
    signal accepted()

    function clear(): void { input.clear(); }
    function focusInput(): void { input.forceActiveFocus(); }

    Layout.fillWidth: true
    implicitHeight: 36
    radius: Theme.radius
    color: Theme.surface
    border.color: input.activeFocus ? Theme.accent : "transparent"

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: Theme.padding; rightMargin: Theme.padding }
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        clip: true
        selectByMouse: true
        onAccepted: root.accepted()

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.subtext
        }
    }
}
