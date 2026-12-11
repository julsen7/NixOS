import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.services

Scope {
    id: root

    property string password: ""
    property string message: ""

    function submit(text: string): void {
        if (pam.active || text === "")
            return;
        password = text;
        message = "Prüfe...";
        if (!pam.start()) {
            password = "";
            message = "Anmeldung konnte nicht gestartet werden";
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
            }
        }
        onError: {
            root.password = "";
            root.message = "Fehler bei der Anmeldung";
        }
    }

    WlSessionLock {
        locked: Visibility.locked

        WlSessionLockSurface {
            color: "black"

            LockSurface {
                anchors.fill: parent
                message: root.message
                busy: pam.active
                onSubmitted: text => root.submit(text)
            }
        }
    }
}
