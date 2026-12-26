{...}: {
    flake.nixosModules.user = {pkgs, ...}: {
        users.users.gabe = {
            isNormalUser = true;
            initialPassword = "password";
            extraGroups = [
              "wheel"
            ];
        };
    };
  }
