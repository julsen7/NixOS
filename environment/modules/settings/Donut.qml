import QtQuick
import qs.components
import qs.config

Item {
    id: root

    property real value: 0              // 0..1
    property color color: Theme.accent
    property string label: Math.round(value * 100) + "%"

    implicitWidth: 150
    implicitHeight: 150

    Canvas {
        id: ring
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const r = Math.min(width, height) / 2 - 9;
            const start = -Math.PI / 2;
            ctx.lineWidth = 14;
            ctx.strokeStyle = Theme.surface;
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
            ctx.stroke();
            if (root.value <= 0)
                return;
            ctx.strokeStyle = root.color;
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, r, start, start + 2 * Math.PI * Math.min(1, root.value));
            ctx.stroke();
        }
    }
    onValueChanged: ring.requestPaint()
    onColorChanged: ring.requestPaint()

    StyledText {
        anchors.centerIn: parent
        text: root.label
        font.pixelSize: 26
        font.bold: true
    }
}
