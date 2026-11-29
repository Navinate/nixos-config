{ pkgs, config, ... }:
{
  # DMS/matugen writes this theme; optional so validation passes before it exists.
  programs.ghostty.settings.config-file = "?${config.xdg.configHome}/ghostty/themes/dankcolors";

  home.packages = [
    # Base theme DMS patches with its generated GTK colors.
    pkgs.adw-gtk3
    # Icon theme to pick in DMS settings; it forwards the choice to GTK and qtengine.
    pkgs.papirus-icon-theme
  ];
}
