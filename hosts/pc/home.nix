{ lib, ... }:

{
  imports = [
    ../../modules/home-manager/common.nix
    ../../modules/home-manager/noctalia.nix
  ];

  common.isNixOS = false;
  home.username = lib.mkDefault "anon";
  home.homeDirectory = lib.mkDefault "/home/anon";
}
