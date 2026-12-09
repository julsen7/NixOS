import QtQuick
import Quickshell
import qs.components

StyledText {
    text: Qt.formatDateTime(clock.date, "ddd dd MMM  HH:mm")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
