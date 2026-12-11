pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Alt+Tab window switcher. The keys are bound in Hyprland and arrive here as
// global shortcuts, so their order is kept and no process has to be started.
Scope {
    id: root

    property bool open: false
    property int index: 0
    property var windows: []            // fixed while the switcher is open
    property var history: []            // most recently used first

    function remember(): void {
        const active = ToplevelManager.activeToplevel;
        if (active)
            history = [active, ...history.filter(w => w !== active && ToplevelManager.toplevels.values.includes(w))];
    }

    function step(direction: int): void {
        if (!open) {
            const rank = w => {
                const i = history.indexOf(w);
                return i < 0 ? history.length : i;
            };
            windows = [...ToplevelManager.toplevels.values].sort((a, b) => rank(a) - rank(b));
            if (windows.length === 0)
                return;
            // Start on the previous window if the first one already has focus.
            index = windows[0] === ToplevelManager.activeToplevel ? 0 : -direction;
            open = true;
        }
        index = (index + direction + windows.length) % windows.length;
    }

    function commit(): void {
        if (!open)
            return;
        open = false;
        windows[index]?.activate();
    }

    Component.onCompleted: remember()

    Connections {
        target: ToplevelManager
        function onActiveToplevelChanged(): void { root.remember(); }
    }

    GlobalShortcut { name: "switcherNext"; onPressed: root.step(1) }
    GlobalShortcut { name: "switcherPrev"; onPressed: root.step(-1) }
    GlobalShortcut { name: "switcherCommit"; onReleased: root.commit() }
    GlobalShortcut { name: "switcherCancel"; onPressed: root.open = false }

    LazyLoader {
        active: root.open

        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === Compositor.focusedOutput) ?? null
            implicitWidth: Math.min((screen?.width ?? 1280) - 80, list.contentWidth + Theme.padding * 2)
            implicitHeight: 190
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Rectangle {
                anchors.fill: parent
                radius: Theme.frameRadius
                color: Theme.surface
                border.color: Theme.surfaceHigh

                ListView {
                    id: list
                    anchors.fill: parent
                    anchors.margins: Theme.padding
                    orientation: ListView.Horizontal
                    spacing: Theme.spacing
                    clip: true
                    model: root.windows
                    currentIndex: root.index
                    highlightMoveDuration: Theme.animMs

                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        required property int index
                        readonly property string appId: modelData?.appId ?? ""

                        width: 168
                        height: list.height
                        radius: Theme.radius
                        color: ListView.isCurrentItem ? Theme.surfaceHigh : "transparent"
                        border.width: ListView.isCurrentItem ? 2 : 0
                        border.color: Theme.accent

                        Column {
                            anchors.centerIn: parent
                            width: parent.width - Theme.padding * 2
                            spacing: Theme.spacing

                            IconImage {
                                anchors.horizontalCenter: parent.horizontalCenter
                                implicitSize: 64
                                source: Quickshell.iconPath(DesktopEntries.heuristicLookup(card.appId)?.icon || card.appId, "application-x-executable")
                            }
                            StyledText {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: card.modelData?.title || card.appId
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.index = card.index;
                                root.commit();
                            }
                        }
                    }
                }
            }
        }
    }
}
