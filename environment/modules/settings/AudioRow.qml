pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

// One device or application stream: marker, name, mute, volume and channel balance.
ColumnLayout {
    id: root

    required property var node
    property bool selectable: false
    property bool isDefault: false
    property string label: node?.description || node?.nickname || node?.name || ""
    property var targets: []            // devices a stream can be moved to
    property var currentTarget: null
    property var ports: []              // [{ key, label }] of a device
    property string activePort: ""
    property bool picking: false
    property bool balancing: false
    readonly property var channels: node?.audio?.channels ?? []
    readonly property bool stereo: channels.length === 2
    property real balanceBase: 0        // loudest channel when a drag started
    // Some devices list the right channel first.
    readonly property int leftIndex: channels[0] === PwAudioChannel.FrontRight ? 1 : 0

    // -100 (left only) to 100 (right only), 0 when both channels are equal.
    readonly property real balance: {
        const v = node?.audio?.volumes ?? [];
        if (v.length !== 2)
            return 0;
        const peak = Math.max(v[0], v[1]);
        if (peak <= 0)
            return 0;
        const l = v[leftIndex], r = v[1 - leftIndex];
        return (r >= l ? 1 - l / peak : -(1 - r / peak)) * 100;
    }

    function setBalance(b: real): void {
        const audio = node?.audio;
        if (!audio || audio.volumes.length !== 2)
            return;
        const peak = balanceBase > 0 ? balanceBase : Math.max(audio.volumes[0], audio.volumes[1]);
        const quieter = peak * (1 - Math.abs(b) / 100);
        const volumes = [];
        volumes[leftIndex] = b >= 0 ? quieter : peak;
        volumes[1 - leftIndex] = b >= 0 ? peak : quieter;
        audio.volumes = volumes;
    }
    signal chosen()
    signal moveRequested(var device)
    signal portRequested(string port)

    readonly property bool muted: node?.audio?.muted ?? false

    Layout.fillWidth: true
    spacing: 4

    RowLayout {
        spacing: Theme.spacing

        // Filled dot marks the default device; click to change it.
        Rectangle {
            visible: root.selectable
            implicitWidth: 18
            implicitHeight: 18
            radius: 9
            color: "transparent"
            border.width: 2
            border.color: root.isDefault ? Theme.accent : Theme.subtext

            Rectangle {
                anchors.centerIn: parent
                width: 8
                height: 8
                radius: 4
                visible: root.isDefault
                color: Theme.accent
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chosen()
            }
        }
        StyledText {
            Layout.fillWidth: true
            text: root.label + (root.isDefault ? "  (Standard)" : "")
            color: root.isDefault ? Theme.accent : Theme.text
            elide: Text.ElideRight
        }
        SettingsButton {
            readonly property string name: root.currentTarget?.description || "Gerät wählen"
            visible: root.targets.length > 0
            text: "→ " + (name.length > 28 ? name.slice(0, 27) + "…" : name) + " ▾"
            onClicked: root.picking = !root.picking
        }
        SettingsButton {
            visible: root.channels.length > 1
            text: "Balance"
            highlighted: root.balancing
            onClicked: root.balancing = !root.balancing
        }
        SettingsButton {
            text: root.muted ? "Stumm" : "Ton an"
            highlighted: root.muted
            onClicked: if (root.node?.audio) root.node.audio.muted = !root.muted
        }
    }

    RowLayout {
        BarSlider {
            Layout.fillWidth: true
            trackColor: Theme.surface
            to: 150
            value: Audio.peak(root.node) * 100
            opacity: root.muted ? 0.4 : 1
            onMoved: Audio.scale(root.node, value / 100, 1.5)
        }
        StyledText {
            Layout.preferredWidth: 48
            horizontalAlignment: Text.AlignRight
            text: Math.round(Audio.peak(root.node) * 100) + "%"
        }
    }

    Flow {
        visible: root.picking
        Layout.fillWidth: true
        spacing: Theme.spacing

        Repeater {
            model: root.picking ? root.targets : []
            SettingsButton {
                required property var modelData
                text: modelData.description || modelData.name
                highlighted: modelData === root.currentTarget
                onClicked: {
                    root.picking = false;
                    root.moveRequested(modelData);
                }
            }
        }
    }

    // Ports of a device, for example speakers or headphones.
    Flow {
        visible: root.ports.length > 1
        Layout.fillWidth: true
        spacing: Theme.spacing

        Repeater {
            model: root.ports
            SettingsButton {
                required property var modelData
                text: modelData.label
                highlighted: modelData.key === root.activePort
                onClicked: root.portRequested(modelData.key)
            }
        }
    }

    // Stereo: one slider from left to right, snapping to the middle.
    RowLayout {
        visible: root.balancing && root.stereo
        Layout.fillWidth: true

        StyledText { text: "L"; color: Theme.subtext }
        BarSlider {
            id: balanceSlider
            Layout.fillWidth: true
            trackColor: Theme.surface
            centered: true
            icon: "\u2194"
            from: -100
            to: 100
            // Not while dragging: the late replies would pull the handle back.
            Binding on value {
                when: !balanceSlider.pressed
                value: root.balance
                restoreMode: Binding.RestoreNone
            }
            onPressedChanged: root.balanceBase = pressed ? Audio.peak(root.node) : 0
            onMoved: root.setBalance(Math.abs(value) < 4 ? 0 : value)
        }
        StyledText { text: "R"; color: Theme.subtext }
    }

    // More channels: one slider each.
    Repeater {
        model: root.balancing && !root.stereo ? root.channels.length : 0

        RowLayout {
            id: channel
            required property int index

            StyledText {
                Layout.preferredWidth: 110
                text: PwAudioChannel.toString(root.channels[channel.index])
                color: Theme.subtext
                elide: Text.ElideRight
            }
            BarSlider {
                Layout.fillWidth: true
                trackColor: Theme.surface
                to: 150
                value: (root.node?.audio?.volumes[channel.index] ?? 0) * 100
                onMoved: {
                    const volumes = [...root.node.audio.volumes];
                    volumes[channel.index] = value / 100;
                    root.node.audio.volumes = volumes;
                }
            }
        }
    }
}
