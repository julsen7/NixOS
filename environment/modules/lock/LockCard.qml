import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    default property alias content: body.data

    Layout.fillWidth: true
    implicitHeight: body.implicitHeight + 40
    radius: Theme.frameRadius
    color: Theme.surfaceHigh
    clip: true

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 20
        spacing: Theme.spacing
    }
}
