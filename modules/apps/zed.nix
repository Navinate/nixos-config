{ username, ... }:
{
  home-manager.users.${username} =
    { pkgs, ... }:
    {
      programs.zed-editor = {
        enable = true;
        extensions = [ "nix" "toml" ];

        # Only Nix-store wiring here; preferences are edited in Zed.
        userSettings = {
          agent_servers = {
            claude-acp = {
              type = "custom";
              command = "${pkgs.claude-agent-acp}/bin/claude-agent-acp";
            };
          };
          auto_update = false;
        };
      };
    };
}
