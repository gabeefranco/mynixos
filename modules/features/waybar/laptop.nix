{self, ...}: {
  flake.nixosModules.waybarLaptop = {
    home-manager.users.gabe.imports = [self.homeModules.waybarLaptop];
  };

  flake.homeModules.waybarLaptop = {
    imports = [self.homeModules.waybar];
    # waybar.theme = "light"; # overrides theme.variant
    waybar.bluetooth = true;
  };
}
