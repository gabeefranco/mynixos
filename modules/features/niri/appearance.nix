{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 200 (with inputs.niri.lib.kdl; [
      (plain "cursor" [
        (leaf "xcursor-size" 24)
      ])

      # Window effect (blur is enabled per window in the window-rule below)
      (plain "blur" [
        (leaf "passes" 2)
        (leaf "offset" 3)
        (leaf "noise" 0.02)
        (leaf "saturation" 1.2)
      ])
    ]);
  };
}
