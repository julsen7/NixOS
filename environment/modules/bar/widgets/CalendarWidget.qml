pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config

ColumnLayout {
    spacing: Theme.spacing

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        font.pixelSize: 36
        font.bold: true
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.padding

        Repeater {
            model: [-1, 0, 1]       // yesterday, today, tomorrow

            StyledText {
                required property int modelData
                readonly property var day: {
                    const d = new Date(clock.date);
                    d.setDate(d.getDate() + modelData);
                    return d;
                }

                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDateTime(day, "ddd") + "\n" + day.getDate()
                color: modelData === 0 ? Theme.accent : Theme.subtext
                font.bold: modelData === 0
            }
        }
    }
}
