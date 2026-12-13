import QtQuick
import qs.components
import qs.config
import qs.services

Rectangle {
    id: root

    property bool open: false
    property real maxWidth: 1600
    property real maxHeight: 600
    readonly property bool appMode: !search.text.startsWith(">")
    // Outward curves where the sheet meets the frame at the bottom.
    readonly property real flare: Math.max(0, Math.min(Theme.frameRadius, height - Theme.frameRadius - Theme.frameWidth))

    width: appMode || !open ? Math.min(600, maxWidth) : maxWidth
    height: !open ? 8 : appMode ? maxHeight : 250
    color: Theme.surface
    topLeftRadius: Theme.frameRadius
    topRightRadius: Theme.frameRadius
    clip: true

    Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    onOpenChanged: {
        if (open) {
            search.forceActiveFocus();
        } else {
            search.text = "";
            apps.currentIndex = 0;
        }
    }

    function done(): void {
        search.text = "";
        Visibility.closeAll();
    }

    Item {
        anchors.fill: parent
        anchors.margins: Theme.padding
        visible: root.height > 100

        AppList {
            id: apps
            anchors { top: parent.top; left: parent.left; right: parent.right; bottom: field.top; bottomMargin: Theme.padding }
            visible: root.appMode
            query: root.appMode ? search.text : ""
            onLaunched: root.done()
        }

        WallpaperPicker {
            id: wallpapers
            anchors.fill: apps
            visible: !root.appMode
        }

        Rectangle {
            id: field
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 48
            radius: Theme.radius
            color: Theme.surfaceHigh

            StyledText {
                id: glyph
                anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                text: ""
                font.pixelSize: 18
            }

            TextInput {
                id: search
                anchors { left: glyph.right; leftMargin: Theme.padding; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                clip: true

                onTextChanged: apps.currentIndex = 0
                onAccepted: root.appMode ? apps.launchCurrent() : wallpapers.applyCurrent()
                Keys.onEscapePressed: root.done()
                Keys.onUpPressed: apps.decrementCurrentIndex()
                Keys.onDownPressed: apps.incrementCurrentIndex()
                Keys.onLeftPressed: event => {
                    if (root.appMode) event.accepted = false;
                    else wallpapers.step(-1);
                }
                Keys.onRightPressed: event => {
                    if (root.appMode) event.accepted = false;
                    else wallpapers.step(1);
                }

                StyledText {
                    visible: search.text === ""
                    text: 'Suchen oder ">" für Wallpaper'
                    color: Theme.subtext
                }
            }
        }
    }
}
