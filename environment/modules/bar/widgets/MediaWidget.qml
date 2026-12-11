import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

RowLayout {
    spacing: Theme.padding * 1.5

    ClippingRectangle {
        Layout.preferredWidth: 120
        Layout.preferredHeight: 120
        radius: 15
        color: Theme.surfaceHigh

        StyledText {
            anchors.centerIn: parent
            visible: cover.status !== Image.Ready
            text: Media.icon
            font.pixelSize: 40
        }
        Image {
            id: cover
            anchors.fill: parent
            source: Media.artUrl
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
        }
    }

    ColumnLayout {
        spacing: Theme.spacing

        StyledText {
            Layout.preferredWidth: 200
            text: Media.title
            font.pixelSize: 18
            font.bold: true
            elide: Text.ElideRight
        }
        StyledText {
            Layout.preferredWidth: 200
            text: Media.artist
            color: Theme.subtext
            elide: Text.ElideRight
        }
        RowLayout {
            spacing: Theme.spacing

            TextButton { text: ""; onClicked: Media.previous() }
            TextButton { text: Media.playing ? "" : ""; onClicked: Media.togglePlaying() }
            TextButton { text: ""; onClicked: Media.next() }
        }
    }
}
