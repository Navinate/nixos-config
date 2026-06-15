{ username, ... }:
{
  home-manager.users.${username} =
    { inputs, pkgs, ... }:
    {
      home.packages = [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode
      ];
    };
}
