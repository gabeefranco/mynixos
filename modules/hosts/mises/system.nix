{self, ...}: {
  flake.nixosModules.misesConfiguration = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      git
    ];

    system.stateVersion = "26.05";

    networking.hostName = "mises";

    imports = with self.nixosModules; [
      network
      user
    ];
  };
}
