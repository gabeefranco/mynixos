{...}: {
  flake.nixosModules.time = {
    time.timeZone = "America/Sao_Paulo";
  };
}
