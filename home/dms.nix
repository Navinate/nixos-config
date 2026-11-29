{ pkgs, ... }:
{
  # Themes DMS can pick from; the choice itself lives in DMS settings.
  home.packages = with pkgs; [
    adw-gtk3
    papirus-icon-theme
    bibata-cursors
  ];
}
