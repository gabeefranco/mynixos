{self,...}: {
  flake.nixosModules.system = {...}: {
    imports = with self.nixosModules; [
      nixSettings
      network
      audio
      user
      displayManager
      home
    ];
  };
}
