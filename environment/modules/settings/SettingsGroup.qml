import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

Rectangle {
    id: root

    property alias title: heading.text
    property alias control: controls.data
    default property alias content: body.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 32
    radius: Theme.frameRadius
    color: Theme.surfaceHigh

    ColumnLayout {
        id: column
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        spacing: Theme.spacing

        RowLayout {
            StyledText {
                id: heading
                Layout.fillWidth: true
                font.pixelSize: 18
                font.bold: true
            }
            RowLayout { id: controls; spacing: Theme.spacing }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: Theme.spacing
        }
    }
}
