{...}: {
  flake.nixosModules.misesVM = {...}: {
    virtualisation.vmVariant = {
      virtualisation = {
        memorySize = 8192;
        cores = 4;
        diskSize = 40000;
      };
    };
  };
}
