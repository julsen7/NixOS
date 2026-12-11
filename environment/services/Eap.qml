pragma Singleton

import Quickshell
import Quickshell.Io

// Creates WPA-Enterprise profiles such as eduroam.
Singleton {
    id: root

    property string message: ""
    property bool failed: false
    readonly property bool busy: process.running
    property string pending: ""

    // Values arrive as arguments, the password only through stdin.
    readonly property string script: `IFS= read -r password
out=$(nmcli connection add type wifi con-name "$1" ifname "*" ssid "$1" \\
  wifi-sec.key-mgmt wpa-eap 802-1x.eap "$2" 802-1x.phase2-auth "$3" \\
  802-1x.identity "$4" 802-1x.domain-suffix-match "$5" 802-1x.ca-cert "$6" \\
  802-1x.anonymous-identity "$7") || exit 1
id=$(printf "%s" "$out" | sed -n "s/.*(\\([0-9a-f-]\\{36\\}\\)).*/\\1/p")
printf "set 802-1x.password %s\\nsave\\nquit\\n" "$password" | nmcli connection edit uuid "$id" >/dev/null || exit 1
nmcli --wait 30 connection up uuid "$id" || { nmcli connection delete uuid "$id" >/dev/null; exit 1; }`

    function connectNetwork(ssid: string, o: var): void {
        if (process.running)
            return;
        pending = o.password;
        failed = false;
        message = "Verbinde mit " + ssid + "...";
        process.command = ["sh", "-c", script, "sh", ssid, o.eap, o.phase2,
            o.identity, o.domain, o.caCert, o.anonymous];
        process.stdinEnabled = true;
        process.running = true;
    }

    Process {
        id: process
        environment: ({ LC_ALL: "C.UTF-8" })
        stderr: StdioCollector { id: errors }

        onStarted: {
            write(root.pending + "\n");
            root.pending = "";
            stdinEnabled = false;
        }
        onExited: code => {
            root.failed = code !== 0;
            root.message = code === 0 ? ""
                : "Anmeldung fehlgeschlagen. Zugangsdaten und Domain prüfen. " + errors.text.trim();
        }
    }
}
