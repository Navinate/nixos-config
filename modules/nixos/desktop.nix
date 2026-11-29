{ pkgs, ... }:
{
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    # Needed by GTK applications.
    dconf.enable = true;
  };

  # Polkit for elevation prompts.
  security.polkit.enable = true;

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
