# Local-only Rex server: a system service on /run/rex/server.sock with no
# network listener, for hosts without Tailscale. It runs as the host's user, so
# Rex sessions are that user's shells (the module's default user, `rex`, would
# run them as a system account). Not to be combined with ./rex.nix: the login
# server and services.rex.enable are mutually exclusive.
{ inputs, username, ... }:
{
  imports = [ inputs.rex.nixosModules.default ];

  services.rex = {
    enable = true;
    user = username;
    group = "users";
    # Owner only: socket access is the full Rex API.
    socketMode = "0600";
    # Start on the first client connection instead of at boot.
    socketActivation = true;
  };
}
