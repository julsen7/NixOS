pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.Notifications
import qs.components
import qs.config

Rectangle {
    id: card
    required property Notification modelData
    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

    width: parent?.width ?? 0
    implicitHeight: content.implicitHeight + Theme.padding * 2
    radius: Theme.radius
    color: Theme.surface
    border.color: critical ? Theme.error : Theme.surfaceHigh

    Timer {
        running: !card.critical && !hover.hovered
        interval: Config.notifications.timeoutMs
        onTriggered: card.modelData.expire()
    }

    HoverHandler { id: hover }
    TapHandler { onTapped: card.modelData.dismiss() }

    Column {
        id: content
        x: Theme.padding
        y: Theme.padding
        width: parent.width - Theme.padding * 2
        spacing: Theme.spacing / 2

        StyledText {
            width: parent.width
            text: card.modelData.summary
            font.bold: true
            elide: Text.ElideRight
        }
        StyledText {
            width: parent.width
            text: card.modelData.body
            color: Theme.subtext
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
        }
        Row {
            spacing: Theme.spacing
            Repeater {
                model: card.modelData.actions
                TextButton {
                    required property NotificationAction modelData
                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
