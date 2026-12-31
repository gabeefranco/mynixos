{...}: {
  flake.homeModules.shellUtils = {...}: {
    programs.zoxide.enable = true;
    programs.fzf.enable = true;
  };

  flake.nixosModules.shellUtils = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      eza
      bat
      fd
      ripgrep
      killall
      file
    ];
  };
}
