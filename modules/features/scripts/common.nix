{self, ...}: {
  # installed into ~/scripts, which the zsh module puts on PATH
  flake.nixosModules.scriptsCommon = {
    home-manager.users.gabe.imports = [self.homeModules.scriptsCommon];
  };

  flake.homeModules.scriptsCommon = {config, lib, pkgs, ...}:
  let
    bat = lib.getExe pkgs.bat;
    chromium = lib.getExe pkgs.chromium;
    cliphist = lib.getExe pkgs.cliphist;
    curl = lib.getExe pkgs.curl;
    fuzzel = lib.getExe pkgs.fuzzel;
    fzf = lib.getExe pkgs.fzf;
    gimp = lib.getExe pkgs.gimp;
    dconf = lib.getExe pkgs.dconf;
    niri = lib.getExe pkgs.niri;
    jq = lib.getExe pkgs.jq;
    nmcli = lib.getExe' pkgs.networkmanager "nmcli";
    notifySend = lib.getExe pkgs.libnotify;
    python = lib.getExe pkgs.python3;
    qs = lib.getExe config.programs.quickshell.package;
    tmux = lib.getExe pkgs.tmux;
    ueberzugpp = lib.getExe' pkgs.ueberzugpp "ueberzugpp";
    wmenu = lib.getExe pkgs.wmenu;
    xrdb = lib.getExe pkgs.xrdb;
    script = text: {
      executable = true;
      inherit text;
    };
  in {
    home.file = {
      "scripts/eduroam-pass" = script ''
      #!/usr/bin/env bash
      # eduroam-pass: set the 802-1x.password of a NetworkManager connection.
      #
      # Usage:
      #   eduroam-pass                 -> prompts for connection name and password
      #   eduroam-pass <conn>          -> prompts for password
      #   eduroam-pass <conn> <pass>   -> sets it directly (password visible in ps/history)

      set -euo pipefail

      if [ "$#" -gt 2 ]; then
          echo "Usage: ''${0##*/} [connection [password]]" >&2
          exit 1
      fi

      conn="''${1-}"
      pass="''${2-}"

      if [ -z "$conn" ]; then
          read -r -p "Connection name: " conn
      fi

      if [ -z "$conn" ]; then
          echo "Error: connection name cannot be empty." >&2
          exit 1
      fi

      if [ "$#" -lt 2 ]; then
          read -r -s -p "Password for '$conn': " pass
          echo
      fi

      if [ -z "$pass" ]; then
          echo "Error: password cannot be empty." >&2
          exit 1
      fi

      ${nmcli} connection modify "$conn" 802-1x.password "$pass"
      echo "Updated 802-1x.password for '$conn'."
      '';

      "scripts/fzfub" = script ''
      #!/bin/sh

      # ueberzugpp stuff
      case "$(uname -a)" in
          *Darwin*) UEBERZUG_TMP_DIR="$TMPDIR" ;;
          *) UEBERZUG_TMP_DIR="/tmp" ;;
      esac

      cleanup() {
          ${ueberzugpp} cmd -s "$SOCKET" -a exit
      }
      trap cleanup HUP INT QUIT TERM EXIT

      UB_PID_FILE="$UEBERZUG_TMP_DIR/.$(uuidgen)"
      ${ueberzugpp} layer --no-stdin --silent --use-escape-codes --pid-file "$UB_PID_FILE"
      UB_PID=$(cat "$UB_PID_FILE")

      export SOCKET="$UEBERZUG_TMP_DIR"/ueberzugpp-"$UB_PID".socket

      # fzf optional settings:
      # first argument: directory
      # second argument: preset options
      # third argument: any other options
      # example using wallpapermenu opts: 
      # fzfub ~/pics w --tac

      case $2 in
      		*w) # wallpapermenu options
      				FZFARGS='ctrl-t:execute-silent(wallpapermenu {} tendency),ctrl-f:execute-silent(wallpapermenu {} flare),ctrl-d:execute-silent(wallpapermenu {} dim),ctrl-g:execute-silent(wallpapermenu {} grove),ctrl-w:execute-silent(wallpapermenu {}),ctrl-e:become(${gimp} {+} > /dev/null 2>&1)'
      				ILABEL='·.·★⋆⁺₊⋆·.·★⋆⁺₊⋆𝖜𝖆𝖑𝖑𝖕𝖆𝖕𝖊𝖗 𝖒𝖊𝖓𝖚⋆⁺₊⋆★·.·⋆⁺₊⋆★·.·'
      				LABEL='[ᴄᴛʀʟ 𝐰·ᴘʏᴡᴀʟ 𝐝·ᴅɪᴍ 𝐟·ғʟᴀʀᴇ 𝐠·ɢʀᴏᴠᴇ 𝐭·ᴛᴇɴᴅᴇɴᴄʏ]' ;;
      		*m) # ₊⊹ɪᴍɢᴍɢᴋ⊹₊ options
      				FZFARGS='ctrl-r:become(fzfubrefresh {}),ctrl-e:execute-silent(imgmgk stripexif {})+become(fzfubrefresh {}),alt-j:execute-silent(imgmgk jpg {})+become(fzfubrefresh {}),alt-p:execute-silent(imgmgk png {})+become(fzfubrefresh {}),ctrl-d:execute(rm -i {} && ${notifySend} {} deleted)+become(fzfubrefresh {}),ctrl-s:execute-silent(imgmgk scale {+})+become(fzfubrefresh {}),ctrl-b:execute-silent(imgmgk bw {+})+become(fzfubrefresh {}),ctrl-w:execute-silent(imgmgk wm {+})+become(fzfubrefresh {}),ctrl-g:become(${gimp} {+} > /dev/null 2>&1),ctrl-t:execute-silent(imgmgk transparency {+})+become(fzfubrefresh {}),ctrl-f:execute-silent(imgmgk flip {+})+become(fzfubrefresh {}),ctrl-v:execute-silent(imgmgk vflip {+})+become(fzfubrefresh {}),ctrl-l:execute-silent(imgmgk border {+})+become(fzfubrefresh {}),ctrl-h:execute-silent(imgmgk wborder {+})+become(fzfubrefresh {})'
      				ILABEL="[ᴀʟᴛ: 𝐣·ᴊᴘɢ 𝐩·ᴘɴɢ | ᴄᴛʀʟ: 𝐝·ᴅᴇʟ 𝐞·ᴇxɪғ 𝐛·ʙ&ᴡ 𝐰·ᴡᴛʀᴍᴀʀᴋ"
      				LABEL="𝐠·➡ɢɪᴍᴘ 𝐭·ᴛʀᴀɴsᴘᴀʀᴇɴᴛ 𝐟/𝐯·ғʟɪᴘ 𝐥·ʙʟᴋ 𝐡·ᴡʜᴛᴇ ʙᴏʀᴅʀ]" ;;
      		*c) # cliphist options
      				ILABEL="ᴄʟɪᴘʜɪsᴛ: ᴇɴᴛᴇʀ/ᴄᴛʀʟ-c: ᴄᴏᴘʏ"
      				LABEL="[ᴄᴛʀʟ g: ᴇᴅɪᴛ ɪɴ ɢɪᴍᴘ | d: ᴅᴇʟ | t: ᴛᴏ ᴛʀᴀɴsᴘᴀʀᴇɴᴛ]"
      				FZFARGS='enter:execute(${cliphist} copy {}),ctrl-c:execute(${cliphist} copy {}),ctrl-t:execute-silent(imgmgk transparencyrecopy {+}),ctrl-g:become(${gimp} {+} > /dev/null 2>&1),ctrl-d:execute(rm {} && ${notifySend} {} deleted)' ;;	
      		*) FZFARGS='ctrl-d:execute(rm -i {} && ${notifySend} {} deleted)' ;; # normal options
      esac

      # run fzf with preview and given vars
      ${fzf} --walker-root=''${1:-$PWD} $3 -m --bind "$FZFARGS" --style ''${STYLE:-full} --reverse --preview-border --preview-label "$LABEL" --input-label "$ILABEL" --preview="${ueberzugpp} cmd -s $SOCKET -i fzfpreview -a add \
                                  -x \$FZF_PREVIEW_LEFT -y \$FZF_PREVIEW_TOP \
                                  --max-width \$FZF_PREVIEW_COLUMNS --max-height \$FZF_PREVIEW_LINES \
                                  -f {} || ${bat} --style=plain--color=always {}"

      ${ueberzugpp} cmd -s "$SOCKET" -a exit
      '';

      "scripts/mdview" = script ''
      #!/usr/bin/env bash
      # mdview — render a Markdown file GitHub-README style in a minimal app window.
      # Usage: mdview FILE.md     |     cat FILE.md | mdview
      set -euo pipefail

      browser=${chromium}

      if [[ $# -ge 1 && $1 != - ]]; then
          [[ -r $1 ]] || { echo "mdview: cannot read '$1'" >&2; exit 1; }
          src=$(realpath -- "$1")
          title=$(basename -- "$src")
          basedir=$(dirname -- "$src")
          b64=$(base64 -w0 < "$src")
      else
          title="stdin"
          basedir=$PWD
          b64=$(base64 -w0)
      fi

      assets="''${XDG_DATA_HOME:-$HOME/.local/share}/mdview"
      for f in github-markdown.min.css marked.min.js highlight.min.js hljs-github.min.css hljs-github-dark.min.css; do
          [[ -r $assets/$f ]] || { echo "mdview: missing $assets/$f — run mdview-setup first" >&2; exit 1; }
      done

      outdir="''${XDG_RUNTIME_DIR:-/tmp}/mdview"
      mkdir -p "$outdir"
      out=$(mktemp "$outdir/XXXXXX.html")

      html_escape() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g'; }
      title_esc=$(printf '%s' "$title" | html_escape)
      base_esc=$(printf '%s/' "$basedir" | html_escape)
      a=file://$(printf '%s' "$assets" | html_escape)

      cat > "$out" <<EOF
      <!doctype html>
      <html>
      <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>$title_esc</title>
      <base href="file://$base_esc">
      <link rel="stylesheet" href="$a/github-markdown.min.css">
      <link rel="stylesheet" media="(prefers-color-scheme: light)" href="$a/hljs-github.min.css">
      <link rel="stylesheet" media="(prefers-color-scheme: dark)" href="$a/hljs-github-dark.min.css">
      <style>
        body { margin: 0; background: #ffffff; }
        @media (prefers-color-scheme: dark) { body { background: #0d1117; } }
        .markdown-body { box-sizing: border-box; max-width: 980px; margin: 0 auto; padding: 45px; }
        @media (max-width: 767px) { .markdown-body { padding: 15px; } }
        .markdown-body pre code.hljs { padding: 0; background: transparent; }
      </style>
      </head>
      <body>
      <article class="markdown-body" id="content"></article>
      <script src="$a/marked.min.js"></script>
      <script src="$a/highlight.min.js"></script>
      <script>
        const b64 = "$b64";
        const bytes = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
        const md = new TextDecoder("utf-8").decode(bytes);
        marked.use({ gfm: true });
        document.getElementById("content").innerHTML = marked.parse(md);
        hljs.highlightAll();
        // Open external links in the default browser instead of the app window
        for (const a of document.querySelectorAll('a[href^="http"]')) a.target = "_blank";
      </script>
      </body>
      </html>
      EOF

      # Dedicated profile so the app window is independent of any running browser session.
      profile="''${XDG_CACHE_HOME:-$HOME/.cache}/mdview-profile"
      setsid -f "$browser" \
          --user-data-dir="$profile" \
          --no-first-run --no-default-browser-check \
          --allow-file-access-from-files \
          --window-size=1000,900 \
          --app="file://$out" >/dev/null 2>&1
      '';

      "scripts/mdview-setup" = script ''
      #!/usr/bin/env bash
      # mdview-setup — download the CSS/JS that mdview uses into ~/.local/share/mdview
      set -euo pipefail

      dest="''${XDG_DATA_HOME:-$HOME/.local/share}/mdview"
      mkdir -p "$dest"

      files=(
          "github-markdown.min.css|https://cdn.jsdelivr.net/npm/github-markdown-css@5.5.1/github-markdown.min.css"
          "marked.min.js|https://cdn.jsdelivr.net/npm/marked@12.0.2/marked.min.js"
          "highlight.min.js|https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/highlight.min.js"
          "hljs-github.min.css|https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/styles/github.min.css"
          "hljs-github-dark.min.css|https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/styles/github-dark.min.css"
      )

      for entry in "''${files[@]}"; do
          name=''${entry%%|*}
          url=''${entry#*|}
          printf 'fetching %s\n' "$name"
          ${curl} -fsSL --retry 2 -o "$dest/$name.tmp" "$url"
          mv -f "$dest/$name.tmp" "$dest/$name"
      done

      echo "saved to $dest"
      '';

      "scripts/niri-fullscreen-mode" = script ''
      #!/bin/sh
      # niri-fullscreen-mode on|off|toggle|status — modo "tela cheia" do niri: sem gaps,
      # sem barra, sem bordas e sem opacidade nas janelas inativas.
      # O estado é só a existência do link ~/.config/niri/fullscreen.kdl, que aponta
      # para fullscreen-mode.kdl (incluído por último no config.kdl).

      link="$HOME/.config/niri/fullscreen.kdl"

      if [ -e "$link" ]; then current=on; else current=off; fi

      mode="''${1:-toggle}"
      case "$mode" in
        on|off) ;;
        toggle)
          if [ "$current" = on ]; then mode=off; else mode=on; fi ;;
        status)
          echo "$current"; exit 0 ;;
        *) echo "uso: niri-fullscreen-mode on|off|toggle|status" >&2; exit 1 ;;
      esac

      if [ "$mode" = on ]; then
        ln -sf "$HOME/.config/niri/fullscreen-mode.kdl" "$link"
        "$HOME/.config/niri/bar.sh" hide
      else
        rm -f "$link"
        "$HOME/.config/niri/bar.sh" show
      fi

      ${niri} msg action load-config-file >/dev/null 2>&1
      "$HOME/scripts/tmux-clock" "$mode"
      exit 0
      '';

      "scripts/niri-pair-resize" = script ''
      #!${python}
      # niri-pair-resize +N|-N — muda a largura da coluna focada em N% da tela e dá o
      # resto para a coluna vizinha (a da direita, ou a da esquerda se a focada for a
      # última), assim as duas sempre ocupam a tela inteira juntas.
      # Assume gaps 0 e sem bordas (modo tela cheia), onde proporção = largura / tela.
      import json
      import subprocess
      import sys


      def niri(*args):
          return subprocess.run(["${niri}", "msg", *args], capture_output=True, text=True, check=True).stdout


      step = int(sys.argv[1]) if len(sys.argv) > 1 else 5

      windows = json.loads(niri("-j", "windows"))
      focused = next((w for w in windows if w["is_focused"]), None)
      if focused is None or focused["is_floating"]:
          sys.exit(0)

      screen_w = json.loads(niri("-j", "focused-output"))["logical"]["width"]
      ws = focused["workspace_id"]
      col = focused["layout"]["pos_in_scrolling_layout"][0]

      # uma janela por coluna basta: set-window-width muda a coluna inteira
      columns = {}
      for w in windows:
          if w["workspace_id"] == ws and not w["is_floating"]:
              columns.setdefault(w["layout"]["pos_in_scrolling_layout"][0], w)

      neighbour = columns.get(col + 1) or columns.get(col - 1)

      width = round(focused["layout"]["tile_size"][0] / screen_w * 100) + step
      width = max(10, min(90, width))

      niri("action", "set-window-width", "--id", str(focused["id"]), f"{width}%")
      if neighbour is not None:
          niri("action", "set-window-width", "--id", str(neighbour["id"]), f"{100 - width}%")
      '';

      "scripts/themeset" = script ''
      #!/bin/sh
      # themeset dark|light|toggle|status — troca o tema Solarized do shell, nvim, Xresources,
      # alacritty, quickshell, waybar, niri, fuzzel, tmux, mpv, qimgv, Mousepad, ícones, LibreWolf, GTK e Qt.

      current=$(cat "$HOME/.config/nvim/theme" 2>/dev/null)

      theme="$1"
      case "$theme" in
        dark|light) ;;
        toggle)
          if [ "$current" = dark ]; then theme=light; else theme=dark; fi ;;
        status)
          echo "''${current:-dark}"; exit 0 ;;
        *) echo "uso: themeset dark|light|toggle|status" >&2; exit 1 ;;
      esac

      ln -sf "$HOME/.colors.$theme.sh" "$HOME/.colors.sh"
      echo "$theme" > "$HOME/.config/nvim/theme"
      ln -sf "$HOME/.Xresources.$theme" "$HOME/.Xresources"
      ln -sf "$HOME/.config/alacritty/solarized-$theme.toml" "$HOME/.config/alacritty/solarized.toml"
      ln -sf "$HOME/.config/waybar/solarized-$theme.css" "$HOME/.config/waybar/solarized.css"
      ln -sf "$HOME/.config/niri/solarized-$theme.kdl" "$HOME/.config/niri/theme.kdl"
      ln -sf "$HOME/.config/fuzzel/solarized-$theme.ini" "$HOME/.config/fuzzel/theme.ini"
      ln -sf "$HOME/.config/tmux/solarized-$theme.conf" "$HOME/.config/tmux/theme.conf"
      ln -sf "$HOME/.config/kde/solarized-$theme.colors" "$HOME/.config/kdeglobals"
      ln -sf "$HOME/.config/mpv/solarized-$theme.conf" "$HOME/.config/mpv/theme.conf"
      ln -sf "$HOME/.config/qimgv/solarized-$theme.conf" "$HOME/.config/qimgv/theme.conf"

      # preferência claro/escuro do sistema (GTK, portal e páginas web)
      ${dconf} write /org/gnome/desktop/interface/color-scheme "'prefer-$theme'"
      # cores Solarized nos apps GTK3 e Qt
      ${dconf} write /org/gnome/desktop/interface/gtk-theme "'solarized-$theme'"
      # ícones Qogir e as cores de sintaxe do Mousepad
      if [ "$theme" = dark ]; then icons=Qogir-Dark; else icons=Qogir-Light; fi
      ${dconf} write /org/gnome/desktop/interface/icon-theme "'$icons'"
      ${dconf} write /org/xfce/mousepad/preferences/view/color-scheme "'solarized-$theme'"

      # Xresources dos apps X11 já abertos
      [ -n "$DISPLAY" ] && ${xrdb} -merge "$HOME/.Xresources" >/dev/null 2>&1

      # nvims abertos trocam o colorscheme junto com o background
      for sock in "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*; do
        [ -S "$sock" ] && timeout 2 nvim --server "$sock" --remote-expr "execute('set background=$theme')" >/dev/null 2>&1
      done

      # o quickshell troca de cores por IPC, o waybar recarrega o estilo com SIGUSR2,
      # os zsh abertos recarregam as cores e o prompt no TRAPUSR1 do .zshrc e o niri
      # relê a config
      ${qs} ipc call theme set "$theme" >/dev/null 2>&1
      pkill -USR2 -x '\.?waybar(-wrapped)?'
      pkill -RTMIN+8 -x '\.?waybar(-wrapped)?'  # atualiza o módulo custom/theme
      pkill -USR1 -x zsh
      ${niri} msg action load-config-file >/dev/null 2>&1
      ${tmux} source-file "$HOME/.config/tmux/theme.conf" >/dev/null 2>&1

      # tema do próprio LibreWolf: só troca com ele fechado. Fica no fim para o resto
      # não esperar. As janelas são fechadas pelo niri, como pelo usuário, então ele
      # ainda pode avisar sobre uma página ou não fechar; nada é morto à força.
      # Sem terminal (clique na barra) a pergunta vai pelo fuzzel. Não é reaberto.
      librewolf_running() { pgrep -u "$(id -u)" -x '\.?librewolf(-wrap|-wrapped|-bin)?' >/dev/null; }
      if librewolf_running; then
        msg="LibreWolf is running and must be closed to switch its theme."
        if [ -t 0 ]; then
          printf '%s Close it? [y/N] ' "$msg"
          read -r answer
        else
          answer=$(printf 'No\nYes\n' | ${fuzzel} --dmenu --lines 2 --width 60 --mesg "$msg" --prompt "Close it? ")
        fi
        case "$answer" in
          [Yy]|[Yy]es)
            for id in $(${niri} msg -j windows | ${jq} -r '.[] | select((.app_id // "") | test("librewolf"; "i")) | .id'); do
              ${niri} msg action close-window --id "$id"
            done
            # 30 s para responder a um aviso; antes de sair, ele regravaria o prefs.js
            i=0
            while librewolf_running && [ "$i" -lt 150 ]; do sleep 0.2; i=$((i + 1)); done ;;
        esac
      fi
      if [ -x "$HOME/.config/librewolf/set-theme.sh" ]; then
        "$HOME/.config/librewolf/set-theme.sh" "$theme"
        if librewolf_running; then
          echo "themeset: LibreWolf is still open; its theme was not switched" >&2
          [ -t 2 ] || ${notifySend} themeset "LibreWolf is still open; its theme was not switched"
        fi
      fi
      exit 0
      '';

      "scripts/tmux-clock" = script ''
      #!/usr/bin/env bash
      # tmux-clock on|off|toggle — mostra/esconde a data e hora na barra do tmux.
      # Sem estado: olha se o segmento do relógio (#{T:@clock}, definido no .tmux.conf)
      # está no status-right do servidor que está rodando e adiciona ou remove.

      segment='#{T:@clock}'

      current=$(${tmux} show -gv status-right 2>/dev/null) || exit 0  # tmux não está rodando

      if [[ $current == *"$segment"* ]]; then state=on; else state=off; fi

      mode="''${1:-toggle}"
      case "$mode" in
        on|off) ;;
        toggle)
          if [[ $state == on ]]; then mode=off; else mode=on; fi ;;
        *) echo "uso: tmux-clock on|off|toggle" >&2; exit 1 ;;
      esac

      [[ $mode == "$state" ]] && exit 0

      if [[ $mode == on ]]; then
        ${tmux} set -ag status-right "$segment"
      else
        ${tmux} set -g status-right "''${current//"$segment"/}"
      fi
      '';

      "scripts/wmenu.sh" = script ''
      #!/bin/sh
      source ~/.colors.sh
      ${wmenu} -f 'JetBrains Mono NFM Regular 12' -N $background -n $foreground -M $background -m $foreground -S $color1 -s $color0 $@
      '';
    };
  };
}
