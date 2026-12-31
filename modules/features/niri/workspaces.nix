{inputs, ...}: {
  flake.homeModules.niri = {config, lib, ...}: {
    programs.niri.config = lib.mkOrder 700 (with inputs.niri.lib.kdl; [
      # Workspaces (mango tags): fixed, named workspaces 1-9 that always exist,
      # even when empty, and keep their order. Opening a window on "5" while
      # only "1" is used gives you exactly workspaces 1 and 5 with windows.
      (leaf "workspace" "1")
      (leaf "workspace" "2")
      (leaf "workspace" "3")
      (leaf "workspace" "4")
      (leaf "workspace" "5")
      (leaf "workspace" "6")
      (leaf "workspace" "7")
      (leaf "workspace" "8")
      (leaf "workspace" "9")
    ]);
  };
}
