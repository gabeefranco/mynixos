{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 300 (with inputs.niri.lib.kdl; [
      # Animations (disabled in mango, enabled here).
      # window-open/close reuse mango's curves and durations, springs keep niri defaults.
      (plain "animations" [
        (plain "window-open" [
          (leaf "duration-ms" 400)
          (leaf "curve" [ "cubic-bezier" 0.46 1.0 0.29 1 ])
        ])
        (plain "window-close" [
          (leaf "duration-ms" 400)
          (leaf "curve" [ "cubic-bezier" 0.08 0.92 0 1 ])
        ])
        (plain "workspace-switch" [
          (leaf "spring" { damping-ratio = 1.0; stiffness = 1000; epsilon = 0.0001; })
        ])
        (plain "horizontal-view-movement" [
          (leaf "spring" { damping-ratio = 1.0; stiffness = 800; epsilon = 0.0001; })
        ])
        (plain "window-movement" [
          (leaf "spring" { damping-ratio = 1.0; stiffness = 800; epsilon = 0.0001; })
        ])
        (plain "window-resize" [
          (leaf "spring" { damping-ratio = 1.0; stiffness = 800; epsilon = 0.0001; })
        ])
      ])
    ]);
  };
}
