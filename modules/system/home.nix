{self, inputs, ...}: {
  imports = [inputs.home-manager.flakeModules.home-manager];

  flake.nixosModules.home = {
    imports = [inputs.home-manager.nixosModules.home-manager];

    home-manager = {
      useGlobalPkgs = true;     # same pkgs (and overlays) as the system
      useUserPackages = true;   # install user packages via users.users.gabe
      backupFileExtension = "hm-backup"; # don't fail on existing dotfiles
      users.gabe.imports = with self.homeModules; [gabe shellUtils];
    };
  };

  flake.homeModules.gabe = {pkgs, ...}: {
    home.stateVersion = "26.05";
  };
}
