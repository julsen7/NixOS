import QtQuick
import Quickshell
import qs.components

StyledText {
    property string format: "HH:mm"

    text: Qt.formatDateTime(clock.date, format)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
