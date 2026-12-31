{...}: {
  # desktop only: used by rgb-wal.sh
  flake.nixosModules.rgb = {
    services.hardware.openrgb.enable = true;
  };
}
