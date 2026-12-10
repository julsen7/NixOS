import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

Popup {
    panelWidth: 320
    panelHeight: 190
    anchors { top: true; right: true }
    margins { top: Config.bar.height + Theme.spacing; right: Theme.spacing }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacing

        StyledText { text: "Volume " + Math.round(Audio.volume * 100) + "%" }
        Meter {
            Layout.fillWidth: true
            value: Audio.volume
            onMoved: v => Audio.setVolume(v)
        }
        TextButton {
            text: "Mute"
            highlighted: Audio.muted
            onClicked: Audio.toggleMute()
        }
        TextButton {
            text: "Wi-Fi"
            highlighted: Network.wifiEnabled
            onClicked: Network.toggleWifi()
        }
        TextButton {
            text: "Do not disturb"
            highlighted: Notifs.doNotDisturb
            onClicked: Notifs.doNotDisturb = !Notifs.doNotDisturb
        }
    }
}
