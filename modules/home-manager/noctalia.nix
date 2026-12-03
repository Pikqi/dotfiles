{ inputs, flakeRoot, ... }:
{
  programs.noctalia = {
    enable = true;
    settings = flakeRoot + "/noctalia-config.toml";
  };
}
