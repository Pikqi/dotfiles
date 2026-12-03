{
  inputs,
  flakeRoot,
  config,
  pkgs,
  ...
}:
{
  programs.noctalia = {
    enable = true;
    package = if config.common.isNixOS then pkgs.noctalia else null;
    settings = flakeRoot + "/noctalia-config.toml";
  };
}
