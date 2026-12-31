{self, ...}: {
  flake.nixosModules.scriptsDesktop = {
    home-manager.users.gabe.imports = [self.homeModules.scriptsDesktop];
  };

  flake.homeModules.scriptsDesktop = {lib, pkgs, ...}:
  let
    openrgb = lib.getExe pkgs.openrgb;
    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
    xrdb = lib.getExe pkgs.xrdb;
    script = text: {
      executable = true;
      inherit text;
    };
  in {
    home.file = {
      "scripts/rgb-wal.sh" = script ''
      #!/bin/bash
      newcolor=$(${xrdb} -query | grep color3 | head -n 1 | awk '{print $2}' | tr -d '#')
      ${openrgb} --mode direct --color "''${newcolor^^}"
      '';

      "scripts/sink-toggle.sh" = script ''
      #!/bin/sh

      AUDIO_SINK1=53
      AUDIO_SINK2=57

      STATE_FILE="''${XDG_STATE_HOME:-$HOME/.local/state}/default_sink"
      mkdir -p "$(dirname "$STATE_FILE")"
      DEFAULT_SINK="$(cat "$STATE_FILE" 2>/dev/null || echo $AUDIO_SINK1)"

      if [ "$DEFAULT_SINK" = "53" ]; then
          DEFAULT_SINK=57
      else
          DEFAULT_SINK=53
      fi

      echo "$DEFAULT_SINK" > "$STATE_FILE"
      ${wpctl} set-default $DEFAULT_SINK

      '';
    };
  };
}
