import QtQuick
import qs.components
import qs.services

TextButton {
    text: Audio.muted ? "Muted" : "Vol " + Math.round(Audio.volume * 100) + "%"
    onClicked: Visibility.toggle("controlCenter")

    WheelHandler {
        onWheel: event => Audio.setVolume(Audio.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
    }
}
