import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.components
import qs.config

// One device or application stream: marker, name, mute, volume and level meter.
ColumnLayout {
    id: root

    required property var node
    property bool selectable: false
    property bool isDefault: false
    property string label: node?.description || node?.nickname || node?.name || ""
    property string targetLabel: ""
    property bool metering: false
    signal chosen()
    signal moveRequested()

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
            visible: root.targetLabel !== ""
            text: "→ " + (root.targetLabel.length > 28 ? root.targetLabel.slice(0, 27) + "…" : root.targetLabel)
            onClicked: root.moveRequested()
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
            value: (root.node?.audio?.volume ?? 0) * 100
            opacity: root.muted ? 0.4 : 1
            onMoved: if (root.node?.audio) root.node.audio.volume = value / 100
        }
        StyledText {
            Layout.preferredWidth: 48
            horizontalAlignment: Text.AlignRight
            text: Math.round((root.node?.audio?.volume ?? 0) * 100) + "%"
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 3
        radius: 2
        color: Theme.surface

        Rectangle {
            width: parent.width * Math.min(1, monitor.peak)
            height: parent.height
            radius: 2
            color: Theme.accent
        }
    }

    PwNodePeakMonitor {
        id: monitor
        node: root.node
        enabled: root.metering && !root.muted
    }
}
