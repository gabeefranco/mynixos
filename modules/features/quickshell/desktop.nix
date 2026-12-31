{self, ...}: {
  flake.nixosModules.quickshellDesktop = {
    home-manager.users.gabe.imports = [self.homeModules.quickshellDesktop];
  };

  flake.homeModules.quickshellDesktop = {
    imports = [self.homeModules.quickshell];
  };
}
