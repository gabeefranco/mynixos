{inputs, ...}: {
  # everything you had explicitly installed that no other feature covers
  flake.nixosModules.apps = {lib, pkgs, ...}: {
    nixpkgs.config.allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) ["google-chrome" "spotify" "claude-code"];

    # trash, and mounting drives and phones, in pcmanfm
    services.gvfs.enable = true;

    # open folders (e.g. from the browser's downloads) in pcmanfm, PDFs in Okular
    xdg.mime.defaultApplications = {
      "inode/directory" = "pcmanfm.desktop";
      "application/pdf" = "okularApplication_pdf.desktop";
      "text/html" = "librewolf.desktop";
      "application/xhtml+xml" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
    };

    # for AppImages such as LearnHarness
    programs.appimage = {
      enable = true;
      binfmt = true;
    };

    environment.systemPackages =
      [inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs]
      ++ (with pkgs; [
        # browsers and desktop
        google-chrome
        kdePackages.okular
        pcmanfm
        adwaita-icon-theme # pcmanfm has no folder or file icons without it
        imv
        pavucontrol
        spotify
        qemu_kvm
        scrcpy
        android-tools

        # wayland tools
        awww
        wl-clipboard
        wl-mirror
        wev
        xrdb
        xdotool
        xbindkeys
        dex
        brightnessctl

        # terminal
        bluetui
        claude-code
        acpi
        efibootmgr
        chafa
        gnuplot
        nmap
        wol
        curl
        wget
        rsync
        tree
        zip
        unzip
        strace

        # building
        gcc
        gnumake
        cmake
        sccache
        tree-sitter
        argagg
        (python3.withPackages (ps: [ps.pillow]))
        (texlive.combine {
          inherit (texlive)
            scheme-basic
            collection-fontsrecommended
            collection-latex
            collection-latexextra
            collection-latexrecommended
            collection-mathscience;
        })
      ]);
  };
}
