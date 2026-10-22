{ lib, ... }:

{
  imports = [
    ../../modules/home-manager/common.nix
  ];

  home.username = lib.mkDefault "anon";
  home.homeDirectory = lib.mkDefault "/home/anon";

  # The nixpkgs build of alacritty refuses to start without nixGL,
  # so this host uses the system (dnf) package instead.
  common.alacritty.enable = false;

  niri.overrides = ''
    output "eDP-1" {
        scale 1.8
    }
  '';
}
