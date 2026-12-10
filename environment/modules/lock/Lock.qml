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
        message = "Checking...";
        if (!pam.start()) {
            password = "";
            message = "Could not start authentication";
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
                root.message = "Wrong password";
            }
        }
    }

    WlSessionLock {
        locked: Visibility.locked

        WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                message: root.message
                onSubmitted: text => root.submit(text)
            }
        }
    }
}
