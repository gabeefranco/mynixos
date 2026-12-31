{self, inputs, ...}: {
  flake.nixosConfigurations.hayek = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      hayekConfiguration
      hayekHardware
      hayekVM
    ];
  };
}
