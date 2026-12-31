{inputs, ...}: {
  flake.homeModules.niri = {config, lib, pkgs, ...}:
  let
    niri = lib.getExe config.programs.niri.package;
    alacritty = lib.getExe pkgs.alacritty;
    librewolf = lib.getExe config.programs.librewolf.finalPackage;
    pcmanfm = lib.getExe pkgs.pcmanfm;
    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
    slurp = lib.getExe pkgs.slurp;
    grim = lib.getExe pkgs.grim;
    wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
    qs = lib.getExe config.programs.quickshell.package;
  in {
    programs.niri.config = lib.mkOrder 900 (with inputs.niri.lib.kdl; [
      # Key bindings
      (plain "binds" [
        # reload config (niri also reloads automatically on file changes)
        (plain "Mod+R" [
          (leaf "spawn" [ "${niri}" "msg" "action" "load-config-file" ])
        ])

        # the bar's launcher (apps, or "$" commands), terminal, browser and files
        (plain "Mod+D" [
          (leaf "spawn" [ "${qs}" "ipc" "call" "launcher" "toggle" ])
        ])
        # the launcher, ready for a command
        (plain "Mod+Shift+D" [
          (leaf "spawn" [ "${qs}" "ipc" "call" "launcher" "commandMode" ])
        ])
        (plain "Mod+Return" [
          (leaf "spawn" "${alacritty}")
        ])
        (plain "Mod+Shift+Return" [
          (leaf "spawn" "${librewolf}")
        ])
        (plain "Mod+E" [
          (leaf "spawn" "${pcmanfm}")
        ])

        # exit
        (plain "Mod+Shift+M" [
          (leaf "quit" { skip-confirmation = true; })
        ])
        (node "Mod+W" { repeat = false; } [
          (flag "close-window")
        ])

        # switch window focus
        (plain "Mod+Tab" [
          (flag "focus-window-down-or-column-right")
        ])
        (plain "Mod+L" [
          (flag "focus-column-right")
        ])
        (plain "Mod+H" [
          (flag "focus-column-left")
        ])
        (plain "Mod+K" [
          (flag "focus-window-up")
        ])
        (plain "Mod+J" [
          (flag "focus-window-down")
        ])

        # swap window
        (plain "Mod+Shift+K" [
          (flag "move-window-up")
        ])
        (plain "Mod+Shift+J" [
          (flag "move-window-down")
        ])
        (plain "Mod+Shift+H" [
          (flag "move-column-left")
        ])
        (plain "Mod+Shift+L" [
          (flag "move-column-right")
        ])

        # switch window status
        (plain "Mod+O" [
          (flag "toggle-window-floating")
        ])
        (plain "Mod+A" [
          (flag "maximize-column")
        ])
        (plain "Mod+F" [
          (flag "fullscreen-window")
        ])
        (plain "Mod+Shift+F" [
          (flag "toggle-windowed-fullscreen")
        ])
        # fullscreen mode: no gaps, waybar, borders or inactive opacity (fullscreen-mode.kdl)
        (plain "Ctrl+Mod+F" [
          (leaf "spawn-sh" "~/scripts/niri-fullscreen-mode toggle")
        ])

        # layout (replaces mango's switch_layout / dwindle bindings)
        (plain "Mod+N" [
          (flag "switch-preset-column-width")
        ])
        (plain "Mod+Shift+N" [
          (flag "switch-preset-column-width-back")
        ])
        (plain "Mod+C" [
          (flag "center-column")
        ])
        (plain "Mod+T" [
          (flag "toggle-column-tabbed-display")
        ])
        # move the window left/right: into the neighbouring column if it is alone,
        # out of its column into a new one if it is stacked
        (plain "Mod+Comma" [
          (flag "consume-or-expel-window-left")
        ])
        (plain "Mod+Period" [
          (flag "consume-or-expel-window-right")
        ])
        (node "Mod+Space" { repeat = false; } [
          (flag "toggle-overview")
        ])

        # workspaces (mango tags, by name instead of index)
        (plain "Mod+1" [
          (leaf "focus-workspace" "1")
        ])
        (plain "Mod+2" [
          (leaf "focus-workspace" "2")
        ])
        (plain "Mod+3" [
          (leaf "focus-workspace" "3")
        ])
        (plain "Mod+4" [
          (leaf "focus-workspace" "4")
        ])
        (plain "Mod+5" [
          (leaf "focus-workspace" "5")
        ])
        (plain "Mod+6" [
          (leaf "focus-workspace" "6")
        ])
        (plain "Mod+7" [
          (leaf "focus-workspace" "7")
        ])
        (plain "Mod+8" [
          (leaf "focus-workspace" "8")
        ])
        (plain "Mod+9" [
          (leaf "focus-workspace" "9")
        ])

        # move window to the workspace and focus it
        (plain "Mod+Shift+1" [
          (leaf "move-column-to-workspace" "1")
        ])
        (plain "Mod+Shift+2" [
          (leaf "move-column-to-workspace" "2")
        ])
        (plain "Mod+Shift+3" [
          (leaf "move-column-to-workspace" "3")
        ])
        (plain "Mod+Shift+4" [
          (leaf "move-column-to-workspace" "4")
        ])
        (plain "Mod+Shift+5" [
          (leaf "move-column-to-workspace" "5")
        ])
        (plain "Mod+Shift+6" [
          (leaf "move-column-to-workspace" "6")
        ])
        (plain "Mod+Shift+7" [
          (leaf "move-column-to-workspace" "7")
        ])
        (plain "Mod+Shift+8" [
          (leaf "move-column-to-workspace" "8")
        ])
        (plain "Mod+Shift+9" [
          (leaf "move-column-to-workspace" "9")
        ])

        # monitor switch
        (plain "Alt+Shift+Left" [
          (flag "focus-monitor-left")
        ])
        (plain "Alt+Shift+Right" [
          (flag "focus-monitor-right")
        ])
        (plain "Mod+Alt+Left" [
          (flag "move-column-to-monitor-left")
        ])
        (plain "Mod+Alt+Right" [
          (flag "move-column-to-monitor-right")
        ])

        # resizewin (50px steps, works for tiled and floating windows)
        (plain "Mod+Alt+K" [
          (leaf "set-window-height" "-50")
        ])
        (plain "Mod+Alt+J" [
          (leaf "set-window-height" "+50")
        ])
        (plain "Mod+Alt+H" [
          (leaf "set-column-width" "-50")
        ])
        (plain "Mod+Alt+L" [
          (leaf "set-column-width" "+50")
        ])

        # volume control (mango code:20 / code:21)
        (plain "Mod+Minus" [
          (leaf "spawn-sh" "${wpctl} set-volume @DEFAULT_SINK@ 5%-")
        ])
        (plain "Mod+Equal" [
          (leaf "spawn-sh" "${wpctl} set-volume @DEFAULT_SINK@ 5%+")
        ])

        # sink toggle
        (plain "Mod+S" [
          (leaf "spawn-sh" "~/scripts/sink-toggle.sh")
        ])

        # mute
        (plain "Mod+M" [
          (leaf "spawn-sh" "${wpctl} set-mute @DEFAULT_SINK@ toggle")
        ])

        # move and resize windows with super + mouse is built into niri
        # (Mod+left drag moves, Mod+right drag resizes)

        # screenshotting
        (plain "Print" [
          (leaf "spawn-sh" "g=$(${slurp} -d) && [ -n \"$g\" ] && mkdir -p $HOME/pics/screenshot && ${grim} -g \"$g\" $HOME/pics/screenshot/$(date +%Y%m%d%H%M%S).png")
        ])
        (plain "Shift+Print" [
          (leaf "spawn-sh" "g=$(${slurp} -d) && [ -n \"$g\" ] && ${grim} -g \"$g\" - | ${wlCopy}")
        ])

        # escape hatch for apps that inhibit shortcuts
        (node "Mod+Escape" { allow-inhibiting = false; } [
          (flag "toggle-keyboard-shortcuts-inhibit")
        ])
      ])
    ]);
  };
}
