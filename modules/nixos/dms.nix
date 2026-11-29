{ inputs, lib, pkgs, ... }:
let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  # uwsm isn't enabled, so hide the broken "Hyprland (uwsm-managed)" session from the greeter.
  # Wrapping (not overrideAttrs) avoids recompiling Hyprland; `override` keeps the NixOS module's overrides working.
  hideUwsmSession = hyprland: pkgs.symlinkJoin {
    inherit (hyprland) name version meta;
    paths = [ hyprland ];
    postBuild = "rm $out/share/wayland-sessions/hyprland-uwsm.desktop";
    passthru = hyprland.passthru // {
      inherit (hyprland) man dev;
      providedSessions = [ "hyprland" ];
      override = lib.mirrorFunctionArgs hyprland.override (args: hideUwsmSession (hyprland.override args));
    };
  };
in
{
  imports = [
    inputs.dms.nixosModules.dank-material-shell
    inputs.dms-greeter.nixosModules.default
  ];

  # Settings stay GUI-managed in ~/.config/dms; Hyprland config is owned by `dms setup`.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    # DMS 2.1 needs Go 1.27.3+, so it builds against nixpkgs-unstable; keep Qt consistent with it.
    package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.dms-shell;
    quickshell.package = unstable.quickshell;
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = hideUwsmSession pkgs.hyprland;
  };

  programs.dms-greeter = {
    enable = true;
    compositor.name = "hyprland";
    # Mirror DP-2 onto DP-1 so the greeter isn't split across the seam.
    compositor.customConfig = ''
      hl.monitor({ output = "DP-1", mode = "2560x1440@164.958", position = "0x0", scale = 1 })
      hl.monitor({ output = "DP-2", mode = "2560x1440@179.95", position = "0x0", scale = 1, mirror = "DP-1" })
      hl.config({ misc = { disable_hyprland_logo = true, disable_splash_rendering = true } })
    '';
    configHome = "/home/kida";
    quickshell.package = unstable.quickshell;
  };

  # DMS keeps qtengine's config pointed at its generated color scheme and icon theme.
  # qt.enable puts the plugin on QT_PLUGIN_PATH; qtengine is Qt6-only.
  qt.enable = true;
  environment.sessionVariables.QT_QPA_PLATFORMTHEME = "qtengine";

  environment.systemPackages = [
    pkgs.qtengine
    # DMS's Default Apps tab picks the terminal through xdg-terminal-exec.
    pkgs.xdg-terminal-exec
  ];
}
