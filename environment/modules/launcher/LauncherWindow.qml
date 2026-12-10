pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.utils

Popup {
    id: root
    panelWidth: 480
    panelHeight: 420

    function launch(entry: var): void {
        if (!entry)
            return;
        entry.execute();
        Visibility.closeAll();
    }

    TextInput {
        id: input
        width: parent.width
        focus: true
        color: Theme.text
        font.pixelSize: Theme.fontSize + 4
        onTextChanged: list.currentIndex = 0
        onAccepted: root.launch(list.model[list.currentIndex])
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()

        StyledText {
            visible: input.text === ""
            text: "Search apps..."
            color: Theme.subtext
        }
    }

    ListView {
        id: list
        anchors { top: input.bottom; topMargin: Theme.padding; bottom: parent.bottom }
        width: parent.width
        clip: true
        model: Search.apps(input.text)

        delegate: TextButton {
            required property var modelData
            required property int index

            width: list.width
            text: modelData.name
            highlighted: ListView.isCurrentItem
            onClicked: root.launch(modelData)
        }
    }
}
