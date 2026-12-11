pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

RowLayout {
    id: root
    spacing: 0

    readonly property var tabs: [
        { icon: "", title: "Network" },
        { icon: "󰂯", title: "Bluetooth" },
        { icon: "", title: "Audio" },
        { icon: "", title: "Battery" },
        { icon: "", title: "Storage" }
    ]

    Column {
        Layout.preferredWidth: 220
        Layout.alignment: Qt.AlignTop
        Layout.margins: 20
        spacing: 10

        Repeater {
            model: root.tabs

            Rectangle {
                id: tab
                required property var modelData
                required property int index
                readonly property bool current: Visibility.settingsTab === index

                width: parent.width
                height: 45
                radius: Theme.radius
                color: current ? Theme.accent : mouse.containsMouse ? Theme.surfaceHigh : "transparent"

                StyledText {
                    anchors { left: parent.left; leftMargin: 15; verticalCenter: parent.verticalCenter }
                    text: tab.modelData.icon + "  " + tab.modelData.title
                    color: tab.current ? Theme.surface : Theme.text
                    font.pixelSize: 16
                    font.bold: tab.current
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Visibility.settingsTab = tab.index
                }
            }
        }
    }

    Rectangle {
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        color: Theme.surfaceHigh
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: 20
        spacing: 20

        RowLayout {
            Layout.fillWidth: true

            StyledText {
                Layout.fillWidth: true
                text: root.tabs[Visibility.settingsTab].title
                font.pixelSize: 26
                font.bold: true
            }
            Rectangle {
                implicitWidth: 34
                implicitHeight: 34
                radius: 17
                color: closeArea.containsMouse ? Theme.error : Theme.surfaceHigh

                StyledText {
                    anchors.centerIn: parent
                    text: "✕"
                    color: closeArea.containsMouse ? Theme.surface : Theme.text
                    font.pixelSize: 16
                }
                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Visibility.settings = false
                }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: Visibility.settingsTab

            NetworkPage {}
            BluetoothPage {}
            AudioPage {}
            BatteryPage {}
            StoragePage {}
        }
    }
}
