# myshell

Quickshell starter template for Hyprland.

## Requirements
Quickshell 0.3+, Hyprland, PipeWire, NetworkManager, UPower.

## Install
Put this folder at `~/.config/quickshell/myshell`, then run `qs -c myshell`.
Stop mako/dunst first. Optional settings: copy `config.example.json` to
`~/.config/myshell/config.json`.

## Keybinds

hyprland.lua:

    hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c myshell ipc call panels toggle launcher"))
    hl.bind("SUPER + A", hl.dsp.exec_cmd("qs -c myshell ipc call panels toggle controlCenter"))
    hl.bind("SUPER + X", hl.dsp.exec_cmd("qs -c myshell ipc call panels toggle session"))

hyprland.conf:

    bind = SUPER, SPACE, exec, qs -c myshell ipc call panels toggle launcher
    bind = SUPER, A, exec, qs -c myshell ipc call panels toggle controlCenter
    bind = SUPER, X, exec, qs -c myshell ipc call panels toggle session

## Lock screen warning
Test it with a TTY (Ctrl+Alt+F3) ready. If the shell dies while locked, the
compositor keeps the session locked. It authenticates through PAM.

## Adding a feature
1. Data or actions: new singleton in `services/`.
2. UI: new folder in `modules/`, using `components/` and `Theme`.
3. Add it to `shell.qml`.
