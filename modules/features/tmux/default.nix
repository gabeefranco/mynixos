{self, ...}: {
  flake.nixosModules.tmux = {
    home-manager.users.gabe.imports = [self.homeModules.tmux];
  };

  flake.homeModules.tmux = {config, lib, pkgs, ...}:
  let
    dir = "${config.xdg.configHome}/tmux";
    plugins = pkgs.tmuxPlugins;
  in {
    programs.tmux = {
      enable = true;
      terminal = "tmux-256color";
      sensibleOnTop = true;
      plugins = [
        plugins.resurrect
        plugins.vim-tmux-navigator
      ];
      extraConfig = ''
        unbind C-a
        set -g prefix C-a
        bind C-a send-prefix

        set -g mouse on

        # ---------- Tema (Solarized, no estilo da waybar) ----------
        # As cores vêm de ~/.config/tmux/theme.conf (link para solarized-dark.conf ou
        # solarized-light.conf, trocado pelo script themeset). O dark é carregado antes
        # como fallback caso o link ainda não exista.
        source-file -q ~/.config/tmux/solarized-dark.conf
        source-file -q ~/.config/tmux/theme.conf

        # truecolor e sublinhado colorido no alacritty
        set -as terminal-features ",alacritty*:RGB:usstyle"

        set -g status-position top
        set -g status-justify left
        set -g status-interval 1
        set -g status-style "bg=#{@bg},fg=#{@fg_emph}"

        # janelas no estilo dos workspaces: ativa em ciano, as outras em fg
        set -g status-left ""
        set -g window-status-separator ""
        set -g window-status-format " #I #W "
        set -g window-status-current-format " #I #W "
        set -g window-status-style "fg=#{@fg}"
        set -g window-status-current-style "bg=#{@cyan},fg=#{@bg},bold"
        set -g window-status-activity-style "fg=#{@comment},underscore,us=#{@comment}"
        set -g window-status-bell-style "bg=#{@red},fg=#{@bg}"

        # módulos: separador à esquerda em bg_hl e texto + sublinhado na cor de destaque
        # sessão (laranja invertido enquanto o prefixo está ativo) | título do painel | relógio
        set -g status-right-length 120
        set -g status-right "\
        #[fg=#{@bg_hl}]│\
        #{?client_prefix,#[bg=#{@orange}#,fg=#{@bg}#,bold],#[fg=#{@blue}#,underscore#,us=#{@blue}]} #S #[default]\
        #[fg=#{@bg_hl}]│\
        #[fg=#{@fg_emph},underscore,us=#{@comment}] #{?window_bigger,[#{window_offset_x}#,#{window_offset_y}] ,}#{=30:pane_title} #[default]"

        # relógio: só aparece no modo tela cheia do niri (sem waybar). O script
        # ~/scripts/tmux-clock adiciona/remove o #{T:@clock} do status-right.
        set -g @clock "\
        #[fg=#{@bg_hl}]│\
        #[fg=#{@yellow},underscore,us=#{@yellow}] %H:%M:%S // %Y.%m.%d #[default]"
        if-shell '[ -e ~/.config/niri/fullscreen.kdl ]' 'set -ag status-right "#{T:@clock}"'

        # bordas, mensagens (como os tooltips) e modo de cópia
        set -g pane-border-style "fg=#{@bg_hl}"
        set -g pane-active-border-style "fg=#{@cyan}"
        set -g pane-border-lines single
        set -g message-style "bg=#{@bg_hl},fg=#{@fg_emph}"
        set -g message-command-style "bg=#{@bg_hl},fg=#{@yellow}"
        set -g mode-style "bg=#{@cyan},fg=#{@bg}"
        set -g display-panes-colour "#{@comment}"
        set -g display-panes-active-colour "#{@cyan}"
        set -g clock-mode-colour "#{@cyan}"

        unbind r
        bind r source ~/.config/tmux/tmux.conf

        bind h split-window -v -c "#{pane_current_path}"
        bind v split-window -h -c "#{pane_current_path}"

        # must come last: continuum saves sessions through status-right
        run-shell ${plugins.continuum.rtp}
      '';
    };

    xdg.configFile = {
      "tmux/solarized-dark.conf".source = ./solarized-dark.conf;
      "tmux/solarized-light.conf".source = ./solarized-light.conf;
    };

    home.activation.tmuxTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ln -sfn "${dir}/solarized-${config.theme.variant or "dark"}.conf" "${dir}/theme.conf"
    '';
  };
}
