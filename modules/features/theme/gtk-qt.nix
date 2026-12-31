{...}: {
  # Solarized colors for GTK and Qt apps, following themeset
  flake.homeModules.theme = {config, lib, pkgs, ...}:
  let
    palettes = {
      dark = { bg = "#002b36"; alt = "#073642"; fg = "#839496"; strong = "#93a1a1"; };
      light = { bg = "#fdf6e3"; alt = "#eee8d5"; fg = "#657b83"; strong = "#586e75"; };
    };

    # libadwaita's named colors, which adw-gtk3 also uses
    colors = p: {
      window_bg_color = p.bg;
      window_fg_color = p.fg;
      view_bg_color = p.bg;
      view_fg_color = p.fg;
      headerbar_bg_color = p.alt;
      headerbar_fg_color = p.strong;
      headerbar_backdrop_color = p.bg;
      sidebar_bg_color = p.alt;
      sidebar_fg_color = p.fg;
      sidebar_backdrop_color = p.alt;
      card_bg_color = p.alt;
      card_fg_color = p.fg;
      dialog_bg_color = p.alt;
      dialog_fg_color = p.fg;
      popover_bg_color = p.alt;
      popover_fg_color = p.fg;
      accent_color = "#268bd2";
      accent_bg_color = "#268bd2";
      accent_fg_color = "#fdf6e3";
      destructive_bg_color = "#dc322f";
      error_color = "#dc322f";
      success_color = "#859900";
      warning_color = "#b58900";
    };

    lines = f: p: lib.concatStrings (lib.mapAttrsToList f (colors p));

    # GTK3 and plain GTK4 reload open windows when the theme *name* changes, so
    # there is one theme per variant
    gtkTheme = toolkit: variant: base: {
      name = "themes/solarized-${variant}/${toolkit}/gtk.css";
      value.text = ''
        @import url("${pkgs.adw-gtk3}/share/themes/${base}/${toolkit}/gtk.css");
        ${lines (name: value: "@define-color ${name} ${value};\n") palettes.${variant}}'';
    };

    # libadwaita ignores the theme name and follows color-scheme instead
    gtk4Colors = variant: ''
      @media (prefers-color-scheme: ${variant}) {
        :root {
        ${lines (name: value: "  --${lib.replaceStrings ["_"] ["-"] name}: ${value};\n") palettes.${variant}}}
      }
    '';

    # KDE apps (Okular) ignore the Qt palette and apply a KDE color scheme of
    # their own (Breeze), unless one is selected by name in kdeglobals
    kdeScheme = variant: "Solarized-${variant}";
    kdeColors = variant: let
      p = palettes.${variant};
      group = name: bg: fg: ''
        [Colors:${name}]
        BackgroundNormal=${bg}
        BackgroundAlternate=${p.alt}
        ForegroundNormal=${fg}
        ForegroundActive=${p.strong}
        ForegroundInactive=${p.fg}
        ForegroundLink=#268bd2
        ForegroundVisited=#6c71c4
        ForegroundNegative=#dc322f
        ForegroundNeutral=#b58900
        ForegroundPositive=#859900
        DecorationFocus=#268bd2
        DecorationHover=#268bd2

      '';
    in lib.concatStrings [
      ''
        [General]
        Name=${kdeScheme variant}

        [UiSettings]
        ColorScheme=${kdeScheme variant}

        [Icons]
        Theme=${if variant == "dark" then "Qogir-Dark" else "Qogir-Light"}

      ''
      (group "Window" p.bg p.fg)
      (group "View" p.bg p.fg)
      (group "Button" p.alt p.strong)
      (group "Header" p.alt p.strong)
      (group "Tooltip" p.alt p.fg)
      (group "Complementary" p.alt p.fg)
      (group "Selection" "#268bd2" "#fdf6e3")
    ];
  in {
    xdg.dataFile = lib.listToAttrs ([
      (gtkTheme "gtk-3.0" "dark" "adw-gtk3-dark")
      (gtkTheme "gtk-3.0" "light" "adw-gtk3")
      (gtkTheme "gtk-4.0" "dark" "adw-gtk3-dark")
      (gtkTheme "gtk-4.0" "light" "adw-gtk3")
    ] ++ map (variant: {
      name = "color-schemes/${kdeScheme variant}.colors";
      value.text = kdeColors variant;
    }) [ "dark" "light" ]);

    xdg.configFile = {
      "gtk-4.0/gtk.css".text = gtk4Colors "dark" + gtk4Colors "light";
      "kde/solarized-dark.colors".text = kdeColors "dark";
      "kde/solarized-light.colors".text = kdeColors "light";
    };

    # a plain symlink, not a home.file, so themeset can replace it
    home.activation.kdeTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ln -sfn "${config.xdg.configHome}/kde/solarized-${config.theme.variant}.colors" "${config.xdg.configHome}/kdeglobals"
    '';

    dconf.settings."org/gnome/desktop/interface".gtk-theme = "solarized-${config.theme.variant}";

    # Qt takes its palette from the GTK3 theme
    qt = {
      enable = true;
      platformTheme.name = "gtk3";
    };
  };
}
