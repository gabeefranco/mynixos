{...}: {
  flake.nixosModules.hayekHardware = {pkgs, ...}: {
    imports = [ ./_hardware_generated.nix ];    
   
    nixpkgs.hostPlatform = "x86_64-linux";
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    hardware.firmware = [pkgs.sof-firmware];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

  };
}
