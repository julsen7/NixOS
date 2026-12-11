pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services

// Hardware monitor and notifications.
ColumnLayout {
    spacing: 20

    LockCard {
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.padding

            Repeater {
                model: {
                    const list = [
                        { title: "󰍛 " + SystemInfo.cpuTemp, value: SystemInfo.cpuLoad },
                        { title: "󰘚 RAM", value: SystemInfo.ramLoad }
                    ];
                    const bat = UPower.displayDevice;
                    if (bat?.isLaptopBattery)
                        list.push({ title: "󰁹 BAT", value: Math.round(bat.percentage * 100) + "%" });
                    return list;
                }

                Rectangle {
                    id: tile
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                    radius: Theme.radius
                    color: Theme.surface

                    Column {
                        anchors.centerIn: parent
                        StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.title; color: Theme.accent }
                        StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.value; font.pixelSize: 22; font.bold: true }
                    }
                }
            }
        }
    }

    LockCard {
        Layout.fillHeight: true

        StyledText { text: "Benachrichtigungen"; font.pixelSize: 18; font.bold: true }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: Theme.spacing
            model: Notifs.missed

            delegate: Rectangle {
                id: note
                required property var modelData

                width: list.width
                height: 44
                radius: Theme.radius
                color: Theme.surface

                StyledText {
                    anchors.fill: parent
                    anchors.margins: Theme.padding
                    elide: Text.ElideRight
                    text: note.modelData.app + (Config.lock.showNotificationText ? ": " + note.modelData.summary : "")
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: list.count === 0
                horizontalAlignment: Text.AlignHCenter
                color: Theme.subtext
                text: "󰂛\nKeine Benachrichtigungen"
            }
        }
    }
}
