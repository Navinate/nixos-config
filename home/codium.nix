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

      userSettings = {
        "window.autoDetectColorScheme" = true;
        # From DMS's dms-theme extension; install it with `codium --install-extension`, not Nix.
        "workbench.preferredDarkColorTheme" = "Dynamic Base16 DankShell (Dark)";
        "workbench.preferredLightColorTheme" = "Dynamic Base16 DankShell (Light)";
        "editor.fontFamily"    = "'FiraCode Nerd Font Retina', monospace";
        "editor.fontSize"      = 14;
        "editor.fontLigatures" = true;
        "editor.formatOnSave"  = true;
        "editor.minimap.enabled" = false;
        "terminal.integrated.fontFamily" = "'FiraCode Nerd Font Retina'";
        "window.titleBarStyle" = "custom";
        "files.trimTrailingWhitespace" = true;

        "workbench.sideBar.location" = "right";
        "git.autofetch" = true;
        "git.confirmSync" = false;

        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nixd";
      };
    };
  };

  # Note: godot-tools (gdscript) isn't in pkgs.vscode-extensions yet.
  # Install it from the Open VSX marketplace inside Codium once you boot up,
  # OR add it later via marketplace fetcher.
}
