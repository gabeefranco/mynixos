{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 500 (with inputs.niri.lib.kdl; [
      # Layout (mango scroller settings)
      (plain "layout" [
        (leaf "gaps" 10)

        (leaf "center-focused-column" "never")
        (flag "always-center-single-column")

        (plain "default-column-width" [
          (leaf "proportion" 0.8)
        ])

        (plain "preset-column-widths" [
          (leaf "proportion" 0.5)
          (leaf "proportion" 0.8)
          (leaf "proportion" 1.0)
        ])

        # thin border around the active window; colors come from theme.kdl
        (plain "focus-ring" [
          (flag "off")
        ])

        (plain "border" [
          (leaf "width" 2)
        ])

        (plain "shadow" [
          (flag "off")
        ])
      ])
    ]);
  };
}
