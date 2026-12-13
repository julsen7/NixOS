pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color surface: "#050505"
    readonly property color surfaceHigh: "#303030"
    readonly property color surfaceHover: "#404040"   // hovered rows and pills
    readonly property color outline: "#707070"        // borders of selected rows
    readonly property color text: "#e0e0e0"
    readonly property color subtext: "#888888"
    readonly property color accent: "#24bd5c"
    readonly property color error: "#ff5555"

    readonly property int spacing: 8
    readonly property int padding: 12
    readonly property int radius: 12

    readonly property int frameWidth: 6
    readonly property int frameRadius: 20

    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property int fontSize: 14

    readonly property int animMs: 150
}
