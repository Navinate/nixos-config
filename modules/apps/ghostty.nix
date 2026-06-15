{ username, ... }:
{
  home-manager.users.${username} =
    { ... }:
    {
      # Config lives in ~/.config/ghostty/config, not Nix.
      programs.ghostty.enable = true;
    };
}
