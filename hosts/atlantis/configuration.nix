{ pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./usb-wakeup.nix

    ../../modules/desktop/session.nix
    ../../modules/desktop/dms.nix
    ../../modules/desktop/plymouth.nix
    ../../modules/desktop/dfiles.nix

    ../../modules/hardware/nvidia.nix
    ../../modules/hardware/audio.nix
    ../../modules/hardware/bluetooth.nix

    ../../modules/services/tailscale.nix
    ../../modules/services/immich.nix
    ../../modules/services/rex.nix
    ../../modules/services/mullvad.nix

    ../../modules/apps/steam.nix
    ../../modules/apps/obs.nix
    ../../modules/apps/nix-ld.nix
    ../../modules/apps/ghostty.nix
    ../../modules/apps/codium.nix
    ../../modules/apps/zed.nix
    ../../modules/apps/firefox.nix
    ../../modules/apps/helium.nix
    ../../modules/apps/spotify.nix
    ../../modules/apps/obsidian.nix
    ../../modules/apps/godot.nix
    ../../modules/apps/gleam.nix
    ../../modules/apps/velocidrone.nix

    ../../modules/ai/claude-code.nix
    ../../modules/ai/pi.nix
    ../../modules/ai/crush.nix
    ../../modules/ai/castor.nix
    ../../modules/ai/opencode.nix
    ../../modules/ai/ori.nix
    ../../modules/ai/herdr.nix
    ../../modules/ai/entire.nix
  ];

  # Personal Home Manager config for this machine.
  home-manager.users.${username}.imports = [ ./home.nix ];

  # Greeter: mirror DP-2 onto DP-1 so it isn't split across the seam.
  programs.dms-greeter.compositor.customConfig = ''
    hl.monitor({ output = "DP-1", mode = "2560x1440@164.958", position = "0x0", scale = 1 })
    hl.monitor({ output = "DP-2", mode = "2560x1440@179.95", position = "0x0", scale = 1, mirror = "DP-1" })
    hl.config({ misc = { disable_hyprland_logo = true, disable_splash_rendering = true } })
  '';

  # Bootloader (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;

  # 7.2+ needed for the Steam Frame wireless dongle (rtw89_8852cu)
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.extraModprobeConfig = "options cfg80211 ieee80211_regdom=US";

  # Identity
  networking.hostName = "atlantis";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;

  # Locale
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # Console keymap
  console.keyMap = "us";

  # User
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" ];
    shell = pkgs.bash;
  };

  # Allow unfree (vscodium, etc.)
  nixpkgs.config.allowUnfree = true;

  # Minimal base system packages — most user tooling lives in modules/
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    just

    ffmpeg
    darktable
  ];

  # Enable flakes + new nix command
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Auto-optimize the store
  nix.settings.auto-optimise-store = true;

  # Don't change this lightly — see release notes
  system.stateVersion = "25.11";

}
