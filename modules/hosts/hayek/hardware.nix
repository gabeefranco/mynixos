{...}: {
  flake.nixosModules.hayekHardware = {pkgs, ...}: {
    nixpkgs.hostPlatform = "x86_64-linux";
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    hardware.firmware = [pkgs.sof-firmware];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Placeholders until you have the real machine's layout:
    fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
    fileSystems."/boot" = { device = "/dev/disk/by-label/boot"; fsType = "vfat"; };
  };
}
