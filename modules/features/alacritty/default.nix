{self, ...}: {
  flake.nixosModules.alacritty = {
    home-manager.users.gabe.imports = [self.homeModules.alacritty];
  };

  flake.homeModules.alacritty = {config, lib, ...}:
  let
    dir = "${config.xdg.configHome}/alacritty";
  in {
    programs.alacritty = {
      enable = true;
      settings = {
        general = {
          import = ["${dir}/solarized.toml"];
          live_config_reload = true;
        };
        font = {
          normal.family = "JetBrains Mono NFM";
          size = 12;
        };
      };
    };

    xdg.configFile = {
      "alacritty/solarized-dark.toml".source = ./solarized-dark.toml;
      "alacritty/solarized-light.toml".source = ./solarized-light.toml;
    };

    home.activation.alacrittyTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ln -sfn "${dir}/solarized-${config.theme.variant or "dark"}.toml" "${dir}/solarized.toml"
    '';
  };
}
