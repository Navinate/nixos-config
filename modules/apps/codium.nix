{ username, ... }:
{
  home-manager.users.${username} =
    { pkgs, ... }:
    {
      programs.vscodium = {
        enable = true;

        profiles.default = {
          # Extensions from nixpkgs. To add more, search:
          #   nix-shell -p nix-search-cli --run 'nix-search vscode-extensions.PUBLISHER'
          # Or fetch from marketplace at activation time (slower but always current).
          extensions = with pkgs.vscode-extensions; [
            golang.go
            dbaeumer.vscode-eslint
            esbenp.prettier-vscode
            jnoortheen.nix-ide
            astro-build.astro-vscode
            svelte.svelte-vscode
          ];
        };
      };

      # Note: godot-tools (gdscript) isn't in pkgs.vscode-extensions yet.
      # Install it from the Open VSX marketplace inside Codium once you boot up,
      # OR add it later via marketplace fetcher.
    };
}
