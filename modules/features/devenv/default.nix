{self, ...}: {
  flake.nixosModules.devenv = {
    home-manager.users.gabe.imports = [self.homeModules.devenv];
  };

  # replaces mise: toolchains are declared per project in devenv.nix
  flake.homeModules.devenv = {lib, pkgs, ...}: {
    home.packages = [pkgs.devenv];

    # activates a project's environment on cd (run `devenv allow` once)
    programs.zsh.initContent = ''
      eval "$(${lib.getExe pkgs.devenv} hook zsh)"
    '';
  };
}
