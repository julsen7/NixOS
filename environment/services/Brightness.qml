pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int percent: 50
    property bool available: false

    function refresh(): void {
        reader.running = true;
    }

    function set(value: real): void {
        percent = Math.max(1, Math.round(value));   // never fully black
        Quickshell.execDetached(["brightnessctl", "-c", "backlight", "set", percent + "%"]);
    }

    Process {
        id: reader
        running: true
        // Output: name,class,current,percent%,max
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = parseInt(text.split(",")[3]);
                root.available = !isNaN(value);
                if (root.available)
                    root.percent = value;
            }
        }
    }
}
