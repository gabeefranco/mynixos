{
  # Qogir icons for GTK and Qt apps and the bar, following themeset
  flake.homeModules.theme = {config, pkgs, ...}: {
    home.packages = [pkgs.qogir-icon-theme];

    dconf.settings."org/gnome/desktop/interface".icon-theme =
      if config.theme.variant == "dark" then "Qogir-Dark" else "Qogir-Light";
  };
}
