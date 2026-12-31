{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    options.niri.theme = lib.mkOption {
      type = lib.types.enum ["dark" "light"];
      default = config.theme.variant or "dark";
      description = "Solarized variant applied on each activation; themeset can switch it until the next one.";
    };

    config = {
      programs.niri.config = lib.mkOrder 600 (with inputs.niri.lib.kdl; [
        # colors: theme.kdl links to solarized-dark.kdl or solarized-light.kdl
        # (switched by ~/scripts/themeset)
        (leaf "include" [ { optional = true; } "theme.kdl" ])
      ]);

      xdg.configFile."niri/solarized-dark.kdl".text = with inputs.niri.lib.kdl; serialize.nodes [
        # Solarized dark — window border colors, linked as theme.kdl by themeset

        (plain "layout" [
          (leaf "background-color" "#002b36")

          (plain "border" [
            (leaf "active-color" "#268bd2")
            (leaf "inactive-color" "#00000000")
            (leaf "urgent-color" "#dc322f")
          ])
        ])

        (plain "overview" [
          (leaf "backdrop-color" "#00212b")
        ])
      ];

      xdg.configFile."niri/solarized-light.kdl".text = with inputs.niri.lib.kdl; serialize.nodes [
        # Solarized light — window border colors, linked as theme.kdl by themeset

        (plain "layout" [
          (leaf "background-color" "#fdf6e3")

          (plain "border" [
            (leaf "active-color" "#268bd2")
            (leaf "inactive-color" "#00000000")
            (leaf "urgent-color" "#dc322f")
          ])
        ])

        (plain "overview" [
          (leaf "backdrop-color" "#eee8d5")
        ])
      ];

      # a plain symlink, not a home.file, so themeset can replace it
      home.activation.niriTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
        run ln -sfn "${config.xdg.configHome}/niri/solarized-${config.niri.theme}.kdl" "${config.xdg.configHome}/niri/theme.kdl"
      '';
    };
  };
}
