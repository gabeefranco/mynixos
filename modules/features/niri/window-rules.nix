{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 800 (with inputs.niri.lib.kdl; [
      # Window rules (mango: border_radius=6, focused/unfocused opacity, blur=1)
      (plain "window-rule" [
        (leaf "geometry-corner-radius" 6)
        (leaf "clip-to-geometry" true)
        (leaf "opacity" 0.8)
        (plain "background-effect" [
          (leaf "blur" true)
        ])
      ])

      (plain "window-rule" [
        (leaf "match" { is-active = true; })
        (leaf "opacity" 0.95)
      ])
    ]);
  };
}
