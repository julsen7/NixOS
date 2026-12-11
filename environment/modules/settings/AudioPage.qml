pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

SettingsPage {
    id: root

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outputs: nodes.filter(n => !n.isStream && n.isSink)
    readonly property var inputs: nodes.filter(n => !n.isStream && !n.isSink)
    // Streams are only listed once their properties are known, so that level
    // meters of other mixers (pavucontrol) can be left out.
    readonly property var streams: nodes.filter(n => n.isStream && n.ready && n.properties["stream.monitor"] !== "true")
    // An output stream is an application playing, an input stream one recording.
    readonly property var playing: streams.filter(n => n.isSink)
    readonly property var recording: streams.filter(n => !n.isSink)

    function appName(node: var): string {
        const app = node.properties["application.name"] || node.name;
        const media = node.properties["media.name"] || "";
        return media ? app + ": " + media : app;
    }

    // The device a stream is linked to right now.
    function current(stream: var): var {
        const link = Pipewire.linkGroups.values.find(l => stream.isSink ? l.source === stream : l.target === stream);
        return link ? (stream.isSink ? link.target : link.source) : null;
    }

    onVisibleChanged: if (visible) AudioDevices.refresh()

    // Notices plugged headphones; the lists only change when something differs.
    Timer {
        running: root.visible
        interval: 3000
        repeat: true
        onTriggered: AudioDevices.refresh()
    }

    PwObjectTracker { objects: root.nodes }

    SettingsGroup {
        title: "Ausgabe"

        StyledText { visible: root.outputs.length === 0; text: "Keine Ausgabegeräte"; color: Theme.subtext }
        Repeater {
            model: ScriptModel { values: root.outputs }
            AudioRow {
                required property var modelData
                node: modelData
                selectable: true
                isDefault: Pipewire.defaultAudioSink === modelData
                onChosen: Pipewire.preferredDefaultAudioSink = modelData
                ports: AudioDevices.sinks[modelData.name]?.ports ?? []
                activePort: AudioDevices.sinks[modelData.name]?.active ?? ""
                onPortRequested: port => AudioDevices.setPort("sink", modelData.name, port)
            }
        }
    }

    SettingsGroup {
        title: "Eingabe"

        StyledText { visible: root.inputs.length === 0; text: "Keine Eingabegeräte"; color: Theme.subtext }
        Repeater {
            model: ScriptModel { values: root.inputs }
            AudioRow {
                required property var modelData
                node: modelData
                selectable: true
                isDefault: Pipewire.defaultAudioSource === modelData
                onChosen: Pipewire.preferredDefaultAudioSource = modelData
                ports: AudioDevices.sources[modelData.name]?.ports ?? []
                activePort: AudioDevices.sources[modelData.name]?.active ?? ""
                onPortRequested: port => AudioDevices.setPort("source", modelData.name, port)
            }
        }
    }

    SettingsGroup {
        title: "Wiedergabe"

        StyledText { visible: root.playing.length === 0; text: "Keine Anwendung spielt etwas ab"; color: Theme.subtext }
        Repeater {
            model: ScriptModel { values: root.playing }
            AudioRow {
                required property var modelData
                node: modelData
                label: root.appName(modelData)
                targets: root.outputs
                currentTarget: root.current(modelData)
                onMoveRequested: device => AudioDevices.move(modelData, device)
            }
        }
    }

    SettingsGroup {
        title: "Aufnahme"

        StyledText { visible: root.recording.length === 0; text: "Keine Anwendung nimmt auf"; color: Theme.subtext }
        Repeater {
            model: ScriptModel { values: root.recording }
            AudioRow {
                required property var modelData
                node: modelData
                label: root.appName(modelData)
                targets: root.inputs
                currentTarget: root.current(modelData)
                onMoveRequested: device => AudioDevices.move(modelData, device)
            }
        }
    }

    SettingsGroup {
        title: "Geräteprofile"

        StyledText {
            visible: AudioDevices.error !== ""
            text: AudioDevices.error
            color: Theme.error
        }
        Repeater {
            model: AudioDevices.cards

            ColumnLayout {
                id: card
                required property var modelData
                Layout.fillWidth: true

                StyledText { text: card.modelData.label; font.bold: true }
                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.spacing

                    Repeater {
                        model: card.modelData.profiles
                        SettingsButton {
                            required property var modelData
                            text: modelData.label
                            highlighted: modelData.key === card.modelData.active
                            onClicked: AudioDevices.setProfile(card.modelData.name, modelData.key)
                        }
                    }
                }
            }
        }
    }
}
