// SDDM-Greeter. Orbital.qml wird beim Bauen aus environment/modules/lock kopiert.
import QtQuick

Orbital {
    id: root

    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    readonly property var user: users.count > 0 ? users.objectAt(userIndex % users.count) : null
    readonly property var session: sessions.count > 0 ? sessions.objectAt(sessionIndex % sessions.count) : null

    width: 1920
    height: 1080
    userName: user ? (user.realName || user.login) : ""
    sessionName: session ? session.title : ""

    onUserClicked: userIndex = (userIndex + 1) % users.count
    onSessionClicked: sessionIndex = (sessionIndex + 1) % sessions.count
    onRebootClicked: sddm.reboot()
    onShutdownClicked: sddm.powerOff()
    onSubmitted: password => sddm.login(user.login, password, sessionIndex)

    Instantiator {
        id: users
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
            readonly property string login: name
        }
    }
    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject {
            required property string name
            readonly property string title: name
        }
    }

    Connections {
        target: sddm
        function onLoginFailed(): void { root.fail(); }
    }
}
