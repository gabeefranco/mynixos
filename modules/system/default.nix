{self,...}: {
  flake.nixosModules.system = {...}: {
    imports = with self.nixosModules; [
      nixSettings
      time
      network
      audio
      user
      displayManager
      home
    ];
  };
}
