{ pkgs, lib, ... }:
{
  boot.plymouth = {
    enable = true;
    theme = "catppuccin-mocha";
    themePackages = [ (pkgs.catppuccin-plymouth.override { variant = "mocha"; }) ];
  };

  # Silent boot so kernel/systemd text doesn't cover the splash.
  boot.consoleLogLevel = 3;
  # nixos-unstable removed scripted stage 1 and this option with it; setting it
  # there fails the build.
  boot.initrd.verbose = lib.mkIf (lib.versionOlder lib.trivial.release "26.11") false;
  boot.kernelParams = [
    "quiet"
    "splash"
    "udev.log_level=3"
    "systemd.show_status=auto"
  ];
}
