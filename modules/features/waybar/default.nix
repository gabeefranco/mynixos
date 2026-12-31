{...}: {
  # shared by waybarDesktop and waybarLaptop
  flake.homeModules.waybar = {config, lib, pkgs, ...}:
  let
    waybar = lib.getExe config.programs.waybar.package;
    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
    pavucontrol = lib.getExe pkgs.pavucontrol;
  in {
    options.waybar.theme = lib.mkOption {
      type = lib.types.enum ["dark" "light"];
      default = config.theme.variant or "dark";
      description = "Solarized variant applied on each activation; themeset can switch it until the next one.";
    };

    options.waybar.bluetooth = lib.mkEnableOption "the bluetooth module in the bar";

    config = {
      programs.waybar = {
        enable = true;
        # niri/workspaces only gained hide-empty after 0.16.0; drop this once nixpkgs has it
        package = pkgs.waybar.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./niri-hide-empty.patch ];
        });
        settings.mainBar = {
          layer = "top";
          position = "top";
          height = 26;
          spacing = 0;
          reload_style_on_change = true;

          modules-left = [ "niri/workspaces" "clock" "mpris" ];
          modules-center = [ ];
          modules-right =
            [ "cpu" "memory" "network" ]
            ++ lib.optional config.waybar.bluetooth "bluetooth"
            ++ [ "wireplumber" "battery" "custom/theme" "tray" ];

          # ---------- Workspaces (niri) ----------
          # workspaces nomeados "1".."9" definidos no config.kdl do niri
          "niri/workspaces" = {
            format = "{value}";
            hide-empty = true;  # mostra só workspaces ocupados + o ativo
            sort-by-name = true;
          };

          # ---------- Relógio ----------
          clock = {
            interval = 1;
            format = "{:%H:%M:%S // %Y.%m.%d}";
            tooltip-format = "<tt><small>{calendar}</small></tt>";
            calendar = {
              mode = "month";
              on-scroll = 1;
              format = {
                months = "<span color='#2aa198'><b>{}</b></span>";
                weekdays = "<span color='#b58900'><b>{}</b></span>";
                today = "<span color='#dc322f'><b><u>{}</u></b></span>";
              };
            };
          };

          # ---------- Player de mídia (MPRIS) ----------
          mpris = {
            format = "{status_icon} {dynamic}";
            format-stopped = "";
            dynamic-order = [ "artist" "title" ];
            dynamic-separator = " - ";
            artist-len = 20;
            title-len = 30;
            status-icons = {
              playing = "";
              paused = "";
            };
            tooltip-format = "{player} ({status})\n{artist} - {title}\n{album}";
          };

          # ---------- CPU ----------
          cpu = {
            interval = 2;
            format = " {usage}%";
            states = {
              warning = 70;
              critical = 90;
            };
          };

          # ---------- Memória RAM (usado / total em GiB) ----------
          memory = {
            interval = 2;
            format = "󰍛 {used:0.1f}G/{total:0.1f}G";
            tooltip-format = "RAM: {used:0.1f} GiB de {total:0.1f} GiB ({percentage}%)\nDisponível: {avail:0.1f} GiB\nSwap: {swapUsed:0.1f}/{swapTotal:0.1f} GiB";
            states = {
              warning = 70;
              critical = 90;
            };
          };

          # ---------- Rede ----------
          network = {
            interval = 5;
            format-wifi = " {essid}";
            format-ethernet = "󰈀 {ipaddr}";
            format-disconnected = "";
            format-disabled = "";
            tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ifname}: {ipaddr}\n↓ {bandwidthDownBytes}  ↑ {bandwidthUpBytes}";
            tooltip-format-ethernet = "{ifname}: {ipaddr}\n↓ {bandwidthDownBytes}  ↑ {bandwidthUpBytes}";
            tooltip-format-disconnected = "Desconectado";
          };

          # ---------- Bluetooth (ícone + nº de dispositivos conectados) ----------
          bluetooth = {
            format = "";
            format-off = "";
            format-disabled = "";
            format-connected = " {num_connections}";
            tooltip-format = "{controller_alias}\t{controller_address}";
            tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{device_enumerate}";
            tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
          };

          # ---------- Volume (WirePlumber) ----------
          wireplumber = {
            format = "{icon} {volume}%";
            format-muted = "󰖁 {volume}%";
            format-icons = [ "" "" "" ];
            scroll-step = 5;
            on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
            on-click-right = "${pavucontrol}";
            tooltip-format = "{node_name}";
          };

          # ---------- Bateria ----------
          battery = {
            interval = 30;
            states = {
              warning = 30;
              critical = 15;
            };
            format = "{icon} {capacity}%";
            format-charging = " {capacity}%";
            format-plugged = " {capacity}%";
            format-icons = [ "" "" "" "" "" ];
            tooltip-format = "{timeTo}";
          };

          # ---------- Alternar tema (themeset toggle) ----------
          "custom/theme" = {
            exec = "t=$($HOME/scripts/themeset status); echo \"{\\\"alt\\\":\\\"$t\\\",\\\"tooltip\\\":\\\"Tema $t — clique para alternar\\\"}\"";
            return-type = "json";
            format = "{icon}";
            format-icons = {
              dark = "";
              light = "";
            };
            signal = 8;
            on-click = "$HOME/scripts/themeset toggle";
          };

          # ---------- Bandeja do sistema ----------
          tray = {
            icon-size = 16;
            spacing = 10;
          };
        };
        style = ./style.css;
      };

      xdg.configFile = {
        "waybar/solarized-dark.css".source = ./solarized-dark.css;
        "waybar/solarized-light.css".source = ./solarized-light.css;
        # used by niri's autostart and niri-fullscreen-mode
        "waybar/start.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            pkill -x '\.?waybar(-wrapped)?'
            ${waybar}
          '';
        };
      };

      # a plain symlink, not a home.file, so themeset can replace it
      home.activation.waybarTheme = lib.hm.dag.entryAfter ["linkGeneration"] ''
        run ln -sfn "${config.xdg.configHome}/waybar/solarized-${config.waybar.theme}.css" "${config.xdg.configHome}/waybar/solarized.css"
      '';
    };
  };
}
