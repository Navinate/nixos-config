{ inputs, pkgs, ... }:
let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.dfiles.nixosModules.dux-files ];
  # nixos-unstable ships its own, smaller programs.dux-files module, which
  # clashes with the flake's (duplicate option declarations). Use the flake's.
  # A no-op on nixos-26.05, which has no such module.
  disabledModules = [ "programs/dux-files.nix" ];

  # Preferences stay GUI-managed in ~/.config/dfiles; colors follow DMS.
  programs.dux-files = {
    enable = true;
    # Needs Go 1.27, so build it from its own unstable-following nixpkgs, like DMS; share DMS's quickshell.
    package = inputs.dfiles.packages.${pkgs.stdenv.hostPlatform.system}.default;
    quickshell.package = unstable.quickshell;
    systemd.enable = true;
    # The in-app portal toggle refuses to run on NixOS (XDG_DESKTOP_PORTAL_DIR is set), so it lives here.
    portal = {
      enable = true;
      preferred = true;
      desktop = "hyprland";
    };
  };

  # This /etc file shadows Hyprland's packaged hyprland-portals.conf, so restate its default.
  xdg.portal.config.hyprland.default = [ "hyprland" "gtk" ];

  # Devices sidebar (mount/eject/LUKS), plus trash on removable media and network shares.
  services.udisks2.enable = true;
  services.gvfs.enable = true;
}
