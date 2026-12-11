//@ pragma UseQApplication

import Quickshell
import qs.modules.bar
import qs.modules.controlcenter
import qs.modules.launcher
import qs.modules.lock
import qs.modules.notifications
import qs.modules.osd
import qs.modules.session
import qs.modules.settings
import qs.modules.wallpaper

ShellRoot {
    id: root

    Wallpaper { }
    Bar { }
    ControlCenter { }
    Launcher { }
    Notifications { }
    Osd { }
    Session { }
    Settings { }
    Lock { }
}
