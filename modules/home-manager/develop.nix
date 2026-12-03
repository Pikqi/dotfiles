{
  config,
  pkgs,
  lib,
  ...
}:

{
  config = lib.mkIf config.common.isNixOS {
    home.packages = with pkgs; [
      jetbrains.idea
      docker-compose
      perf
    ];
  };
}
