pragma ComponentBehavior: Bound
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config

// The same menu for every tray icon, drawn by the shell instead of the toolkit.
MenuPopup {
    id: root

    property var stack: []              // root menu, then each open submenu
    property var current: null          // opener of the menu being shown

    function open(item: Item, menu: var): void {
        const again = visible && target === item;
        close();
        if (again)
            return;
        stack = [menu];
        toggle(item);
    }

    function update(): void {
        current = openers.objectAt(stack.length - 1);
    }

    onDismissed: stack = []

    // One opener per level. Quickshell destroys a menu and all of its submenus
    // as soon as nothing holds it, so switching a single opener to a submenu
    // (udiskie's "Managed devices") left that submenu empty.
    Instantiator {
        id: openers
        model: ScriptModel { values: root.stack }

        delegate: QsMenuOpener {
            required property var modelData
            required property int index
            menu: modelData
            // The program rebuilt its menu and this submenu is gone.
            onMenuChanged: if (!menu && index > 0) {
                const level = index;
                Qt.callLater(() => root.stack = root.stack.slice(0, level));
            }
        }
        onObjectAdded: root.update()
        onObjectRemoved: root.update()
    }

    implicitWidth: 260
    implicitHeight: Math.max(1, column.implicitHeight + Theme.spacing * 2)

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.surfaceHigh
        radius: Theme.radius

        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: Theme.spacing }

            MenuRow {
                visible: root.stack.length > 1
                text: "‹ Zurück"
                onClicked: root.stack = root.stack.slice(0, -1)
            }

            Repeater {
                model: root.current?.children ?? null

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
                                root.stack = [...root.stack, entry.modelData];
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
