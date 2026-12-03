{ pkgs, lib, ... }:

{
  imports = [
    ../../modules/home-manager/common.nix
		../../modules/home-manager/noctalia.nix
  ];

  home.username = lib.mkDefault "anon";
  home.homeDirectory = lib.mkDefault "/home/anon";

  # Bridge Nix packages to the host's user-space drivers and XDG dirs.
  # Enables targets.genericLinux.gpu, which puts Mesa/libglvnd in
  # /run/opengl-driver. After switching, run the printed
  # `sudo .../non-nixos-gpu-setup` command once.
  targets.genericLinux.enable = true;

  # Fedora Asahi: use native (dnf) packages instead of Nix builds where possible.
  common.isNixOS = false;

  # The nixpkgs build of alacritty refuses to start without nixGL,
  # so this host uses the system (dnf) package instead.
  common.alacritty.enable = false;
  # Use Fedora's swaylock and PAM stack for password authentication.
  programs.swaylock.package = null;

  niri.overrides = ''
    output "eDP-1" {
        scale 1.8
    }
  '';
}
