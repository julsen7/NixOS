import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

ColumnLayout {
    spacing: Theme.padding

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.padding * 2

        StyledText {
            text: Weather.icon
            font.pixelSize: 56
        }
        ColumnLayout {
            StyledText {
                text: Weather.temp
                font.pixelSize: 32
                font.bold: true
            }
            StyledText {
                text: Weather.description
                font.bold: true
            }
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.padding * 1.5

        StyledText { text: "  " + Weather.sunrise }
        StyledText { text: "  " + Weather.sunset }
    }
}
