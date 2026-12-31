# mynixos

My personal NixOS configuration, for my own two machines. It's written around my habits and hardware, so it isn't meant to be installed as is. Feel free to read it or borrow pieces.

## Hosts

| Host    | Machine | Specific bits |
|---------|---------|---------------|
| `hayek` | Laptop  | ABNT2 keyboard, Bluetooth, battery and brightness controls, full-width columns by default |
| `mises` | Desktop | US international keyboard, OpenRGB synced to the theme colors |

Both run NixOS 26.05 with Home Manager for the `gabe` user.

## Layout

The flake uses [flake-parts](https://github.com/hercules-ci/flake-parts) with [import-tree](https://github.com/vic/import-tree), so every `.nix` file under `modules/` is picked up automatically.

```
modules/
├── features/   one folder per feature (NixOS and/or Home Manager modules)
├── hosts/      per machine: feature list, hardware, VM settings
└── system/     base shared by both: user, network, audio, login manager, Nix
```

A host is mostly a list of features to import, in `modules/hosts/<host>/system.nix`.

## Features

### Desktop

- **[niri](https://github.com/YaLTeR/niri)**, configured from Nix through [niri-flake](https://github.com/sodiboo/niri-flake): scrolling columns, nine named workspaces, vim-style keys, blur and slightly transparent windows.
- **Fullscreen mode** (`Ctrl+Mod+F`): hides the bar, gaps and borders, makes windows opaque, moves the clock into tmux, and makes resizing adjust two columns together so they keep filling the screen.
- **Quickshell bar** written in QML, with popouts for audio, media, network, Bluetooth, brightness, battery, system stats, notifications, KDE Connect and power.
- **Waybar** is also configured as an alternative (`niri.bar = "waybar"`).
- **fuzzel** as the launcher, **ly** as the login manager.

### Theming

Solarized everywhere, dark or light. The default comes from `theme.variant`, and `themeset` switches it at runtime, without a rebuild:

```bash
themeset toggle
```

It covers niri, both bars, Alacritty, tmux, Neovim, fuzzel, zsh, Xresources, GTK, Qt/KDE and LibreWolf (which picks it up on its next launch).

### Terminal and development

- **zsh** with autosuggestions, syntax highlighting, a custom prompt, zoxide and fzf.
- **tmux** with a `C-a` prefix, session restore (resurrect and continuum) and seamless navigation with Neovim.
- **Neovim** through [nixvim](https://github.com/nix-community/nixvim): Telescope, Harpoon, nvim-tree, Treesitter, completion, and LSP for Lua, Python, TypeScript, Tailwind, Astro, Java and C/C++. Language servers come from nixpkgs, not Mason.
- Global JDK 21 (with Maven and Gradle), Node.js 24 and Go, with **devenv** for per-project toolchains.

### Apps and services

- LibreWolf with vertical tabs and Bitwarden, plus Chrome.
- Tailscale, Syncthing, KDE Connect and LocalSend.
- Claude Desktop (third-party [packaging](https://github.com/aaddrick/claude-desktop-debian)) and Claude Code.
- A LaTeX setup, Okular, pcmanfm, Spotify, scrcpy and other everyday tools.

## Main keybindings

| Keys | Action |
|------|--------|
| `Mod+Return` | Terminal |
| `Mod+Shift+Return` | Browser |
| `Mod+D` | Launcher |
| `Mod+E` | File manager |
| `Mod+W` | Close window |
| `Mod+H/J/K/L` | Move focus (add `Shift` to move the window) |
| `Mod+Alt+H/J/K/L` | Resize |
| `Mod+1`…`9` | Go to workspace (add `Shift` to move the column there) |
| `Mod+Space` | Overview |
| `Mod+F` | Fullscreen window |
| `Ctrl+Mod+F` | Fullscreen mode |
| `Print` / `Shift+Print` | Screenshot a region to file / clipboard |

The full list is in [`modules/features/niri/binds.nix`](modules/features/niri/binds.nix).

## Usage

Apply a configuration:

```bash
sudo nixos-rebuild switch --flake .#hayek
```

Try it in a VM first:

```bash
nixos-rebuild build-vm --flake .#hayek
```

```bash
./result/bin/run-hayek-vm
```

Replace `hayek` with `mises` for the desktop. New files need to be `git add`ed before the flake can see them.

## Notes to self

- `hardware.nix` on both hosts still has **placeholder filesystems** (`nixos` and `boot` labels). Replace them with the real layout before installing.
- The user is created with the initial password `password`. Change it right after the first boot.
- The **firewall is disabled**, and DNS is fixed to `1.1.1.1` and `8.8.8.8`.
- `sink-toggle.sh` (`Mod+S`) uses hardcoded PipeWire sink IDs, which may need adjusting.
- `mdview` needs `mdview-setup` run once to download its assets.
