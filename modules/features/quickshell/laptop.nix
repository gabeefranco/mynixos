{self, ...}: {
  flake.nixosModules.quickshellLaptop = {
    home-manager.users.gabe.imports = [self.homeModules.quickshellLaptop];
    # the battery module and its menu read from UPower
    services.upower.enable = true;
  };

  flake.homeModules.quickshellLaptop = {
    imports = [self.homeModules.quickshell];
    quickshell.laptop = true;
  };
}
