import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

RowLayout {
    id: root

    required property var screen
    property bool active: false
    readonly property bool busy: volumeSlider.pressed || brightnessSlider.pressed

    spacing: Theme.padding * 1.5

    onActiveChanged: if (active) Brightness.refresh()

    // Picks up changes made with the brightness keys while the tab is open.
    Timer {
        running: root.active && !root.busy
        interval: 1000
        repeat: true
        onTriggered: Brightness.refresh()
    }

    StatusItem {
        icon: ""
        tooltip: "Terminal"
        onClicked: Quickshell.execDetached(["uwsm", "app", "--", "kitty"])
    }

    Workspaces { screen: root.screen }

    StatusItem {
        icon: Audio.micMuted ? "" : ""
        tooltip: (Audio.micMuted ? "Mikrofon stumm" : "Mikrofon an") + " (Rechtsklick: Audio-Einstellungen)"
        iconWidth: 22
        onClicked: Audio.toggleMic()
        onRightClicked: Visibility.openSettings(2)
    }

    BarSlider {
        id: volumeSlider
        value: Audio.volume * 100
        icon: Audio.muted ? "󰖁"
            : value < 1 ? ""
            : value < 33 ? ""
            : value < 66 ? "" : ""
        onMoved: Audio.setVolume(value / 100)
        onMiddleClicked: Audio.toggleMute()
        onRightClicked: Visibility.openSettings(2)
    }

    BarSlider {
        id: brightnessSlider
        visible: Brightness.available       // hidden on desktops without backlight
        value: Brightness.percent
        icon: value < 1 ? "󰃞" : value < 50 ? "󰃝" : "󰃠"
        onMoved: Brightness.set(value)
    }
}
