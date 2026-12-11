# Work laptop (NixOS, Hyprland + DMS). This host is not built from this repo
# alone: a private wrapper flake on the laptop calls `lib.mkHost` for it and
# adds the machine's own modules (bootloader, hardware, users, work-only
# settings). Only what is safe to publish lives here.
{ username, ... }:
{
  imports = [
    ./greeter.nix
    ./xwayland-satellite.nix

    ../../modules/desktop/session.nix
    ../../modules/desktop/dms.nix
    ../../modules/desktop/plymouth.nix
    ../../modules/desktop/dfiles.nix

    ../../modules/services/rex-local.nix

    ../../modules/apps/ghostty.nix
    ../../modules/apps/zed.nix
    ../../modules/apps/helium.nix
    ../../modules/apps/spotify.nix
    ../../modules/apps/gleam.nix
  ];

  # The prompt is a mutable ~/.config/starship.toml; with none there, starship
  # shows its stock prompt.
  programs.starship.enable = true;

  # Personal Home Manager config for this machine.
  home-manager.users.${username}.imports = [ ./home.nix ];
}
