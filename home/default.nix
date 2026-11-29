{ pkgs, inputs, ... }:
{
  imports = [
    ./dms.nix
    ./theme.nix
    ./ghostty.nix
    ./codium.nix
    ./firefox.nix
    ./helium.nix
    ./zed.nix
    ./spotify.nix
    ./obsidian.nix
    ./godot.nix
    ./gleam.nix
    ./velocidrone.nix
    ./ai/default.nix
  ];

  home.username = "kida";
  home.homeDirectory = "/home/kida";
  home.stateVersion = "25.11";

  # Screenshots land here
  systemd.user.tmpfiles.rules = [ "d %h/pictures/screenshots 0755 kida users -" ];

  home.packages = with pkgs;
    [
      # --- Wayland utilities ---
      wl-clipboard
      grim slurp
      brightnessctl
      playerctl
      pavucontrol      # GUI volume mixer
      xhost # authorize root for sudo GUI apps (rpi-imager)

      # --- File manager + CLI utilities ---
      fastfetch
      htop
      ripgrep
      fd
      # bat, eza, fzf managed via programs.X below
      jq
      unzip
      ouch

      # --- Development ---
      go
      nodejs_22
      nixd
      gh
      pnpm
      bun

      # --- General other stuff ---
      cameractrls-gtk4
      vesktop # Discord client DMS can theme
      mission-center
      prismlauncher
      hey-mail
      ungoogled-chromium
      mixxx
      rpi-imager
      docker
      postgresql
      inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.railway

      hyprsysteminfo
      hyprcursor
      # Workaround: Modrinth (WebKitGTK) crashes under Wayland on Hyprland via
      # wp_linux_drm_syncobj. Disable WebKit's DMA-BUF renderer.
      (pkgs.symlinkJoin {
        name = "modrinth-app";
        paths = [ pkgs.modrinth-app ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          rm -f $out/bin/ModrinthApp
          makeWrapper ${pkgs.modrinth-app}/bin/ModrinthApp $out/bin/ModrinthApp \
            --set WEBKIT_DISABLE_DMABUF_RENDERER 1
        '';
      })
    ];

  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "eza -lah --git";
      ls = "eza";
      cat = "bat --plain";
      rebuild = "cd ~/nixos-config && just rebuild";
    };
  };

  programs.bat.enable = true;
  programs.eza.enable = true;
  programs.fzf.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "navinate";
      user.email = "treycluff@gmail.com";
    };
  };

}
