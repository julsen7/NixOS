// Orbital / Clockwork. Angepasst nach Darkkal44/qylock (GPL-3.0, siehe
// LICENSE.orbital), in der Fassung aus Ryoku-dev/ryoku.
// Schrift: Outfit Black (SIL Open Font License 1.1).
//
// Reines QtQuick, damit Quickshell-Lock und SDDM-Greeter dieselbe Datei nutzen.
pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: root

    property string userName: ""
    property string sessionName: "" // leer = Sitzungswahl ausblenden
    property string message: ""
    property bool busy: false
    property bool clock24h: true // false = 12h mit AM/PM wie in Ryoku
    property bool windup: true // Aufdreh-Animation mit Blitz beim Entsperren

    signal submitted(string password)
    signal userClicked
    signal sessionClicked
    signal rebootClicked
    signal shutdownClicked

    function fail(): void {
        reset();
        failed = true;
        shake.restart();
    }

    readonly property real s: Math.min(height / 768, width / 1365)
    readonly property color mainText: "#ffffff"
    readonly property color dimText: "#666666"
    readonly property var clockLocale: Qt.locale("de_DE")

    property bool failed: false
    property bool winding: false
    property string pending: ""
    property date now: new Date()
    property real windupOffset: 0
    readonly property real windupProgress: windupOffset / 150000
    property real boomScale: 1
    property real boomOpacity: 0
    property real jitterX: 0
    property real jitterY: 0
    property real sparks: 0

    color: "black"

    FontLoader { id: outfit; source: "Outfit-Black.ttf" }

    component Label: Text {
        font.family: outfit.name
        font.weight: Font.Black
        textFormat: Text.PlainText
        color: root.dimText
    }

    // ── Uhrzeit ─────────────────────────────────────────────────────────
    function ringAngle(ms: real, period: real): real {
        return -(ms / period) * 360;
    }
    function sample(): void {
        const d = new Date();
        now = d;
        // Ziel liegt 1 s voraus, die lineare Animation läuft damit flüssig.
        const sec = d.getSeconds() * 1000 + d.getMilliseconds() + 1000;
        secondRing.angle = ringAngle(sec, 60000);
        minuteRing.angle = ringAngle(d.getMinutes() * 60000 + sec, 3600000);
    }
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.sample() }

    // ── Entsperren ──────────────────────────────────────────────────────
    function start(): void {
        if (winding || busy || field.text === "")
            return;
        failed = false;
        pending = field.text;
        if (!windup) {
            send();
            return;
        }
        winding = true;
        windupAnim.restart();
        boomTimer.restart();
    }
    function send(): void {
        const password = pending;
        pending = "";
        field.clear();
        watchdog.restart();
        submitted(password);
    }
    function reset(): void {
        watchdog.stop();
        boomTimer.stop();
        windupAnim.stop();
        boom.stop();
        winding = false;
        pending = "";
        windupOffset = 0;
        boomScale = 1;
        boomOpacity = 0;
        sparks = 0;
        jitterX = 0;
        jitterY = 0;
        field.clear();
        field.forceActiveFocus();
    }

    // Tab und Pfeiltasten wandern durch Passwortfeld und Aktionen.
    function step(from: Item, delta: int): void {
        const order = [field, sessionAction, rebootAction, shutdownAction, userAction].filter(i => i.visible);
        const i = order.indexOf(from);
        order[(i + delta + order.length) % order.length].forceActiveFocus();
    }

    NumberAnimation { id: windupAnim; target: root; property: "windupOffset"; from: 0; to: 150000; duration: 1600; easing.type: Easing.InQuint }
    Timer { id: boomTimer; interval: 1450; onTriggered: boom.restart() }
    ParallelAnimation {
        id: boom
        onFinished: root.send()
        NumberAnimation { target: root; property: "boomScale"; to: 35; duration: 150; easing.type: Easing.InQuad }
        NumberAnimation { target: root; property: "boomOpacity"; to: 1; duration: 120; easing.type: Easing.InQuad }
    }
    // Bleibt eine Antwort aus, darf der weiße Blitz nicht stehen bleiben.
    Timer { id: watchdog; interval: 8000; onTriggered: root.reset() }
    Timer {
        interval: 16
        repeat: true
        running: root.winding
        onTriggered: {
            const intensity = root.windupProgress * 32 * root.s;
            root.jitterX = (Math.random() - 0.5) * intensity;
            root.jitterY = (Math.random() - 0.5) * intensity;
            root.sparks = root.windupProgress > 0.2 ? (root.windupProgress - 0.2) * 2.2 : 0;
        }
    }

    // ── Ringe ───────────────────────────────────────────────────────────
    component Ring: Item {
        id: ring

        property real angle: 0
        property real radius: 0
        property real spin: 1
        property real majorWidth: 2
        property real majorLength: 18
        property real minorLength: 10
        property real fontSize: 22
        property real labelInset: 35

        x: 40 * root.s - radius
        y: root.height / 2 - radius
        z: 10
        width: radius * 2
        height: width
        rotation: angle
        Behavior on rotation {
            RotationAnimation { duration: 1000; direction: RotationAnimation.Shortest }
        }

        Item {
            anchors.fill: parent
            rotation: -root.windupOffset * ring.spin

            Repeater {
                model: 60

                Item {
                    id: tick
                    required property int index
                    readonly property real base: index * 6
                    readonly property real rad: base * Math.PI / 180
                    readonly property bool major: index % 5 === 0
                    readonly property real spotlight: {
                        let a = (base + ring.rotation - root.windupOffset * ring.spin) % 360;
                        if (a > 180)
                            a -= 360;
                        if (a < -180)
                            a += 360;
                        return Math.max(0, 1 - Math.abs(a) / 4);
                    }

                    Rectangle {
                        x: ring.radius + ring.radius * Math.cos(tick.rad) - width / 2
                        y: ring.radius + ring.radius * Math.sin(tick.rad) - height / 2
                        width: (tick.major ? ring.majorWidth : 1) * root.s
                        height: (tick.major ? ring.majorLength : ring.minorLength) * root.s
                        rotation: tick.base + 90
                        antialiasing: true
                        color: Qt.rgba(1, 1, 1, tick.spotlight > 0 ? 1 : tick.major ? 0.3 : 0.15)
                    }
                    Label {
                        readonly property real r: ring.radius - ring.labelInset * root.s
                        visible: tick.major
                        x: ring.radius + r * Math.cos(tick.rad) - width / 2
                        y: ring.radius + r * Math.sin(tick.rad) - height / 2
                        rotation: tick.base
                        text: String(tick.index).padStart(2, "0")
                        font.pixelSize: ring.fontSize * root.s
                        color: Qt.rgba(1, 1, 1, tick.spotlight > 0 ? 0.4 + tick.spotlight * 0.6 : 0.25)
                    }
                }
            }
        }
    }

    // ── Uhr ─────────────────────────────────────────────────────────────
    Item {
        width: parent.width
        height: parent.height
        x: root.jitterX
        y: root.jitterY
        transform: Scale { origin.x: 400 * root.s; origin.y: root.height / 2; xScale: root.boomScale; yScale: root.boomScale }

        Rectangle {
            id: pill
            x: 270 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: 330 * root.s
            height: 90 * root.s
            radius: height / 2
            color: "#080808"
            border.color: root.winding ? "#444444" : "#1a1a1a"
            border.width: root.s

            Rectangle {
                x: 170 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: root.s
                height: 35 * root.s
                color: root.winding ? "#ffffff" : "#222222"
            }
        }

        Repeater {
            model: 60

            Rectangle {
                readonly property real a: Math.random() * 6.28
                readonly property real v: 400 + Math.random() * 900
                readonly property real dim: Math.random() > 0.4 ? 1 : 0.2
                z: 50
                visible: root.sparks > 0
                x: 440 * root.s + Math.cos(a) * v * root.s * root.sparks
                y: root.height / 2 + Math.sin(a) * v * root.s * root.sparks
                width: 2 * root.s
                height: (1 + 12 * root.sparks) * root.s
                radius: width / 2
                rotation: a * 180 / Math.PI + 90
                opacity: root.sparks * dim
            }
        }

        Ring { id: minuteRing; radius: 320 * root.s; spin: 5 }
        Ring { id: secondRing; radius: 480 * root.s; spin: 10; majorWidth: 1.5; majorLength: 13; minorLength: 8; fontSize: 16; labelInset: 30 }

        Label {
            anchors { right: pill.left; rightMargin: 40 * root.s; verticalCenter: parent.verticalCenter }
            text: String(root.clock24h ? root.now.getHours() : root.now.getHours() % 12 || 12).padStart(2, "0")
            font.pixelSize: 110 * root.s
            color: root.mainText
        }
        Column {
            anchors { left: pill.right; leftMargin: 110 * root.s; verticalCenter: parent.verticalCenter }
            spacing: 5 * root.s

            Label {
                visible: !root.clock24h
                text: root.now.getHours() < 12 ? "AM" : "PM"
                font.pixelSize: 18 * root.s
                color: root.mainText
            }
            Label {
                text: root.now.toLocaleDateString(root.clockLocale, "dd MMM yyyy").toUpperCase()
                font.pixelSize: 13 * root.s
                font.letterSpacing: 4 * root.s
                color: "#555555"
            }
            Label {
                text: root.now.toLocaleDateString(root.clockLocale, "dddd").toUpperCase()
                font.pixelSize: 18 * root.s
                font.letterSpacing: 8 * root.s
                color: root.mainText
            }
        }
    }

    // ── Bedienelemente ──────────────────────────────────────────────────
    component Action: Item {
        id: action
        property string label: ""
        property real size: 10
        property real spacing: 3
        signal clicked

        implicitWidth: caption.implicitWidth + 20 * root.s
        implicitHeight: caption.implicitHeight

        readonly property bool active: mouse.containsMouse || activeFocus

        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        Keys.onSpacePressed: clicked()
        Keys.onTabPressed: root.step(action, 1)
        Keys.onBacktabPressed: root.step(action, -1)
        Keys.onRightPressed: root.step(action, 1)
        Keys.onDownPressed: root.step(action, 1)
        Keys.onLeftPressed: root.step(action, -1)
        Keys.onUpPressed: root.step(action, -1)
        Keys.onEscapePressed: field.forceActiveFocus()

        Label {
            id: caption
            anchors { right: parent.right; rightMargin: action.active ? 15 * root.s : 0 }
            text: action.label.toUpperCase()
            font.pixelSize: action.size * root.s
            font.letterSpacing: action.spacing * root.s
            color: action.active ? root.mainText : root.dimText
            Behavior on anchors.rightMargin { NumberAnimation { duration: 200 } }
            Behavior on color { ColorAnimation { duration: 200 } }
        }
        Label {
            anchors { left: caption.right; leftMargin: 4 * root.s; verticalCenter: caption.verticalCenter }
            text: "✦"
            font.pixelSize: 8 * root.s
            color: root.mainText
            opacity: action.active ? 1 : 0
        }
        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: action.clicked() }
    }

    component Divider: Rectangle {
        width: root.s
        height: 10 * root.s
        color: "#1a1a1a"
        anchors.verticalCenter: parent.verticalCenter
    }

    Item {
        anchors.fill: parent
        visible: root.boomOpacity === 0

        Row {
            anchors { right: parent.right; rightMargin: 80 * root.s; top: parent.top; topMargin: 50 * root.s }
            spacing: 25 * root.s

            Action { id: sessionAction; visible: root.sessionName !== ""; label: root.sessionName; onClicked: root.sessionClicked() }
            Divider { visible: root.sessionName !== "" }
            Action { id: rebootAction; label: "Neustart"; onClicked: root.rebootClicked() }
            Divider {}
            Action { id: shutdownAction; label: "Herunterfahren"; onClicked: root.shutdownClicked() }
        }

        Column {
            id: panel
            property real nudge: 0
            anchors { right: parent.right; rightMargin: 80 * root.s + nudge; bottom: parent.bottom; bottomMargin: 80 * root.s }
            width: 350 * root.s
            spacing: 8 * root.s

            Action { id: userAction; anchors.right: parent.right; anchors.rightMargin: -20 * root.s; label: root.userName; size: 18; spacing: 8; onClicked: root.userClicked() }

            Item {
                width: parent.width
                height: 30 * root.s

                TextInput {
                    id: field
                    anchors.fill: parent
                    focus: true
                    readOnly: root.winding || root.busy
                    echoMode: TextInput.Password
                    passwordCharacter: "✦"
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    horizontalAlignment: TextInput.AlignRight
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: root.dimText
                    font.family: outfit.name
                    font.pixelSize: 14 * root.s
                    font.letterSpacing: 10 * root.s
                    cursorDelegate: Item {}
                    onAccepted: root.start()
                    onTextEdited: root.failed = false
                    Keys.onEscapePressed: clear()
                    Keys.onTabPressed: root.step(field, 1)
                    Keys.onBacktabPressed: root.step(field, -1)
                    Keys.onUpPressed: root.step(field, -1)
                    Keys.onDownPressed: root.step(field, 1)
                    Component.onCompleted: forceActiveFocus()
                }
                Label {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    visible: field.text === ""
                    text: "PASSWORT EINGEBEN"
                    font.pixelSize: 10 * root.s
                    font.letterSpacing: 4 * root.s
                    color: "#333333"
                }
            }

            Action { anchors.right: parent.right; anchors.rightMargin: -20 * root.s; opacity: field.text !== "" ? 1 : 0; enabled: field.text !== ""; label: "Entsperren"; size: 11; spacing: 4; onClicked: root.start() }

            Label {
                width: parent.width
                height: 15 * root.s
                horizontalAlignment: Text.AlignRight
                text: root.failed && root.message === "" ? "ZUGRIFF VERWEIGERT" : root.message.toUpperCase()
                font.pixelSize: 10 * root.s
                font.letterSpacing: 2 * root.s
                color: "#ff4444"
            }
        }
    }

    SequentialAnimation {
        id: shake
        NumberAnimation { target: panel; property: "nudge"; to: 10 * root.s; duration: 50 }
        NumberAnimation { target: panel; property: "nudge"; to: -10 * root.s; duration: 50 }
        NumberAnimation { target: panel; property: "nudge"; to: 0; duration: 50 }
    }

    Rectangle { anchors.fill: parent; z: 100; color: "white"; opacity: root.boomOpacity }

    // Kreisförmiges Aufblenden: ein Ring mit sehr breitem Rand, dessen Loch wächst.
    Rectangle {
        id: curtain
        // Fortschritt statt fester Zielgröße: die Fläche bekommt ihre endgültige
        // Auflösung oft erst nach dem Start (Greeter auf dem Hauptmonitor).
        property real progress: 0
        readonly property real hole: progress * diag / 2
        readonly property real diag: Math.sqrt(root.width * root.width + root.height * root.height)
        anchors.centerIn: parent
        z: 200
        width: 2 * (hole + diag)
        height: width
        radius: width / 2
        color: "transparent"
        border.color: "black"
        border.width: diag
        visible: progress < 1

        NumberAnimation on progress { from: 0; to: 1; duration: 800; easing.type: Easing.InOutCubic }
    }
}
