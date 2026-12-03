{ config, pkgs, lib, ... }:

{
  config = lib.mkIf config.common.isNixOS {
    home.packages = with pkgs; [
      jetbrains.idea-oss
      docker-compose
      perf
    ];
  };
}
