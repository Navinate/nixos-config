{ username, workMachine, lib, ... }:
{
  home-manager.users.${username} =
    { pkgs, ... }:
    {
      programs.zed-editor = {
        enable = true;
        extensions = [ "nix" "toml" ];

        # Only Nix-store wiring here; preferences are edited in Zed.
        userSettings = {
          auto_update = false;
        }
        # On a work machine (mkHost workMachine = true) policy allows no AI
        # features or agents, so the agent server is left out of the closure and
        # Zed's built-in AI is switched off.
        // lib.optionalAttrs workMachine {
          disable_ai = true;
        }
        // lib.optionalAttrs (!workMachine) {
          agent_servers = {
            claude-acp = {
              type = "custom";
              command = "${pkgs.claude-agent-acp}/bin/claude-agent-acp";
            };
          };
        };
      };
    };
}
