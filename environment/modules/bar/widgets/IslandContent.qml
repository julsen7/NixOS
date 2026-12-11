import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
    spacing: Theme.padding * 2.5

    MediaWidget {}
    CalendarWidget {}
    WeatherWidget {}
}
