{ inputs, username, ... }:
{
  imports = [ inputs.rex.nixosModules.default ];

  services.rex.loginServer = {
    enable = true;
    accounts.${username}.principals = [ "tailscale:treycluff@gmail.com" ];
    tailscaleServe.enable = true;
  };
}
