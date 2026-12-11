import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// The password column is kept self-contained. The side columns are loaded
// separately, so an error there cannot take away the password field.
Rectangle {
    id: root

    property string message: ""
    property bool busy: false
    signal submitted(string text)

    function submit(): void {
        if (busy || field.text === "")
            return;
        submitted(field.text);
        field.clear();
    }

    color: "black"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.centerIn: parent
        width: 1600
        height: 1000
        scale: Math.min(1, root.width / 1640, root.height / 1040)
        radius: Theme.frameRadius
        color: Theme.surface

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 40

            Loader {
                Layout.preferredWidth: 480
                Layout.fillHeight: true
                source: "LeftColumn.qml"
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 10000
                spacing: 40

                Item { Layout.fillHeight: true }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    font.pixelSize: 110
                    font.bold: true
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "dddd • d. MMM").toUpperCase()
                    color: Theme.subtext
                    font.bold: true
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 150
                    radius: 75
                    color: Theme.surfaceHigh

                    StyledText {
                        anchors.centerIn: parent
                        text: ""
                        font.pixelSize: 50
                    }
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 400
                    Layout.preferredHeight: 48
                    radius: Theme.radius
                    color: Theme.surfaceHigh

                    StyledText {
                        anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                        text: "󰌾"
                        font.pixelSize: 18
                    }

                    TextInput {
                        id: field
                        anchors { fill: parent; leftMargin: 52; rightMargin: 20 }
                        verticalAlignment: TextInput.AlignVCenter
                        focus: true
                        echoMode: TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                        color: Theme.text
                        clip: true
                        onAccepted: root.submit()
                        Component.onCompleted: forceActiveFocus()

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: field.text === ""
                            text: "Passwort eingeben"
                            color: Theme.subtext
                        }
                    }
                }

                TextButton {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 40
                    text: "Entsperren"
                    highlighted: true
                    onClicked: root.submit()
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.message
                    color: Theme.error
                }

                Item { Layout.fillHeight: true }
            }

            Loader {
                Layout.preferredWidth: 480
                Layout.fillHeight: true
                source: "RightColumn.qml"
            }
        }
    }
}
