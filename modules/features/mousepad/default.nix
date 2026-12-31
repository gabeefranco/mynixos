{self, ...}: {
  # the graphical editor for text and code files; $EDITOR stays nvim
  flake.nixosModules.mousepad = {lib, ...}: {
    home-manager.users.gabe.imports = [self.homeModules.mousepad];

    xdg.mime.defaultApplications = lib.genAttrs [
      "application/javascript"
      "application/json"
      "application/sql"
      "application/toml"
      "application/x-shellscript"
      "application/x-tiled-tsx" # .tsx
      "application/x-zerosize" # empty files
      "application/xml"
      "application/yaml"
      "text/css"
      "text/csv"
      "text/javascript"
      "text/markdown"
      "text/plain"
      "text/rust"
      "text/vnd.trolltech.linguist" # .ts
      "text/x-c++hdr"
      "text/x-c++src"
      "text/x-chdr"
      "text/x-cmake"
      "text/x-csrc"
      "text/x-go"
      "text/x-haskell"
      "text/x-java"
      "text/x-kotlin"
      "text/x-log"
      "text/x-lua"
      "text/x-makefile"
      "text/x-nix"
      "text/x-patch"
      "text/x-python"
      "text/x-qml"
      "text/x-tex"
      "text/x-todo-txt" # what .nix, .ini or .conf files can be taken for
      "text/xml"
    ] (_: "org.xfce.mousepad.desktop");
  };

  flake.homeModules.mousepad = {config, pkgs, ...}: {
    home.packages = [pkgs.mousepad];

    # syntax colors, switched by themeset
    dconf.settings."org/xfce/mousepad/preferences/view".color-scheme =
      "solarized-${config.theme.variant}";
  };
}
