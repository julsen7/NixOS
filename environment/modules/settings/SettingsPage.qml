import QtQuick
import QtQuick.Controls.Basic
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

    ScrollBar.vertical: ScrollBar {
        policy: root.contentHeight > root.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
        contentItem: Rectangle {
            implicitWidth: 6
            radius: 3
            color: parent.pressed || parent.hovered ? Theme.accent : Theme.subtext
        }
    }

    ColumnLayout {
        id: column
        width: root.width - 14           // leaves room for the scrollbar
        spacing: Theme.padding
    }
}
