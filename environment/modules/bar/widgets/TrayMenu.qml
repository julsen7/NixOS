pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components
import qs.config

// The same menu for every tray icon, drawn by the shell instead of the toolkit.
PopupWindow {
    id: root

    property Item target: null
    property var handle: null
    property var parents: []            // menus above the open submenu

    function open(item: Item, menu: var): void {
        const again = visible && target === item;
        close();
        if (again)
            return;
        target = item;
        handle = menu;
        visible = true;
    }

    function close(): void {
        visible = false;
        parents = [];
        handle = null;
    }

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    implicitWidth: 260
    implicitHeight: Math.max(1, column.implicitHeight + Theme.spacing * 2)
    color: "transparent"

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.close()
    }

    QsMenuOpener {
        id: opener
        menu: root.handle
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.surfaceHigh
        radius: Theme.radius

        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: Theme.spacing }

            MenuRow {
                visible: root.parents.length > 0
                text: "‹ Zurück"
                onClicked: {
                    root.handle = root.parents[root.parents.length - 1];
                    root.parents = root.parents.slice(0, -1);
                }
            }

            Repeater {
                model: opener.children

                Item {
                    id: entry
                    required property var modelData

                    width: column.width
                    height: modelData.isSeparator ? 9 : row.height

                    Rectangle {
                        visible: entry.modelData.isSeparator
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 1
                        color: Theme.surfaceHigh
                    }

                    MenuRow {
                        id: row
                        visible: !entry.modelData.isSeparator
                        width: parent.width
                        // "_" marks the keyboard shortcut letter in GTK menus.
                        text: entry.modelData.text.replace(/_(?!_)/, "")
                        icon: entry.modelData.icon
                        active: entry.modelData.enabled
                        mark: entry.modelData.buttonType === QsMenuButtonType.None ? ""
                            : entry.modelData.checkState === Qt.Checked ? "●" : "○"
                        arrow: entry.modelData.hasChildren
                        onClicked: {
                            if (entry.modelData.hasChildren) {
                                root.parents = [...root.parents, root.handle];
                                root.handle = entry.modelData;
                            } else {
                                entry.modelData.triggered();
                                root.close();
                            }
                        }
                    }
                }
            }
        }
    }

    component MenuRow: Rectangle {
        id: menuRow

        property string text: ""
        property string icon: ""
        property string mark: ""
        property bool arrow: false
        property bool active: true
        signal clicked()

        width: parent?.width ?? 0
        height: 30
        radius: 8
        color: area.containsMouse && active ? Theme.surfaceHigh : "transparent"
        opacity: active ? 1 : 0.45

        Row {
            anchors { left: parent.left; leftMargin: Theme.spacing; verticalCenter: parent.verticalCenter }
            spacing: Theme.spacing

            StyledText {
                visible: menuRow.mark !== ""
                text: menuRow.mark
                color: Theme.accent
            }
            IconImage {
                visible: menuRow.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 16
                source: menuRow.icon
            }
            StyledText {
                width: Math.min(implicitWidth, menuRow.width - 80)
                text: menuRow.text
                elide: Text.ElideRight
            }
        }
        StyledText {
            visible: menuRow.arrow
            anchors { right: parent.right; rightMargin: Theme.spacing; verticalCenter: parent.verticalCenter }
            text: "›"
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: menuRow.active
            cursorShape: Qt.PointingHandCursor
            onClicked: menuRow.clicked()
        }
    }
}
