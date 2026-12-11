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

    // Level meters are capture streams themselves, so leave them out.
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio
        && n.name !== "quickshell-peak-monitor" && n.properties["stream.monitor"] !== "true")
    readonly property var outputs: nodes.filter(n => !n.isStream && n.isSink)
    readonly property var inputs: nodes.filter(n => !n.isStream && !n.isSink)
    // An output stream is an application playing, an input stream one recording.
    readonly property var playing: nodes.filter(n => n.isStream && n.isSink)
    readonly property var recording: nodes.filter(n => n.isStream && !n.isSink)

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

    // Moves a stream to the device after its current one.
    function cycle(stream: var, devices: var): void {
        if (devices.length > 0)
            AudioDevices.move(stream, devices[(devices.indexOf(current(stream)) + 1) % devices.length]);
    }

    onVisibleChanged: if (visible) AudioDevices.refresh()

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
                metering: root.visible
                onChosen: Pipewire.preferredDefaultAudioSink = modelData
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
                metering: root.visible
                onChosen: Pipewire.preferredDefaultAudioSource = modelData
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
                targetLabel: root.current(modelData)?.description || "Gerät wechseln"
                metering: root.visible
                onMoveRequested: root.cycle(modelData, root.outputs)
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
                targetLabel: root.current(modelData)?.description || "Gerät wechseln"
                metering: root.visible
                onMoveRequested: root.cycle(modelData, root.inputs)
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
