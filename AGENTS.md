# AGENTS.md

NixOS + Home Manager flake for two machines: `hayek` (laptop) and `mises` (desktop). It follows the **dendritic** pattern, and every change you make must keep it dendritic.

## Dendritic pattern

`flake.nix` hands the whole of `modules/` to flake-parts through import-tree. Therefore:

- **Every `.nix` file under `modules/` is a flake-parts module.** It is loaded automatically; creating the file is all the registration it needs, and `flake.nix` changes only to add an input.
- **A file is organised by feature**, under `modules/features/<feature>/`. One feature holds its NixOS side, its Home Manager side and its assets together.
- **A module is shared by name**: it is published as `flake.nixosModules.<name>` or `flake.homeModules.<name>`, and consumed as `self.nixosModules.<name>` or `self.homeModules.<name>`. Names, not file paths, connect features.
- **Files that publish the same name are merged.** Split a large feature into several files that each add to it (see `features/niri/`).
- **Flake values come from the outer arguments** (`{self, inputs, ...}:`); `config`, `lib` and `pkgs` come from the inner module's arguments.

The one exception is a plain (non flake-parts) module, such as generated hardware config: prefix its filename with `_` so import-tree skips it, and import it by path (see `hosts/hayek/hardware.nix`).

### Shape of a feature

A feature with a Home Manager side publishes a NixOS wrapper under the same name, so that hosts only ever list NixOS modules:

```nix
{self, ...}: {
  flake.nixosModules.foo = {
    home-manager.users.gabe.imports = [self.homeModules.foo];
  };

  flake.homeModules.foo = {pkgs, ...}: {
    programs.foo.enable = true;
  };
}
```

A feature with only system settings publishes just `flake.nixosModules.foo`.

### Hosts and base

- A feature is active on a host once its name is in the `imports` list in `modules/hosts/<host>/system.nix`. Add it to each host that should have it.
- `modules/hosts/` holds only what belongs to one machine: the feature list, hardware and VM settings. Behaviour goes in a feature.
- When machines differ, publish a shared `foo` plus `fooLaptop` and `fooDesktop` that import it, with options for the differences (see `features/waybar/`).
- `modules/system/` is the base both hosts share, gathered by `flake.nixosModules.system`.

## Git

Agents only stage changes (`git add`). Commit, create a branch or work on a separate branch only when the user asks for it. After finishing a task, you may ask whether the user wants you to commit it.

## Testing

**Do not build to check your changes** (`nixos-rebuild build`, `nix build`, `nix-build`). The user runs `nixos-rebuild switch` anyway, so a build of yours would be a second one. The user always builds and reports any errors back; say that your change has not been built.

**Run `git add` on your changes before handing over.** The flake sees only files tracked by git, so import-tree silently skips a new file (module or asset) until it is added: a build can succeed without your change in it.

```bash
git add <files you changed>
```

Applying a configuration (`nixos-rebuild switch`) changes the running machine: leave it to the user.
