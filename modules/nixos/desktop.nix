{ pkgs, ... }:
{
  # Needed by GTK applications.
  programs.dconf.enable = true;

  environment.sessionVariables = {
    # Hint Electron applications to use Wayland.
    NIXOS_OZONE_WL = "1";
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # System-wide fonts used by the shell and applications.
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    noto-fonts
    noto-fonts-color-emoji
  ];
}
