{self, inputs, ...}: {
  flake.nixosConfigurations.smith = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      system
    ];
  };
}
