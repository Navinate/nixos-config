{ username, ... }:
{
  home-manager.users.${username} =
    { pkgs, ... }:
    {
      # Gleam compiler (includes the LSP via `gleam lsp`), plus the BEAM runtime
      # and rebar3 for building Erlang dependencies. JS target uses node/bun.
      home.packages = with pkgs; [
        gleam
        erlang
        rebar3
      ];

      programs.zed-editor.extensions = [ "gleam" ];
      programs.vscodium.profiles.default.extensions = [ pkgs.vscode-extensions.gleam.gleam ];
    };
}
