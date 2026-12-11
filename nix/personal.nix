{ config, linkFiles, ... }:
{
  home.file = linkFiles [
    {
      inherit (config.dotfiles) checkout;
      source = "personal";
      directory = config.home.homeDirectory;
    }
  ];
}
