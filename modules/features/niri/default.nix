{inputs, ...}: {
  # system side: installs niri and loads niri-flake's modules
  flake.nixosModules.niri = {pkgs, ...}: {
    imports = [inputs.niri.nixosModules.niri];

    # we use nixpkgs' niri, so niri-flake's binary cache isn't needed
    niri-flake.cache.enable = false;

    # X11 apps; niri starts it on demand
    environment.systemPackages = [pkgs.xwayland-satellite];

    programs.niri = {
      enable = true;
      # niri-flake's own niri-stable is too old for blur
      package = pkgs.niri;
    };
  };

  # host.kdl comes from niriDesktop or niriLaptop
  flake.homeModules.niri = {lib, ...}: {
    programs.niri.config = lib.mkOrder 1000 (with inputs.niri.lib.kdl; [
      # host specific config
      (leaf "include" [ { optional = true; } "host.kdl" ])
    ]);
  };
}
