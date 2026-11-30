{ username, ... }:
{
  home-manager.users.${username} =
    { inputs, pkgs, ... }:
    {
      home.packages = [
        inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
