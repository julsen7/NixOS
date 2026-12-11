import QtQuick
import QtQuick.Layouts
import qs.config

// Scrollable column of groups.
Flickable {
    id: root
    default property alias content: column.data

    contentWidth: width
    contentHeight: column.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
        id: column
        width: root.width
        spacing: Theme.padding
    }
}
