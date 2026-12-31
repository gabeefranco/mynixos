{...}: {
  flake.homeModules.nvim = {pkgs, ...}:
  let
    # pinned to the commits in your old lazy-lock.json
    solarized = pkgs.vimUtils.buildVimPlugin {
      pname = "solarized.nvim";
      version = "a8085e2";
      src = pkgs.fetchFromGitHub {
        owner = "maxmx03";
        repo = "solarized.nvim";
        rev = "a8085e29883ddcfb39bd46197eb32ef00df05368";
        hash = "sha256-+GTY7p8BDwwy3r2/8yXG3WdwIk3/23mBuSC60qzjT18=";
      };
    };
    mdx = pkgs.vimUtils.buildVimPlugin {
      pname = "mdx.nvim";
      version = "6c3dc7c";
      src = pkgs.fetchFromGitHub {
        owner = "davidmh";
        repo = "mdx.nvim";
        rev = "6c3dc7c4a4b58b5d86404c21a9b4655282ca08c5";
        hash = "sha256-gkEz2fGQxZkqrJwVyB1LW8d6Z3BUR+nm4e7qX5D3Ak4=";
      };
      doCheck = false;
    };
    # same commit and hash as nixpkgs', fetched from the GitHub mirror because
    # Codeberg was answering 504
    jdtls = pkgs.vimPlugins.nvim-jdtls.overrideAttrs {
      src = pkgs.fetchFromGitHub {
        owner = "mfussenegger";
        repo = "nvim-jdtls";
        rev = "77ccaeb422f8c81b647605da5ddb4a7f725cda90";
        hash = "sha256-ySaJ/eKtYmFoTWEKoFiiNWf+B8YIwUEqg/tKUOTcFfI=";
      };
    };
  in {
    programs.nixvim = {
      extraPlugins = [solarized mdx jdtls];
      extraConfigLuaPre = builtins.readFile ./theme.lua;
      extraConfigLua = builtins.readFile ./autocmds.lua;
      extraConfigLuaPost = builtins.readFile ./harpoon.lua;
      extraPackages = with pkgs; [ripgrep fd];

      plugins = {
        treesitter = {
          enable = true;
          settings.highlight.enable = true;
        };
        web-devicons.enable = true;
        which-key.enable = true;
        render-markdown = {
          enable = true;
          settings.completions.lsp.enabled = true;
        };
        mini = {
          enable = true;
          modules.pairs = {};
        };
        lualine = {
          enable = true;
          settings.options.theme = "auto";
        };
        nvim-tree.enable = true;
        harpoon.enable = true;
        telescope = {
          enable = true;
          extensions.fzf-native.enable = true;
          keymaps = {
            "<leader>ff" = {
              action = "find_files";
              options.desc = "Telescope find files";
            };
            "<leader>fg" = {
              action = "live_grep";
              options.desc = "Telescope live grep";
            };
          };
        };
        tmux-navigator.enable = true;
        cmp = {
          enable = true;
          settings = {
            mapping = {
              "<C-b>" = "cmp.mapping.scroll_docs(-4)";
              "<C-f>" = "cmp.mapping.scroll_docs(4)";
              "<C-Space>" = "cmp.mapping.complete()";
              "<C-e>" = "cmp.mapping.abort()";
              "<CR>" = "cmp.mapping.confirm({ select = true })";
            };
            sources = [{name = "nvim_lsp";}];
          };
        };
      };

      keymaps = [
        {
          mode = "n";
          key = "<leader>e";
          action = ":NvimTreeToggle<cr>";
          options.desc = "open file explorer (Nvim Tree)";
        }
        {
          mode = "n";
          key = "<leader>?";
          action.__raw = ''function() require("which-key").show({ global = false }) end'';
          options.desc = "Buffer Local Keymaps (which-key)";
        }
      ];
    };
  };
}
