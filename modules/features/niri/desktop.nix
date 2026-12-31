{self, inputs, ...}: {
  flake.nixosModules.niriDesktop = {
    imports = [self.nixosModules.niri];
    home-manager.users.gabe.imports = [self.homeModules.niriDesktop];
  };

  flake.homeModules.niriDesktop = {...}: {
    imports = [self.homeModules.niri];
    # niri.theme = "light"; # overrides theme.variant

    xdg.configFile."niri/host.kdl".text = with inputs.niri.lib.kdl; serialize.nodes [
      (plain "input" [
        (plain "keyboard" [
          (plain "xkb" [
            (leaf "layout" "us")
            (leaf "variant" "intl")
          ])
        ])
      ])

      (leaf "spawn-sh-at-startup" "~/scripts/rgb-wal.sh")
    ];
  };
}
