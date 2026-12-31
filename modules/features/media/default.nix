{self, ...}: {
  # image and video viewers, opened from pcmanfm
  flake.nixosModules.media = {lib, ...}: {
    home-manager.users.gabe.imports = [self.homeModules.media];

    xdg.mime.defaultApplications =
      lib.genAttrs [
        "image/bmp"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/webp"
      ] (_: "qimgv.desktop")
      // lib.genAttrs [
        "video/3gpp"
        "video/mp2t"
        "video/mp4"
        "video/mpeg"
        "video/ogg"
        "video/quicktime"
        "video/webm"
        "video/x-flv"
        "video/x-matroska"
        "video/x-ms-wmv"
        "video/x-msvideo"
      ] (_: "mpv.desktop");
  };

  flake.homeModules.media = {config, lib, pkgs, ...}:
  let
    palettes = {
      dark = { bg = "#002b36"; alt = "#073642"; fg = "#839496"; strong = "#93a1a1"; };
      light = { bg = "#fdf6e3"; alt = "#eee8d5"; fg = "#657b83"; strong = "#586e75"; };
    };
    blue = "#268bd2";

    mpvColors = p: let
      hex = lib.removePrefix "#";
      uosc = lib.concatStringsSep "," (lib.mapAttrsToList (name: color: "${name}=${hex color}") {
        foreground = blue;
        foreground_text = "#fdf6e3";
        background = p.alt;
        background_text = p.strong;
        curtain = p.bg;
        success = "#859900";
        error = "#dc322f";
        match = "#2aa198";
      });
    # quoted, or the color's "#" would start a comment
    in ''
      background-color='${p.bg}'
      osd-color='${p.strong}'
      osd-outline-color='${p.bg}'
      script-opts-append=uosc-color=${uosc}
    '';

    qimgvColors = p: ''
      [Colors]
      background=${p.bg}
      background_fullscreen=${p.bg}
      text=${p.fg}
      icons=${p.fg}
      widget=${p.alt}
      widget_border=${p.alt}
      accent=${blue}
      folderview=${p.bg}
      folderview_topbar=${p.alt}
      scrollbar=${p.fg}
      overlay=${p.alt}
      overlay_text=${p.strong}
      tid=-1
    '';

    dir = config.xdg.configHome;
  in {
    home.packages = [pkgs.qimgv];

    # video downloads; mpv also uses it to play links
    programs.yt-dlp.enable = true;

    programs.mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [
        uosc # timeline and menus
        thumbfast # previews on the timeline
        mpris # media keys and the bar
      ];
      config = {
        # uosc replaces mpv's own on-screen controls
        osc = false;
        osd-bar = false;
        # colors: theme.conf links to one of the solarized files
        include = "~~/theme.conf";
      };
    };

    xdg.configFile = lib.mergeAttrsList (map (variant: {
      "mpv/solarized-${variant}.conf".text = mpvColors palettes.${variant};
      "qimgv/solarized-${variant}.conf".text = qimgvColors palettes.${variant};
    }) ["dark" "light"]);

    # plain symlinks, not home.files, so themeset can replace them
    home.activation.mediaTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ln -sfn "${dir}/mpv/solarized-${config.theme.variant}.conf" "${dir}/mpv/theme.conf"
      run ln -sfn "${dir}/qimgv/solarized-${config.theme.variant}.conf" "${dir}/qimgv/theme.conf"
    '';
  };
}
