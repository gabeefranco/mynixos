{self, ...}: {
  flake.nixosModules.librewolf = {
    home-manager.users.gabe.imports = [self.homeModules.librewolf];
  };

  flake.homeModules.librewolf = {config, lib, pkgs, ...}:
  let
    themes = {
      dark = "{24ab4f91-e91c-4c5b-868b-1c38c731695f}"; # Solarized Dark
      light = "{71864fba-a0ac-47f5-a514-e5f3378b9c12}"; # Solarized-Light
    };

    fromAddonsSite = slug: {
      installation_mode = "normal_installed";
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    };
  in {
    programs.librewolf = {
      enable = true;

      # written to librewolf.overrides.cfg
      settings = {
        "privacy.resistFingerprinting" = false;

        # web pages follow the system's light/dark preference
        "layout.css.prefers-color-scheme.content-override" = 2;

        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;

        # reopen the previous session's windows and tabs
        "browser.startup.page" = 3;

        "extensions.activeThemeID" = themes.${config.theme.variant or "dark"};

        # carried over from your profile
        "librewolf.webgl.prompt" = false;
        "privacy.sanitize.sanitizeOnShutdown" = false;
      };

      # uBlock Origin already ships with LibreWolf
      policies.ExtensionSettings = {
        ${themes.dark} = fromAddonsSite "solarized-dark-afraidofmusic";
        ${themes.light} = fromAddonsSite "solarized-light";
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = fromAddonsSite "bitwarden-password-manager";
      };
    };

    # without this a browser theme decides the pages' color scheme, not the system
    # force: themeset replaces both links with edited copies
    home.file.".librewolf/librewolf.overrides.cfg" = {
      force = true;
      text = lib.mkAfter ''
        lockPref("browser.theme.content-theme", 2);
      '';
    };

    # LibreWolf 147+ reads the overrides from the XDG directory, but Home
    # Manager still writes them to ~/.librewolf
    xdg.configFile."librewolf/librewolf/librewolf.overrides.cfg" = {
      force = true;
      text = config.home.file.".librewolf/librewolf.overrides.cfg".text;
    };

    # set-theme.sh dark|light, used by themeset
    xdg.configFile."librewolf/set-theme.sh" = {
      executable = true;
      text = ''
        #!/bin/sh
        case "$1" in
          dark) id='${themes.dark}' ;;
          light) id='${themes.light}' ;;
          *) echo "usage: set-theme.sh dark|light" >&2; exit 1 ;;
        esac
        for f in "$HOME/.librewolf/librewolf.overrides.cfg" \
                 "${config.xdg.configHome}/librewolf/librewolf/librewolf.overrides.cfg"; do
          [ -f "$f" ] || continue
          ${lib.getExe pkgs.gnused} "/extensions\.activeThemeID/s/{[^}]*}/$id/" "$f" > "$f.tmp" && mv -f "$f.tmp" "$f"
        done
        # an existing profile keeps its old theme: without this pref LibreWolf
        # takes the default one again. Only sticks while LibreWolf is closed.
        for f in "${config.xdg.configHome}"/librewolf/librewolf/*/prefs.js; do
          [ -f "$f" ] || continue
          ${lib.getExe pkgs.gnused} -i '/"browser\.migration\.version"/d' "$f"
        done
      '';
    };
  };
}
