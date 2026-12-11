pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.modules.bar.widgets
import qs.services

// Weather, system info and media.
ColumnLayout {
    spacing: 20

    LockCard {
        Layout.fillHeight: true

        StyledText { Layout.alignment: Qt.AlignHCenter; text: Weather.description; font.pixelSize: 18; font.bold: true }
        StyledText { Layout.alignment: Qt.AlignHCenter; text: Weather.temp + "  " + Weather.icon; font.pixelSize: 36; font.bold: true }
        StyledText { Layout.alignment: Qt.AlignHCenter; text: "Gefühlt " + Weather.feelsLike; color: Theme.subtext }
        StyledText { Layout.alignment: Qt.AlignHCenter; text: "Max " + Weather.high + " • Min " + Weather.low; font.bold: true }
        Item { Layout.fillHeight: true }

        StyledText { text: "󰥔  Stündlich"; font.bold: true }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.padding * 2

            Repeater {
                model: Weather.hourly

                ColumnLayout {
                    id: hour
                    required property var modelData

                    StyledText { Layout.alignment: Qt.AlignHCenter; text: hour.modelData.temp + "°"; font.bold: true }
                    StyledText { Layout.alignment: Qt.AlignHCenter; text: hour.modelData.icon; font.pixelSize: 20 }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: hour.modelData.rain + "%"
                        color: hour.modelData.rain > 30 ? Theme.accent : Theme.subtext
                    }
                    StyledText { Layout.alignment: Qt.AlignHCenter; text: hour.modelData.hour }
                }
            }
        }
    }

    LockCard {
        StyledText { text: "  " + SystemInfo.user + ".sh"; font.pixelSize: 18; color: Theme.subtext }

        RowLayout {
            spacing: 30

            StyledText { text: ""; font.pixelSize: 100; color: Theme.accent }
            ColumnLayout {
                Repeater {
                    model: [
                        "OS   : " + SystemInfo.os,
                        "WM   : " + SystemInfo.wm,
                        "USER : " + SystemInfo.user,
                        "UP   : " + SystemInfo.uptime
                    ]
                    StyledText {
                        required property string modelData
                        text: modelData
                        font.pixelSize: 20
                        font.bold: true
                    }
                }
            }
        }
    }

    LockCard {
        MediaWidget { Layout.alignment: Qt.AlignHCenter }
    }
}
