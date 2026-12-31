{self, ...}: {
  flake.nixosModules.theme = {
    home-manager.users.gabe.imports = [self.homeModules.theme];
  };

  # one place to pick dark or light; themeset can switch it until the next rebuild
  flake.homeModules.theme = {config, lib, pkgs, ...}:
  let
    home = config.home.homeDirectory;
    variant = config.theme.variant;
  in {
    options.theme.variant = lib.mkOption {
      type = lib.types.enum ["dark" "light"];
      default = "dark";
      description = "Solarized variant used by the shell and, by default, every themed app.";
    };

    config = {
      dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-${variant}";

      home.file = {
        ".colors.dark.sh".source = ./.colors.dark.sh;
        ".colors.light.sh".source = ./.colors.light.sh;
        ".Xresources.dark".source = ./.Xresources.dark;
        ".Xresources.light".source = ./.Xresources.light;
      };

      # plain files and symlinks, so themeset can replace them
      home.activation.solarizedTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
        run ln -sfn "${home}/.colors.${variant}.sh" "${home}/.colors.sh"
        run ln -sfn "${home}/.Xresources.${variant}" "${home}/.Xresources"
        run mkdir -p "${config.xdg.configHome}/nvim"
        run ${pkgs.writeShellScript "write-nvim-theme" ''echo ${variant} > "$1"''} "${config.xdg.configHome}/nvim/theme"
      '';
    };
  };
}
