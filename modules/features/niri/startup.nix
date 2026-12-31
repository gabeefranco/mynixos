{inputs, ...}: {
  flake.homeModules.niri = {config, lib, pkgs, ...}:
  let
    awwwDaemon = lib.getExe' pkgs.awww "awww-daemon";
    awww = lib.getExe' pkgs.awww "awww";
    niri = lib.getExe config.programs.niri.package;
    qs = lib.getExe config.programs.quickshell.package;

    # how niri's autostart and niri-fullscreen-mode drive the chosen bar
    startBar = {
      quickshell = "${qs} --no-duplicate --daemonize";
      waybar = ''"$HOME/.config/waybar/start.sh"'';
    }.${config.niri.bar};
  in {
    options.niri.bar = lib.mkOption {
      type = lib.types.enum ["quickshell" "waybar"];
      default = "quickshell";
      description = "Bar started with niri. Both stay installed.";
    };

    config.xdg.configFile."niri/bar.sh" = {
      executable = true;
      text = ''
        #!/bin/sh
        # bar.sh start|hide|show
        case "$1" in
          start) ${startBar} ;;
          hide)
            ${qs} ipc call bar setVisible false >/dev/null 2>&1
            pkill -x '\.?waybar(-wrapped)?' ;;
          show)
            ${if config.niri.bar == "quickshell" then ''
              ${qs} ipc call bar setVisible true >/dev/null 2>&1 || ${startBar} >/dev/null 2>&1
            '' else ''
              pgrep -x '\.?waybar(-wrapped)?' >/dev/null || setsid -f ${startBar} >/dev/null 2>&1
            ''} ;;
        esac
      '';
    };

    config.programs.niri.config = lib.mkOrder 100 (with inputs.niri.lib.kdl; [
      # Startup
      (leaf "spawn-at-startup" "${awwwDaemon}")
      # wait for the daemon, then set the wallpaper (cropped to fill each monitor)
      (leaf "spawn-sh-at-startup" "until ${awww} query >/dev/null 2>&1; do sleep 0.1; done; ${awww} img ${./wallpaper.jpg}")
      (leaf "spawn-sh-at-startup" "~/.config/niri/bar.sh start")
      # fullscreen mode doesn't survive a restart
      (leaf "spawn-sh-at-startup" "[ -e ~/.config/niri/fullscreen.kdl ] && rm -f ~/.config/niri/fullscreen.kdl && ${niri} msg action load-config-file")

      (plain "hotkey-overlay" [
        (flag "skip-at-startup")
      ])

      (flag "prefer-no-csd")
    ]);
  };
}
