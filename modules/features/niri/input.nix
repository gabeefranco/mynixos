{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 400 (with inputs.niri.lib.kdl; [
      # Overview / hot corner (mango: enable_hotarea=0)
      (plain "gestures" [
        (plain "hot-corners" [
          (flag "off")
        ])
      ])

      (plain "input" [
        (plain "keyboard" [
          # xkb layout/variant live in host.kdl
          (leaf "repeat-rate" 40)
          (leaf "repeat-delay" 300)
        ])

        (plain "touchpad" [
          (flag "tap")
          (leaf "drag" true)
          (flag "drag-lock")
          (flag "dwt")
        ])

        (plain "mouse" [ ])

        # mango: sloppy_focus=1, warp_cursor=1
        (flag "focus-follows-mouse")
        (flag "warp-mouse-to-focus")
      ])
    ]);
  };
}
