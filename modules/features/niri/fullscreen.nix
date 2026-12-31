{inputs, ...}: {
  flake.homeModules.niri = {lib, ...}: {
    # must stay last so it wins over everything else
    programs.niri.config = lib.mkOrder 1100 (with inputs.niri.lib.kdl; [
      # fullscreen mode overrides (Ctrl+Mod+F): link to fullscreen-mode.kdl while
      # the mode is on, missing otherwise. Must stay last so it wins over the rest.
      (leaf "include" [ { optional = true; } "fullscreen.kdl" ])
    ]);

    xdg.configFile."niri/fullscreen-mode.kdl".text = with inputs.niri.lib.kdl; serialize.nodes [
      # Fullscreen mode — linked as fullscreen.kdl by ~/scripts/niri-fullscreen-mode
      # (Ctrl+Mod+F). It is included last, so everything here overrides config.kdl,
      # theme.kdl and host.kdl. The bar and the tmux clock are handled by the script.

      (plain "layout" [
        (leaf "gaps" 0)

        (plain "border" [
          (flag "off")
        ])
      ])

      # later window rules win: same opacity for active and inactive windows, and
      # square corners (the rounded ones show the background like a border with gaps 0)
      (plain "window-rule" [
        (leaf "opacity" 1.0)
        (leaf "geometry-corner-radius" 0)
      ])

      (plain "window-rule" [
        (leaf "match" { is-active = true; })
        (leaf "opacity" 1.0)
      ])

      (plain "binds" [
        # resize the focused column and give the rest of the screen to its
        # neighbour, so the two columns always fill the screen together
        (plain "Mod+Alt+H" [
          (leaf "spawn" [ "sh" "-c" "~/scripts/niri-pair-resize -5" ])
        ])
        (plain "Mod+Alt+L" [
          (leaf "spawn" [ "sh" "-c" "~/scripts/niri-pair-resize +5" ])
        ])
      ])
    ];
  };
}
