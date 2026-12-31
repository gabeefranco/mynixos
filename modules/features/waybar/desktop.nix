{self, ...}: {
  flake.nixosModules.waybarDesktop = {
    home-manager.users.gabe.imports = [self.homeModules.waybarDesktop];
  };

  flake.homeModules.waybarDesktop = {
    imports = [self.homeModules.waybar];
    # waybar.theme = "light"; # overrides theme.variant
  };
}
