pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.utils

Row {
    id: root
    required property var screen
    spacing: Theme.spacing / 2

    Repeater {
        model: ScriptModel { values: Compositor.workspacesFor(root.screen) }

        Rectangle {
            id: pill
            required property var modelData
            readonly property bool highlighted: modelData.active
            readonly property color foreground: highlighted ? Theme.surface : Theme.text
            readonly property var windows: modelData.toplevels.values

            implicitWidth: (windows.length > 0 ? icons.implicitWidth : number.implicitWidth) + Theme.padding * 2
            implicitHeight: number.implicitHeight + Theme.spacing
            radius: Theme.radius
            color: highlighted ? Theme.accent : mouse.containsMouse ? Theme.surfaceHigh : "transparent"

            Behavior on color { ColorAnimation { duration: Theme.animMs } }

            StyledText {
                id: number
                anchors.centerIn: parent
                visible: pill.windows.length === 0
                text: pill.modelData.id
                color: pill.foreground
            }

            Row {
                id: icons
                anchors.centerIn: parent
                spacing: Theme.spacing

                Repeater {
                    model: pill.windows

                    Item {
                        id: icon
                        required property var modelData
                        // The settings window is Quickshell's own, so it has no
                        // app id of its own and is told apart by its title.
                        readonly property bool settings: modelData.wayland?.appId === "org.quickshell"
                            && modelData.title === "Settings"

                        implicitWidth: settings ? 16 : glyph.implicitWidth
                        implicitHeight: number.implicitHeight

                        StyledText {
                            id: glyph
                            anchors.centerIn: parent
                            visible: !icon.settings
                            text: Icons.forApp(icon.modelData.wayland?.appId)
                            color: pill.foreground
                        }

                        // The picture is black on transparent: recolour it.
                        Image {
                            anchors.centerIn: parent
                            visible: icon.settings
                            width: 16
                            height: 16
                            source: icon.settings ? Quickshell.shellPath("assets/settings_icon.jpg") : ""
                            sourceSize.width: 64
                            sourceSize.height: 64
                            mipmap: true
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                brightness: 1
                                colorization: 1
                                colorizationColor: pill.foreground
                            }
                        }
                    }
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Compositor.focusWorkspace(pill.modelData.id)
            }
        }
    }
}
