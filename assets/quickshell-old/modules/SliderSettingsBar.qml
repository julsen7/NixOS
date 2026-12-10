import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

import "../"
import "../components"
import "../services"

Rectangle {
    id: root

    readonly property int padding: 40

    implicitWidth: sliderSettingsRow.implicitWidth + padding
    implicitHeight: 40

    color: Theme.bg
    bottomRightRadius: height / 2

    property int currentBrightness: 50

    property var appIcons: {
        "fallback": "",
        "kitty": "",
        "zen": "",
        "code": "󰨞",
        "spotify": "",
        "discord": "",
        "obsidian": "",
        "obs": "󱜠",
        "steam": "",
        "blender": "󰂫",
        "krita": "",
        "pinta": "",
        "virtual": "󰍺",
        "prism": "",
        "minecraft": "󰍳",
        "youtube": "",
        "twitch": "",
        "github": "",
        "gmail": "󰊫",
        "moodle": ""
    }

    HoverHandler {
        id: hoverHandler
        margin: root.height
    }

    y: hoverHandler.hovered ? 0 : -height

    Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }

    Process {
        running: true
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d %"]
        stdout: SplitParser {
            onRead: data => {
                let val = parseInt(data.trim())
                if (!isNaN(val)) root.currentBrightness = val
            }
        }
    }

    RowLayout {
        id: sliderSettingsRow
        anchors.fill: parent
        anchors.leftMargin: padding / 2
        anchors.rightMargin: padding / 2
        spacing: 20

        CustomText {
            text: ""
            font.pixelSize: 18

            TapHandler {
                onTapped: Quickshell.execDetached(["kitty"])
            }
            HoverHandler { cursorShape: Qt.PointingHandCursor }
        }

        RowLayout {
            spacing: 10

            CustomText {
                text: Pipewire.sourceMuted ? "" : ""
                font.pixelSize: 18

                HoverHandler { cursorShape: Qt.PointingHandCursor }

                TapHandler { onTapped: Pipewire.toggleSourceMuted() }
            }

            CustomSlider {
                icon: {
                    if (Pipewire.muted) return "󰖁";

                    let vol = Math.round(Pipewire.volume * 100);
                    if (vol === 0) return "";
                    if (vol < 33) return "";
                    if (vol < 66) return "";
                    return "";
                }
                sliderValue: Pipewire.source ? Math.round(Pipewire.volume * 100) : 50
                onMoved: Pipewire.setVolume(value / 100.0)

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Pipewire.toggleMuted()
                }
            }

            CustomSlider {
                icon: {
                    let brightness = Math.round(root.currentBrightness)
                    if (brightness === 0) return "󰃞"
                    if (brightness < 50) return "󰃝"
                    return "󰃠"
                }
                sliderValue: root.currentBrightness
                onMoved: Quickshell.execDetached(["brightnessctl", "set", Math.round(value) + "%"])
            }
        }
    }
}