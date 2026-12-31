{self, ...}: {
  flake.nixosModules.zsh = {
    # system-wide enable: needed for zsh to be a login shell
    programs.zsh.enable = true;
    home-manager.users.gabe.imports = [self.homeModules.zsh];
  };

  flake.homeModules.zsh = {config, pkgs, lib, ...}:
  let
    git = lib.getExe pkgs.git;
    bat = lib.getExe pkgs.bat;
    eza = lib.getExe pkgs.eza;
    gcc = lib.getExe pkgs.gcc;
  in {
    home.sessionPath = [
      "$HOME/scripts"
      "$HOME/.local/bin"
    ];

    programs.zsh = {
      enable = true;
      enableCompletion = true; # runs compinit
      autocd = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        gcm = "${git} commit -m";
        ga = "${git} add";
        gp = "${git} push";
        gs = "${git} switch";
        themeset = "~/scripts/themeset";
        v = "nvim";
        # bat picks one by the terminal's background, so it follows themeset
        bat = "${bat} --theme-dark 'Solarized (dark)' --theme-light 'Solarized (light)'";
        compile = "${gcc} -Wall -Wextra -g -O0 -fsanitize=address";
        ls = "${eza} --icons auto";
      };

      history = {
        size = 1000000;
        save = 1000000;
        path = "${config.home.homeDirectory}/.local/share/zsh_history";
        append = true;
        share = true;
        ignoreDups = true;
        ignoreSpace = true;
      };

      initContent = lib.mkMerge [
        # must be loaded before compinit
        (lib.mkOrder 550 ''
          zmodload zsh/complist
        '')

        /* bash */ ''
          # colors
          source ~/.colors.sh
          export color0 color1 foreground background

          # reload colors and prompt after themeset
          TRAPUSR1() {
            source ~/.colors.sh
            set_prompt
          }

          autoload -U colors && colors

          # cmp opts
          zstyle ':completion:*' menu select # tab opens cmp menu
          zstyle ':completion:*' special-dirs true # force . and .. to show in cmp menu
          zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS} ma=0\;33 # colorize cmp menu
          zstyle ':completion:*' squeeze-slashes false # explicit disable to allow /*/ expansion

          # main opts
          setopt auto_menu menu_complete # autocmp first menu match
          setopt auto_param_slash # when a dir is completed, add a / instead of a trailing space
          setopt no_case_glob no_case_match # make cmp case insensitive
          setopt globdots # include dotfiles
          setopt extended_glob # match ~ # ^
          setopt interactive_comments # allow comments in shell
          unsetopt prompt_sp # don't autoclean blanklines
          stty stop undef # disable accidental ctrl s

          bindkey "^a" beginning-of-line
          bindkey "^e" end-of-line
          bindkey "^k" kill-line
          bindkey "^j" backward-word
          bindkey "^k" forward-word
          bindkey "^H" backward-kill-word

          # ctrl J & K for going up and down in prev commands
          bindkey "^J" history-search-forward
          bindkey "^K" history-search-backward

          # prompt
          set_prompt() {
            export NEWLINE=$'\n'
            export PROMPT="''${NEWLINE}%K{$color1}%F{$color0}%D{%_I:%M%P} %K{$color2}%F{$color0} %n %K{$color3}%F{$color0} %~ %f%k ❯ "
          }

          set_prompt
        ''

        # your zshrc turns this off at the very end
        (lib.mkOrder 2000 ''
          unsetopt EXTENDED_GLOB
        '')
      ];
    };
  };
}
