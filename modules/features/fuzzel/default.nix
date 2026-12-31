{self, ...}: {
  flake.nixosModules.fuzzel = {
    home-manager.users.gabe.imports = [self.homeModules.fuzzel];
  };

  flake.homeModules.fuzzel = {config, lib, pkgs, ...}:
  let
    dir = "${config.xdg.configHome}/fuzzel";
    alacritty = lib.getExe config.programs.alacritty.package;
  in {
    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          # colors: theme.ini links to one of the solarized files
          include = "${dir}/theme.ini";
          font = "JetBrains Mono NFM:size=12";
          terminal = "${alacritty} -e";
          prompt = ''"> "'';
          width = 40;
          lines = 12;
          horizontal-pad = 16;
          vertical-pad = 10;
          inner-pad = 6;
        };
        border = {
          width = 2;
          radius = 8;
        };
      };
    };

    xdg.configFile = {
      "fuzzel/solarized-dark.ini".source = ./solarized-dark.ini;
      "fuzzel/solarized-light.ini".source = ./solarized-light.ini;
    };

    home.activation.fuzzelTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ln -sfn "${dir}/solarized-${config.theme.variant or "dark"}.ini" "${dir}/theme.ini"
    '';
  };
}
