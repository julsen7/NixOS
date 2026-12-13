pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services
import qs.utils

ListView {
    id: root

    property string query: ""
    signal launched()

    // Entries that are not desktop files.
    readonly property var extras: [{
        name: "Settings",
        genericName: "Einstellungen",
        comment: "Netzwerk, VPN und Bluetooth",
        icon: Quickshell.shellPath("assets/settings_icon.jpg"),
        action: () => Visibility.openSettings(0)
    }]

    function launch(app: var): void {
        if (!app)
            return;
        root.launched();
        if (app.action) {
            app.action();
            return;
        }
        // Started through uwsm so apps survive a restart of the shell.
        const terminal = app.runInTerminal ? ["kitty", "-e"] : [];
        Quickshell.execDetached({
            command: ["uwsm", "app", "--", ...terminal, ...app.command],
            workingDirectory: app.workingDirectory || Quickshell.env("HOME")
        });
    }

    function launchCurrent(): void {
        launch(model[currentIndex]);
    }

    model: Search.apps(query, extras)
    clip: true
    spacing: Theme.spacing
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Theme.animMs

    ScrollBar.vertical: ScrollBar {
        visible: root.contentHeight > root.height
        contentItem: Rectangle {
            implicitWidth: 6
            radius: 3
            color: Theme.accent
        }
    }

    delegate: Rectangle {
        id: row
        required property var modelData
        required property int index

        width: root.width - 10
        height: 68
        radius: Theme.frameRadius
        color: mouse.containsMouse || ListView.isCurrentItem ? Theme.surfaceHover : Theme.surfaceHigh
        border.width: ListView.isCurrentItem || mouse.containsMouse ? 2 : 0
        border.color: Theme.outline

        Behavior on color { ColorAnimation { duration: Theme.animMs } }

        IconImage {
            id: icon
            anchors { left: parent.left; leftMargin: Theme.padding; verticalCenter: parent.verticalCenter }
            implicitSize: 44
            source: {
                const name = row.modelData.icon || "";
                return name.startsWith("/") ? "file://" + name
                    : Quickshell.iconPath(name, "application-x-executable");
            }
        }

        Column {
            anchors { left: icon.right; leftMargin: Theme.padding; right: parent.right; rightMargin: Theme.padding; verticalCenter: parent.verticalCenter }

            StyledText {
                width: parent.width
                text: row.modelData.name
                elide: Text.ElideRight
            }
            StyledText {
                width: parent.width
                text: row.modelData.comment || row.modelData.genericName || ""
                color: Theme.subtext
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.launch(row.modelData)
        }
    }
}
