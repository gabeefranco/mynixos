{self, ...}: {
  flake.nixosModules.hayekConfiguration = {pkgs, ...}: {

    system.stateVersion = "26.05";

    networking.hostName = "hayek";

    imports = with self.nixosModules; [
      system
      bluetooth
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
      scriptsCommon
      scriptsLaptop
      shellUtils
      waybarLaptop
      quickshellLaptop
      niriLaptop
    ];
  };
}
