pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

// Shows while removable media is mounted: open it or eject it safely.
StatusItem {
    id: root

    readonly property bool menuOpen: menu.visible

    // Stays after a failed eject: the partitions are unmounted by then, and the
    // error would otherwise disappear together with the icon.
    visible: Drives.list.length > 0 || Drives.error !== ""
    icon: "\uf287"
    label: Drives.list.length > 1 ? String(Drives.list.length) : ""
    tooltip: "Wechseldatenträger"
    onClicked: menu.toggle(root)

    MenuPopup {
        id: menu
        implicitWidth: 340
        implicitHeight: Math.max(1, column.implicitHeight + Theme.padding * 2)

        // Nothing left to show, for example after ejecting the last medium.
        Connections {
            target: Drives
            function onListChanged(): void { if (Drives.list.length === 0 && Drives.error === "") menu.close(); }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.surface
            border.color: Theme.surfaceHigh
            radius: Theme.radius

            ColumnLayout {
                id: column
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: Theme.padding }
                spacing: Theme.padding

                Repeater {
                    model: Drives.list

                    ColumnLayout {
                        id: entry
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            Layout.fillWidth: true
                            text: entry.modelData.name + (entry.modelData.size > 0 ? "  •  " + Drives.format(entry.modelData.size) : "")
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: entry.modelData.mount
                            color: Theme.subtext
                            elide: Text.ElideMiddle
                        }
                        RowLayout {
                            spacing: Theme.spacing
                            TextButton { text: "Öffnen"; onClicked: { Drives.open(entry.modelData); menu.close(); } }
                            TextButton { text: "Aushängen"; enabled: !Drives.busy; onClicked: Drives.unmount(entry.modelData) }
                            TextButton { text: "Auswerfen"; enabled: !Drives.busy; onClicked: Drives.eject(entry.modelData) }
                        }
                    }
                }

                TextButton {
                    visible: Drives.error !== "" && Drives.list.length === 0
                    text: "Meldung schließen"
                    onClicked: { Drives.error = ""; menu.close(); }
                }

                StyledText {
                    visible: Drives.error !== ""
                    Layout.fillWidth: true
                    text: Drives.error
                    color: Theme.error
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
