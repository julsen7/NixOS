{ config, pkgs, lib, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  home.stateVersion = "26.05";

  # THEME & CURSOR
  gtk = {
    enable = true;
    theme.package = pkgs.graphite-gtk-theme.override { tweaks = [ "black" ]; };
    theme.name = "Graphite-Dark";
    iconTheme.package = pkgs.adwaita-icon-theme;
    iconTheme.name = "Adwaita";
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };

  # SYSTEM
  xdg.enable = true;
  xdg.configFile = {
    "obs-studio/basic".source = ./assets/obs-studio/basic;
    "obs-studio/user.ini".source = ./assets/obs-studio/user.ini;
  };
  xdg.desktopEntries."com.obsproject.Studio" = {
    name = "OBS Studio";
    exec = "nvidia-offload obs";
    icon = "com.obsproject.Studio";
    comment = "Free and open source software for video recording and live streaming";
    categories = [ "AudioVideo" "Recorder" ];
    terminal = false;
  };
  home.file = {
    "wallpaper".source = ./wallpaper;
  };
  services.hyprpolkitagent.enable = true;

  # PACKAGES
  programs.home-manager.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    systemd.enable = false;
    extraConfig = ''
      -- Monitors
      hl.monitor({
        output   = "HDMI-A-1",
        mode     = "2560x1440@144",
        position = "0x0",
        scale    = 1,
      })

      hl.monitor({
        output   = "eDP-1",
        mode     = "1920x1080@144",
        position = "2560x500",
        scale    = 1,
      })

      hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = 1,
      })

      -- Workspaces
      for i = 1, 3 do
        hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1", persistent = true })
      end

      for i = 4, 6 do
        hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", persistent = true })
      end

      -- Startup
      hl.on("hyprland.start", function()
        hl.exec_cmd("uwsm app -- discord --start-minimized")
        hl.exec_cmd("uwsm app -- spotify", { workspace = "6 silent" })

        hl.dispatch(hl.dsp.focus({ workspace = "1" }))
        hl.exec_cmd("xrandr --output HDMI-A-1 --primary")
      end)

      hl.window_rule({ name = "qs-settings", match = { class = "org.quickshell", title = "Settings" }, float = true })

      -- General
      hl.config({
        general = {
          border_size = 0,
          gaps_in = 5,
          gaps_out = 10,
          resize_on_border = true,
        },
        decoration = {
          rounding = 20,
          shadow = {
            enabled = true,
            range = 10,
            color = "rgba(000000ee)",
          },
        },
        input = {
          kb_layout = "de",
        },
      })

      -- Keybinds
      hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c default ipc call panels toggle launcher"))
      hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs -c default ipc call panels toggle session"))
      hl.bind("SUPER + Q", hl.dsp.window.close())
      hl.bind("SUPER + F", hl.dsp.window.float({ action = "toggle" }))
      hl.bind("ALT + TAB", hl.dsp.global("quickshell:switcherNext"))
      hl.bind("ALT + SHIFT + TAB", hl.dsp.global("quickshell:switcherPrev"))
      hl.bind("ALT + ESCAPE", hl.dsp.global("quickshell:switcherCancel"))
      hl.bind("ALT + ALT_L", hl.dsp.global("quickshell:switcherCommit"), { release = true, transparent = true, non_consuming = true })
      hl.bind("F11", hl.dsp.window.fullscreen())
      hl.bind("PRINT", hl.dsp.exec_cmd("uwsm app -- hyprshot -m region --clipboard-only"))
      hl.bind("SUPER + P", hl.dsp.exec_cmd("uwsm app -- hyprpicker -a"))

      hl.bind("SUPER + up", hl.dsp.window.move({ direction = "up" }))
      hl.bind("SUPER + down", hl.dsp.window.move({ direction = "down" }))
      hl.bind("SUPER + right", hl.dsp.window.move({ direction = "right" }))
      hl.bind("SUPER + left", hl.dsp.window.move({ direction = "left" }))
      hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

      hl.bind("SUPER + RETURN", hl.dsp.exec_cmd("uwsm app -- kitty"))
      hl.bind("SUPER + E", hl.dsp.exec_cmd("uwsm app -- thunar"))
      hl.bind("SUPER + B", hl.dsp.exec_cmd("uwsm app -- zen"))
      hl.bind("SUPER + M", hl.dsp.exec_cmd("uwsm app -- spotify"))
      hl.bind("SUPER + D", hl.dsp.exec_cmd("uwsm app -- discord"))
      hl.bind("SUPER + C", hl.dsp.exec_cmd("uwsm app -- code"))

      for i = 1, 6 do
        hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
        hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end

      hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
      hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

      -- Laptop
      hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
      hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
      hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

      -- Animations
      hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0 }, { 0.35, 1 } } })
      hl.curve("rubber", { type = "spring", mass = 1, stiffness = 40, dampening = 10 })

      hl.animation({ leaf = "windows", enabled = true, speed = 2, bezier = "easeInOutCubic", style = "slide" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 2, spring = "rubber", style = "slide" })
    '';
  };

  programs.quickshell = {
    enable = true;
    configs.default = ./environment;
    systemd.enable = true;
    activeConfig = "default";
  };

  services.udiskie = {
    enable = true;
    settings.program_options = {
      file_manager = "${pkgs.thunar}/bin/thunar";
      terminal = "${pkgs.kitty}/bin/kitty";
    };
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      ignoreAllDups = true;
      saveNoDups = true;
    };
    completionInit = ''
      zstyle ':completion:*' menu select
      zstyle ':completion:*' use-cache on
      zstyle ':completion:*' cache-path ~/.cache/zsh/
    '';
    initContent = ''
      bindkey '^[[3~' delete-char
      fastfetch

      rwth-vpn() {
        sudo openconnect \
          --user="xu717703" \
          --authgroup="RWTH-VPN (Full Tunnel)" \
          --background \
          vpn.rwth-aachen.de
      }
      alias rwth-vpn-off='sudo pkill -SIGINT openconnect'
    '';
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    git = true;
    icons = "auto";
    extraOptions = [ "--group-directories-first" ];
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd" "cd" ];
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.kitty = {
    enable = true;
    settings = {
      # blue
      # color0 = "#100a19";
      # color1 = "#4E6468";
      # color2 = "#458A78";
      # color3 = "#4F7985";
      # color4 = "#33908F";
      # color5 = "#3DA19C";
      # color6 = "#51A192";
      # color7 = "#c3c1c5";

      # green
      color0 = "#343434";
      color1 = "#23b65a";
      color2 = "#43ff88";
      color3 = "#7cfcab";
      color4 = "#78c19f";
      color5 = "#7ae9a7";
      color6 = "#80deb2";
      color7 = "#ccdcd6";

      window_margin_width = "10 15";
      window_resize_step_cells = 5;
      window_resize_step_lines = 2;
      confirm_os_window_close = 0;
      remember_window_size = "no";
      startup_mode = "normal";
      background_opacity = "0.9";
      background_blur = 0;
      disable_ligatures = "never";
      cursor_stop_blinking_after = 0;
      cursor_trail = 10;
      mouse_hide_wait = "3.0";
      enable_audio_bell = false;
      force_ltr = false;
      detect_urls = true;
      window_padding_width = 30;
    };
    extraConfig = ''
      include current-theme.conf
    '';
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "nixos_small";
      };
      display = {
        separator = " ";
      };
      modules = [
        "title"
        {
          type = "os";
          key = "os    ";
          keyColor = "33";
        }
        {
          type = "host";
          format = "{5} {1}";
          key = "host  ";
          keyColor = "33";
        }
        {
          type = "packages";
          format = "{}";
          key = "pkgs  ";
          nix = "all";
          keyColor = "33";
        }
        {
          type = "uptime";
          format = "{2}h {3}m";
          key = "uptime";
          keyColor = "33";
        }
        {
          type = "memory";
          key = "memory";
          keyColor = "33";
        }
        "break"
        {
          type = "colors";
          block = {
            range = [ 0 7 ];
          };
          keyColor = "33";
        }
      ];
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    presets = [ "no-runtime-versions" ];
    settings = {
      add_newline = true;
      format = lib.concatStrings [
        "$os"
        "$directory"
        "$git_branch"
        "$git_status"
        "$fill"
        "$all"
        "$time"
        "$line_break"
        "$character"
      ];
      os = {
        format = "[$symbol]($style) ";
        disabled = false;
        symbols = {
          NixOS = "";
        };
      };
      directory = {
        format = "[󰉋 $path]($style)[$read_only]($read_only_style) ";
        truncate_to_repo = false;
        substitutions = {
          "Documents" = "󰈙 Documents";
          "Downloads" = " Downloads";
          "Pictures" = "󰋩 Pictures";
          "Repos" = "󱑢 Repos";
          "Server" = " Server";
        };
      };
      git_branch = {
        format = "[$symbol$branch]($style) ";
        symbol = " ";
      };
      fill = {
        symbol = "·";
        style = "white";
      };
      maven = {
        format = " [$symbol ($version)]($style) ";
        symbol = "";
        style = "#c31e3d";
      };
      gradle = {
        format = " [$symbol ($version)]($style) ";
        symbol = "";
        style = "#02303a";
      };
      java = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󰬷";
        style = "#ed8b00";
      };
      c = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󰙱";
        style = "#3848a9";
      };
      cpp = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󰙲";
        style = "#00599c";
      };
      haskell = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󰲒";
        style = "#5e5086";
      };
      kotlin = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󱈙";
      };
      python = {
        format = " [$symbol ($version)]($style) ";
        symbol = "󰌠";
        style = "#ffd43b";
      };
      time = {
        disabled = false;
        format = "  [$time]($style) ";
      };
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name  = "julsen7";
      user.email = "263753131+julsen7@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.vscode = {
    enable = true;
    profiles.default = {
      userSettings = {
        "chat.tips.enabled" = false;
        "editor.fontFamily" = "JetBrainsMono Nerd Font Propo";
        "explorer.confirmDelete" = false;
        "explorer.confirmDragAndDrop" = false;
        "explorer.confirmPasteNative" = false;
        "files.autoSave" = "afterDelay";
        "files.exclude" = {
          "**/.git" = false;
        };
        "files.simpleDialog.enable" = true;
        "git.autofetch" = true;
        "git.confirmSync" = false;
        "workbench.colorTheme" = "GitHub Dark Default";
        "workbench.iconTheme" = "material-icon-theme";
        "workbench.secondarySideBar.defaultVisibility" = "hidden";
        "workbench.startupEditor" = "none";
      };
      extensions = with pkgs.vscode-extensions; [
        github.github-vscode-theme
        pkief.material-icon-theme
        eamodio.gitlens
        davidanson.vscode-markdownlint
        tomoki1207.pdf
        jnoortheen.nix-ide
        ms-python.debugpy
        ms-python.python
        ms-python.vscode-pylance
        ms-python.vscode-python-envs
        ms-vscode.cmake-tools
        ms-vscode.cpptools
        ms-vscode.cpptools-extension-pack
        rust-lang.rust-analyzer
        vscjava.vscode-gradle
        vscjava.vscode-java-debug
        vscjava.vscode-java-dependency
        vscjava.vscode-java-pack
        vscjava.vscode-java-test
        vscjava.vscode-maven
        redhat.java
      ] ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
        {
          name = "cpp-devtools";
          publisher = "ms-vscode";
          version = "0.9.3";
          sha256 = "sha256-x+Bx1cz/2vGLBGnYCn7OSf1Ga5mmjkDKz0Z2aydm5KA=";
        }
        {
          name = "cpptools-themes";
          publisher = "ms-vscode";
          version = "2.0.0";
          sha256 = "sha256-YWA5UsA+cgvI66uB9d9smwghmsqf3vZPFNpSCK+DJxc=";
        }
       ];
    };
  };

  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override {
      cudaSupport = true;
    };
    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture
      obs-vkcapture
    ];
  };

  services.easyeffects = {
    enable = true;
    preset = "default";
    extraPresets = {
      "default" = {
        input = {
          blocklist = [];
          "plugins_order" = [ "rnnoise#0" "gate#0" "deesser#0" "compressor#0" "equalizer#0" "speex#0" "limiter#0" ];
          "compressor#0" = {
            "attack" = 5.0;
            "boost-amount" = 6.0;
            "boost-threshold" = -72.0;
            "bypass" = false;
            "dry" = -80.01;
            "hpf-frequency" = 10.0;
            "hpf-mode" = "Off";
            "input-gain" = 0.0;
            "input-to-link" = -80.01;
            "input-to-sidechain" = -80.01;
            "knee" = -6.0;
            "link-to-input" = -80.01;
            "link-to-sidechain" = -80.01;
            "lpf-frequency" = 20000.0;
            "lpf-mode" = "Off";
            "makeup" = 0.0;
            "mode" = "Downward";
            "output-gain" = 0.0;
            "ratio" = 4.0;
            "release" = 75.0;
            "release-threshold" = -40.0;
            "sidechain" = {
              "lookahead" = 0.0;
              "mode" = "RMS";
              "preamp" = 0.0;
              "reactivity" = 10.0;
              "source" = "Middle";
              "stereo-split-source" = "Left/Right";
              "type" = "Feed-forward";
            };
            "sidechain-to-input" = -80.01;
            "sidechain-to-link" = -80.01;
            "stereo-split" = false;
            "threshold" = -20.0;
            "wet" = 0.0;
          };
          "deesser#0" = {
            "bypass" = false;
            "detection" = "RMS";
            "f1-freq" = 3000.0;
            "f1-level" = -6.0;
            "f2-freq" = 5000.0;
            "f2-level" = -6.0;
            "f2-q" = 1.5000000000000004;
            "input-gain" = 0.0;
            "laxity" = 15;
            "makeup" = 0.0;
            "mode" = "Wide";
            "output-gain" = 0.0;
            "ratio" = 5.0;
            "sc-listen" = false;
            "threshold" = -20.0;
          };
          "equalizer#0" = {
            "balance" = 0.0;
            "bypass" = false;
            "input-gain" = 0.0;
            "left" = {
              "band0" = {
                "frequency" = 50.0;
                "gain" = 3.0;
                "mode" = "RLC (BT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Hi-pass";
                "width" = 4.0;
              };
              "band1" = {
                "frequency" = 90.0;
                "gain" = 3.0;
                "mode" = "RLC (MT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Lo-shelf";
                "width" = 4.0;
              };
              "band2" = {
                "frequency" = 425.0;
                "gain" = -2.0;
                "mode" = "BWC (MT)";
                "mute" = false;
                "q" = 0.9999999999999998;
                "slope" = "x2";
                "solo" = false;
                "type" = "Bell";
                "width" = 4.0;
              };
              "band3" = {
                "frequency" = 3500.0;
                "gain" = 3.0;
                "mode" = "BWC (BT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x2";
                "solo" = false;
                "type" = "Bell";
                "width" = 4.0;
              };
              "band4" = {
                "frequency" = 9000.0;
                "gain" = 2.0;
                "mode" = "LRX (MT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Hi-shelf";
                "width" = 4.0;
              };
            };
            "mode" = "IIR";
            "num-bands" = 5;
            "output-gain" = 0.0;
            "pitch-left" = 0.0;
            "pitch-right" = 0.0;
            "right" = {
              "band0" = {
                "frequency" = 50.0;
                "gain" = 3.0;
                "mode" = "RLC (BT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Hi-pass";
                "width" = 4.0;
              };
              "band1" = {
                "frequency" = 90.0;
                "gain" = 3.0;
                "mode" = "RLC (MT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Lo-shelf";
                "width" = 4.0;
              };
              "band2" = {
                "frequency" = 425.0;
                "gain" = -2.0;
                "mode" = "BWC (MT)";
                "mute" = false;
                "q" = 0.9999999999999998;
                "slope" = "x2";
                "solo" = false;
                "type" = "Bell";
                "width" = 4.0;
              };
              "band3" = {
                "frequency" = 3500.0;
                "gain" = 3.0;
                "mode" = "BWC (BT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x2";
                "solo" = false;
                "type" = "Bell";
                "width" = 4.0;
              };
              "band4" = {
                "frequency" = 9000.0;
                "gain" = 2.0;
                "mode" = "LRX (MT)";
                "mute" = false;
                "q" = 0.7;
                "slope" = "x1";
                "solo" = false;
                "type" = "Hi-shelf";
                "width" = 4.0;
              };
            };
            "split-channels" = false;
          };
          "gate#0" = {
            "attack" = 1.0;
            "bypass" = false;
            "curve-threshold" = -50.0;
            "curve-zone" = -2.0;
            "dry" = -80.01;
            "hpf-frequency" = 10.0;
            "hpf-mode" = "Off";
            "hysteresis" = true;
            "hysteresis-threshold" = -3.0;
            "hysteresis-zone" = -1.0;
            "input-gain" = 0.0;
            "input-to-link" = -80.01;
            "input-to-sidechain" = -80.01;
            "link-to-input" = -80.01;
            "link-to-sidechain" = -80.01;
            "lpf-frequency" = 20000.0;
            "lpf-mode" = "Off";
            "makeup" = 1.0;
            "output-gain" = 0.0;
            "reduction" = -15.0;
            "release" = 200.0;
            "sidechain" = {
              "lookahead" = 0.0;
              "mode" = "RMS";
              "preamp" = 0.0;
              "reactivity" = 10.0;
              "source" = "Middle";
              "stereo-split-source" = "Left/Right";
              "type" = "Internal";
            };
            "sidechain-to-input" = -80.01;
            "sidechain-to-link" = -80.01;
            "stereo-split" = false;
            "wet" = -1.0;
          };
          "limiter#0" = {
            "alr" = false;
            "alr-attack" = 5.0;
            "alr-knee" = 0.0;
            "alr-knee-smooth" = -5.0;
            "alr-release" = 50.0;
            "attack" = 1.0;
            "bypass" = false;
            "dithering" = "16bit";
            "gain-boost" = true;
            "input-gain" = 0.0;
            "input-to-link" = -80.01;
            "input-to-sidechain" = -80.01;
            "link-to-input" = -80.01;
            "link-to-sidechain" = -80.01;
            "lookahead" = 5.0;
            "mode" = "Herm Wide";
            "output-gain" = 0.0;
            "oversampling" = "None";
            "release" = 5.0;
            "sidechain-preamp" = 0.0;
            "sidechain-to-input" = -80.01;
            "sidechain-to-link" = -80.01;
            "sidechain-type" = "Internal";
            "stereo-link" = 100.0;
            "threshold" = -1.0;
          };
          "rnnoise#0" = {
            "bypass" = false;
            "enable-vad" = false;
            "input-gain" = 0.0;
            "model-name" = "";
            "output-gain" = 0.0;
            "release" = 20.0;
            "use-standard-model" = true;
            "vad-thres" = 50.0;
            "wet" = 0.0;
          };
          "speex#0" = {
            "bypass" = false;
            "enable-agc" = false;
            "enable-denoise" = false;
            "enable-dereverb" = false;
            "input-gain" = 0.0;
            "noise-suppression" = -70;
            "output-gain" = 0.0;
            "vad" = {
              "enable" = true;
              "probability-continue" = 90;
              "probability-start" = 95;
            };
          };
        };
      };
    };
  };

  programs.spicetify = {
    enable = true;
    enabledExtensions = with spicePkgs.extensions; [
      adblockify
      hidePodcasts
      shuffle
    ];
    theme = spicePkgs.themes.sleek;
    colorScheme = "UltraBlack";
  };

  programs.mangohud = {
    enable = true;
    settings = {
      fps = true;
      frametime = true;
      frame_timing = 1;
      fps_metrics = "avg,0.01";
      cpu_stats = true;
      cpu_mhz = true;
      cpu_temp = true;
      core_load = true;
      gpu_stats = true;
      gpu_temp = true;
      position = "top-left";
      font_size = 20;
      background_alpha = 0.3;
      output_folder = "/home/julsen/mangologs";
      log_duration = 60;
      log_interval = 0;
      toggle_hud = "Shift_R+F12";
      toggle_logging = "Shift_L+F2";
    };
  };

  home.packages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    discord
    pinta
    krita
    davinci-resolve
    prismlauncher
    heroic
    libreoffice-stable
    audacity
    lmms
    btop
    nvtop
    _7zz
    remmina
    hyprpicker
    nmap
    wireshark
    metasploit
    aircrack-ng
    hashcat
    john
    thc-hydra
    # skipfish
    foremost
    rpi-imager

    hyprshot
    pulseaudio
    openconnect
    brightnessctl
    playerctl
    # cliphist
    # wl-clipboard
    # hyprflow

    # C/C++
    cmake
    ninja
    gnumake
    pkg-config
    clang-tools
    gdb

    # Java
    jdk25
    maven
    gradle

    # Rust
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer

    # Python
    (python312.withPackages (ps: with ps; [
      pip
      setuptools
      wheel
      # numpy
      # pandas
    ]))
    uv
    ruff
    pyright
  ];
}
