{ inputs, pkgs, ... }:
let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  # 26.05 ships insecure immich 2.x; use the 3.x module + package from unstable
  disabledModules = [ "services/web-apps/immich.nix" ];
  imports = [ "${inputs.nixpkgs-unstable}/nixos/modules/services/web-apps/immich.nix" ];

  services.immich = {
    enable = true;
    package = unstable.immich;
    host = "";
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2283 ];
}
