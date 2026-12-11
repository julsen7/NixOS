// Safe preview of the lock screen in a normal window. It does not lock anything.
// Run: qs -p environment/locktest.qml
import Quickshell
import qs.modules.lock

ShellRoot {
    FloatingWindow {
        implicitWidth: 1280
        implicitHeight: 800

        LockSurface {
            anchors.fill: parent
            message: "Testmodus: es wird nichts gesperrt"
            onSubmitted: console.log("Passwortfeld funktioniert")
        }
    }
}
