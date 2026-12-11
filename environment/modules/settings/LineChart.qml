import QtQuick
import qs.config

// series: [{ values: [number|null, ...], color: color }]
Canvas {
    id: root

    property var series: []
    property real maxValue: 0           // 0 = scale to the data

    implicitHeight: 140

    onSeriesChanged: requestPaint()
    onWidthChanged: requestPaint()
    onVisibleChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();

        ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.08);
        for (let i = 0; i <= 4; i++) {
            const y = 1 + (height - 2) * i / 4;
            ctx.beginPath();
            ctx.moveTo(0, y);
            ctx.lineTo(width, y);
            ctx.stroke();
        }

        let top = maxValue;
        if (!top) {
            top = 1;
            for (const s of series)
                top = Math.max(top, ...s.values.filter(v => v !== null));
        }
        for (const s of series) {
            if (s.values.length < 2)
                continue;
            const step = width / (s.values.length - 1);
            ctx.strokeStyle = s.color;
            ctx.lineWidth = 2;
            ctx.beginPath();
            let drawing = false;
            s.values.forEach((v, i) => {
                if (v === null) {
                    drawing = false;
                    return;
                }
                const x = i * step;
                const y = height - 2 - (height - 4) * Math.min(1, v / top);
                drawing ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
                drawing = true;
            });
            ctx.stroke();
        }
    }
}
