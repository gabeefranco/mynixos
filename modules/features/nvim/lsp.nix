{...}: {
  # language servers come from nixpkgs instead of Mason
  flake.homeModules.nvim = {...}: {
    programs.nixvim.plugins.lsp = {
      enable = true;
      servers = {
        lua_ls.enable = true;
        pylsp.enable = true;
        ts_ls.enable = true;
        tailwindcss.enable = true;
        astro.enable = true;
        emmet_language_server.enable = true;
        jdtls.enable = true;
        clangd.enable = true;
      };
    };
  };
}
