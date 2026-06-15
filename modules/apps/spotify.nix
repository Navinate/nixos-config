{ username, ... }:
{
  home-manager.users.${username} =
    { pkgs, inputs, ... }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in {
      imports = [ inputs.spicetify-nix.homeManagerModules.spicetify ];

      # Extensions only; no theme (stock Spotify colors).
      programs.spicetify = {
        enable = true;
        enabledExtensions = with spicePkgs.extensions; [
          adblockify
          hidePodcasts
          shuffle
          powerBar
          fullAlbumDate
          autoVolume
          coverAmbience
          aiBandBlocker
        ];
      };
    };
}
