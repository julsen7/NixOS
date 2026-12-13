import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.services

Scope {
    id: root

    property string password: ""
    property string message: ""
    signal failed

    function submit(text: string): void {
        if (pam.active || text === "")
            return;
        password = text;
        message = "Prüfe...";
        if (!pam.start()) {
            password = "";
            message = "Anmeldung konnte nicht gestartet werden";
            failed();
        }
    }

    PamContext {
        id: pam

        onPamMessage: {
            if (responseRequired)
                respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.message = "";
                Visibility.locked = false;
            } else {
                root.message = "Falsches Passwort";
                root.failed();
            }
        }
        onError: {
            root.password = "";
            root.message = "Fehler bei der Anmeldung";
            root.failed();
        }
    }

    WlSessionLock {
        locked: Visibility.locked

        WlSessionLockSurface {
            color: "black"

            LockSurface {
                id: surface
                anchors.fill: parent
                message: root.message
                busy: pam.active
                onSubmitted: password => root.submit(password)

                Connections {
                    target: root
                    function onFailed(): void { surface.fail(); }
                }
            }
        }
    }
}
