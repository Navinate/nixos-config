{ inputs, ... }:
{
  imports = [ inputs.rex.nixosModules.default ];

  services.rex.loginServer = {
    enable = true;
    accounts.kida.principals = [ "tailscale:treycluff@gmail.com" ];
    tailscaleServe.enable = true;
  };
}
