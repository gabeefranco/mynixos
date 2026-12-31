{...}: {
    flake.nixosModules.user = {pkgs, ...}: {
        users.users."gabe" = {
            shell = pkgs.zsh;
            description = "Gabriel Franco";
            isNormalUser = true;
            initialPassword = "password";
            extraGroups = [
              "wheel"
              "networkmanager"
            ];
        };
    };
  }
