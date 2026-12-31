{self, inputs, ...}: {
  flake.nixosModules.niriLaptop = {
    imports = [self.nixosModules.niri];
    home-manager.users.gabe.imports = [self.homeModules.niriLaptop];
  };

  flake.homeModules.niriLaptop = {lib, pkgs, ...}:
  let
    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
    brightnessctl = lib.getExe pkgs.brightnessctl;
  in {
    imports = [self.homeModules.niri];
    # niri.theme = "light"; # overrides theme.variant

    xdg.configFile."niri/host.kdl".text = with inputs.niri.lib.kdl; serialize.nodes [
      (plain "input" [
        (plain "keyboard" [
          (plain "xkb" [
            (leaf "layout" "br")
            (leaf "variant" "abnt2")
          ])
        ])
      ])

      (plain "binds" [
        # brightness controls
        (node "XF86MonBrightnessUp" { allow-when-locked = true; } [
          (leaf "spawn-sh" "${brightnessctl} set +5%")
        ])
        (node "XF86MonBrightnessDown" { allow-when-locked = true; } [
          (leaf "spawn-sh" "${brightnessctl} set 5%-")
        ])

        # alternate volume control (in addition to common config)
        (node "XF86AudioRaiseVolume" { allow-when-locked = true; } [
          (leaf "spawn-sh" "${wpctl} set-volume @DEFAULT_SINK@ 5%+")
        ])
        (node "XF86AudioLowerVolume" { allow-when-locked = true; } [
          (leaf "spawn-sh" "${wpctl} set-volume @DEFAULT_SINK@ 5%-")
        ])
        (node "XF86AudioMute" { allow-when-locked = true; } [
          (leaf "spawn-sh" "${wpctl} set-mute @DEFAULT_SINK@ toggle")
        ])
      ])

      (plain "layout" [
        # single window uses the full screen width instead of being centered
        (leaf "always-center-single-column" false)
        (plain "default-column-width" [
          (leaf "proportion" 1.0)
        ])
      ])
    ];
  };
}
