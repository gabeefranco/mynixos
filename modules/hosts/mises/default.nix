{self, inputs, ...}: {
  flake.nixosConfigurations.mises = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      misesConfiguration
      misesHardware
      misesVM
    ];
  };
}
