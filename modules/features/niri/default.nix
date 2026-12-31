{inputs, ...}: {
  # system side: installs niri and loads niri-flake's modules
  flake.nixosModules.niri = {pkgs, ...}: {
    imports = [inputs.niri.nixosModules.niri];

    # we use nixpkgs' niri, so niri-flake's binary cache isn't needed
    niri-flake.cache.enable = false;

    # X11 apps; niri starts it on demand
    environment.systemPackages = [pkgs.xwayland-satellite];

    programs.niri = {
      enable = true;
      # niri-flake's own niri-stable is too old for blur
      package = pkgs.niri;
    };

    # the GNOME portal's file chooser needs Nautilus, so use LXQt's, which is
    # built on libfm-qt like PCManFM-Qt
    xdg.portal = {
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.lxqt.xdg-desktop-portal-lxqt
      ];
      # replaces niri's niri-portals.conf, so its defaults are repeated here
      config.niri = {
        default = ["gnome" "gtk"];
        "org.freedesktop.impl.portal.FileChooser" = ["lxqt"];
        "org.freedesktop.impl.portal.Access" = ["gtk"];
        "org.freedesktop.impl.portal.Notification" = ["gtk"];
        "org.freedesktop.impl.portal.Secret" = ["gnome-keyring"];
      };
    };
  };

  # host.kdl comes from niriDesktop or niriLaptop
  flake.homeModules.niri = {lib, ...}: {
    programs.niri.config = lib.mkOrder 1000 (with inputs.niri.lib.kdl; [
      # host specific config
      (leaf "include" [ { optional = true; } "host.kdl" ])
    ]);
  };
}
