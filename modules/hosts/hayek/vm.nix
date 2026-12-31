{...}: {
  flake.nixosModules.hayekVM = {...}: {
    virtualisation.vmVariant = {pkgs, ...}: {
      virtualisation = {
        memorySize = 4096;
        cores = 4;
        diskSize = 40000;

        # 3D-accelerated virtual GPU; niri can't run properly without one
        qemu.options = [
          "-vga none"
          "-device virtio-vga-gl"
          "-display gtk,gl=on"
        ];

        # on a non-NixOS host, Nix's QEMU can't find OpenGL drivers by itself
        qemu.package = pkgs.symlinkJoin {
          name = "qemu-with-mesa";
          paths = [pkgs.qemu_kvm];
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            wrapProgram $out/bin/qemu-system-x86_64 \
              --set-default LIBGL_DRIVERS_PATH ${pkgs.mesa}/lib/dri \
              --set-default GBM_BACKENDS_PATH ${pkgs.mesa}/lib/gbm \
              --set-default __EGL_VENDOR_LIBRARY_DIRS ${pkgs.mesa}/share/glvnd/egl_vendor.d
          '';
          inherit (pkgs.qemu_kvm) version meta;
        };
      };
    };
  };
}
