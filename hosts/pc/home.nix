{ lib, ... }:

{
  imports = [
    ../../modules/home-manager/common.nix
    ../../modules/home-manager/noctalia.nix
  ];

  common.isNixOS = false;
  home.username = lib.mkDefault "anon";
  home.homeDirectory = lib.mkDefault "/home/anon";

  # Use Arch's swaylock and PAM stack for password authentication.
  # The Nix build hardcodes /run/wrappers/bin/unix_chkpwd (a NixOS-ism),
  # so it cannot verify the password on non-NixOS hosts.
  programs.swaylock.package = null;
}
