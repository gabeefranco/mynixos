{self, ...}: {
  flake.nixosModules.services = {
    services.tailscale.enable = true;
    programs.localsend.enable = true;
    programs.kdeconnect.enable = true;
    home-manager.users.gabe.imports = [self.homeModules.services];
  };

  flake.homeModules.services = {
    services.syncthing.enable = true;
    services.kdeconnect = {
      enable = true;
      indicator = false;
    };
  };
}
