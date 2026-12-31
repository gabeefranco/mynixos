{self, ...}: {
  flake.nixosModules.git = {
    home-manager.users.gabe.imports = [self.homeModules.git];
  };

  flake.homeModules.git = {
    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "Gabriel Franco";
          email = "gabefgonc@gmail.com";
        };
        init.defaultBranch = "main";
      };
    };
    programs.gh.enable = true;
  };
}
