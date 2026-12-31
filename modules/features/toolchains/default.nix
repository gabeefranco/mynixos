{self, ...}: {
  flake.nixosModules.toolchains = {
    home-manager.users.gabe.imports = [self.homeModules.toolchains];
  };

  # global defaults; a project's devenv.nix overrides them
  flake.homeModules.toolchains = {pkgs, ...}: {
    programs.java = {
      enable = true;
      package = pkgs.jdk21; # installs it and sets JAVA_HOME
    };

    home.packages = with pkgs; [
      maven
      gradle
      nodejs_24 # current LTS
      go
    ];
  };
}
