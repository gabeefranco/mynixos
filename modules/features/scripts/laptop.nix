{self, ...}: {
  flake.nixosModules.scriptsLaptop = {
    home-manager.users.gabe.imports = [self.homeModules.scriptsLaptop];
  };

  flake.homeModules.scriptsLaptop = {lib, pkgs, ...}:
  let
    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
    script = text: {
      executable = true;
      inherit text;
    };
  in {
    home.file = {
      "scripts/sink-toggle.sh" = script ''
      #!/bin/sh

      AUDIO_SINK1=52
      AUDIO_SINK2=52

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
