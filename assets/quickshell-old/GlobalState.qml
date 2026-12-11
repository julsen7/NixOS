pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property bool isLocked: false
    property bool isSettingsOpen: false
    property int settingsTab: 0
}