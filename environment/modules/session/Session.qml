pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

Scope {
    LazyLoader {
        active: Visibility.session

        Popup {
            id: popup
            panelWidth: 520
            panelHeight: 70

            Row {
                id: buttons
                anchors.centerIn: parent
                spacing: Theme.spacing
                focus: true

                property int current: 0
                readonly property var actions: [
                    { label: "Lock", run: () => Visibility.lock() },
                    { label: "Suspend", run: () => { Visibility.lock(); Quickshell.execDetached(["systemctl", "suspend"]); } },
                    { label: "Log out", run: () => Compositor.logout() },
                    { label: "Reboot", run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
                    { label: "Shut down", run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
                ]

                function step(delta: int): void {
                    current = (current + delta + actions.length) % actions.length;
                }
                function activate(): void {
                    actions[current].run();
                }

                Keys.onLeftPressed: step(-1)
                Keys.onUpPressed: step(-1)
                Keys.onBacktabPressed: step(-1)
                Keys.onRightPressed: step(1)
                Keys.onDownPressed: step(1)
                Keys.onTabPressed: step(1)
                Keys.onReturnPressed: activate()
                Keys.onEnterPressed: activate()
                Keys.onSpacePressed: activate()

                Repeater {
                    model: buttons.actions

                    TextButton {
                        required property var modelData
                        required property int index

                        text: modelData.label
                        highlighted: buttons.current === index
                        onHoveredChanged: if (hovered) buttons.current = index
                        onClicked: modelData.run()
                    }
                }
            }
        }
    }
}
