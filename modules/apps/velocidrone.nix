{ username, ... }:
{
  home-manager.users.${username} =
    { pkgs, ... }:
    let
      # VelociDrone ships only a self-updating launcher that downloads the game
      # next to itself, so it lives in a writable dir (not the Nix store) and runs
      # inside steam-run's FHS env. Launcher is X11-only Qt, hence QT_QPA_PLATFORM.
      # One-time setup: unzip production-launcher-debian.zip into ~/.local/share/velocidrone.
      velocidrone = pkgs.writeShellScriptBin "velocidrone" ''
        cd "$HOME/.local/share/velocidrone"
        QT_QPA_PLATFORM=xcb exec ${pkgs.steam-run}/bin/steam-run ./Launcher "$@"
      '';
    in
    {
      home.packages = [ velocidrone ];

      xdg.desktopEntries.velocidrone = {
        name = "VelociDrone";
        exec = "${velocidrone}/bin/velocidrone";
        categories = [ "Game" ];
      };
    };
}
