{...}: {
  # shared by quickshellDesktop and quickshellLaptop
  flake.homeModules.quickshell = {config, lib, pkgs, ...}:
  let
    laptop = config.quickshell.laptop;

    # everything the bar runs, so it doesn't depend on what else is installed
    tools = with pkgs; [
      alacritty # job output
      coreutils
      fd
      gawk
      glib # gdbus
      gnugrep
      iproute2
      kdePackages.kdeconnect-kde
      libnotify # notify-send
      networkmanager # nmcli
      pcmanfm
      pavucontrol
      procps
      python3
      systemd # busctl, udevadm, systemctl
      zenity
      zsh # runs the jobs
      config.programs.niri.package
    ] ++ lib.optional laptop brightnessctl;

    package = pkgs.symlinkJoin {
      name = "quickshell-bar";
      paths = [pkgs.quickshell];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        for bin in quickshell qs; do
          rm $out/bin/$bin
          makeWrapper ${lib.getExe pkgs.quickshell} $out/bin/$bin --suffix PATH : ${lib.makeBinPath tools}
        done
      '';
      meta.mainProgram = "qs";
    };

    host = pkgs.writeText "Host.qml" ''
      // Per-machine bar settings, generated from the quickshell.laptop option.
      pragma Singleton

      import Quickshell

      Singleton {
          readonly property bool laptop: ${lib.boolToString laptop}  // bluetooth and brightness
      }
    '';
  in {
    options.quickshell.laptop = lib.mkEnableOption "the laptop modules (bluetooth and brightness) in the bar";

    config = {
      programs.quickshell = {
        enable = true;
        inherit package;
      };

      xdg.configFile."quickshell".source = pkgs.runCommandLocal "quickshell-config" {} ''
        cp -r ${./config} $out
        chmod u+w $out
        cp ${host} $out/Host.qml
      '';
    };
  };
}
