import QtQuick
import qs.components
import qs.config

Rectangle {
    id: root

    property string message: ""
    signal submitted(string text)

    color: Theme.surface

    Column {
        anchors.centerIn: parent
        spacing: Theme.padding

        StyledText { text: "Locked. Type your password and press Enter." }

        Rectangle {
            width: 320
            height: 36
            radius: Theme.radius
            color: Theme.surfaceHigh

            TextInput {
                anchors.fill: parent
                anchors.margins: Theme.spacing
                focus: true
                echoMode: TextInput.Password
                color: Theme.text
                onAccepted: {
                    root.submitted(text);
                    clear();
                }
            }
        }

        StyledText { text: root.message; color: Theme.error }
    }
}
