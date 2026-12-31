{self, inputs, ...}: {
  flake.nixosModules.nvim = {
    home-manager.users.gabe.imports = [self.homeModules.nvim];
  };

  flake.homeModules.nvim = {...}: {
    imports = [inputs.nixvim.homeModules.nixvim];

    programs.nixvim = {
      enable = true;
      defaultEditor = true;

      globals = {
        mapleader = " ";
        maplocalleader = "\\";
        loaded_netrw = 1;
        loaded_netrwPlugin = 1;
      };

      opts = {
        relativenumber = true;
        tabstop = 2;
        shiftwidth = 2;
        expandtab = true;
        smartindent = true;
        wrap = false;
        clipboard = "unnamedplus";
        termguicolors = true;
      };

      # system clipboard on Wayland
      clipboard.providers.wl-copy.enable = true;
    };
  };
}
