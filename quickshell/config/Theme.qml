pragma Singleton
import QtQuick
import Quickshell

// Design tokens. Modules never hardcode colors, sizes or durations.
Singleton {
    readonly property color surface: "#1e1e2e"
    readonly property color surfaceHigh: "#313244"
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#a6adc8"
    readonly property color accent: "#89b4fa"
    readonly property color error: "#f38ba8"

    readonly property int spacing: 8
    readonly property int padding: 12
    readonly property int radius: 12
    readonly property string fontFamily: "sans-serif"
    readonly property int fontSize: 13
    readonly property int animMs: 150
}
