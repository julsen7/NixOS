//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import Quickshell
import qs.modules.bar
import qs.modules.controlcenter
import qs.modules.launcher
import qs.modules.lock
import qs.modules.notifications
import qs.modules.osd
import qs.modules.session
import qs.modules.settings
import qs.modules.switcher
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
    Switcher { }
    Lock { }
}
