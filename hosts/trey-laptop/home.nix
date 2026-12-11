{ pkgs, lib, ... }:
{
  imports = [ ./obsidian.nix ];

  home.stateVersion = "26.05";

  systemd.user.startServices = true;

  xdg.userDirs.createDirectories = true;
  xdg.userDirs.enable = true;

  home.sessionVariables = { NPM_CONFIG_PREFIX = "$HOME/.npm-global"; };

  home.sessionPath = [ "$HOME/.npm-global/bin" ];

  services.ssh-agent.enable = true;

  # --- User CLI tooling (most dev tooling is installed system-wide) ---
  home.packages = with pkgs; [
    yazi
    fastfetch
    ouch
    nixd # used by the VSCodium nix.serverPath setting

    # --- Desktop utilities ---
    wl-clipboard
    grim
    slurp
    brightnessctl
    playerctl
    pavucontrol
    libnotify
    hyprsysteminfo
    mission-center

    # Hyprland falls back to its bundled example config when ~/.config/hypr
    # has none, and that config only knows kitty (SUPER+Q runs `kitty`).
    # kitty isn't installed, so this makes that fallback open ghostty instead.
    (pkgs.writeShellScriptBin "kitty" ''exec ${lib.getExe pkgs.ghostty} "$@"'')
  ];

  # eza / bat / fzf managed as programs. eza and fzf fall back to the
  # terminal's ANSI palette, which already tracks Ghostty's theme.
  programs.bat.enable = true;
  programs.eza.enable = true;
  programs.fzf.enable = true;

  programs.bash.shellAliases = {
    ll = "eza -lah --git";
    ls = "eza";
    cat = "bat --plain";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    stdlib = ''
      # https://github.com/direnv/direnv/wiki/Customizing-cache-location
      declare -A direnv_layout_dirs
      direnv_layout_dir() {
          local hash path
          echo "''${direnv_layout_dirs[$PWD]:=$(
              hash="$(sha1sum - <<< "$PWD" | head -c40)"
              path="''${PWD//[^a-zA-Z0-9]/-}"
              echo "''${XDG_RUNTIME_DIR}/direnv/layouts/''${hash}''${path}"
          )}"
      }
    '';
  };
}
