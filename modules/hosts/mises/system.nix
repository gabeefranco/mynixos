{self, ...}: {
  flake.nixosModules.misesConfiguration = {pkgs, ...}: {
    system.stateVersion = "26.05";

    networking.hostName = "mises";

    imports = with self.nixosModules; [
      system 
      zsh
      theme
      alacritty
      fuzzel
      tmux
      git
      librewolf
      nvim
      devenv
      toolchains
      apps
      media
      mousepad
      services
      fonts
      rgb
      scriptsCommon
      scriptsDesktop
      shellUtils
      waybarDesktop
      quickshellDesktop
      niriDesktop
    ];
  };
}
