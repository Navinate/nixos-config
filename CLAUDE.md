# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Flake-based NixOS + Home Manager config for a single host, `atlantis` (x86_64, NVIDIA, Hyprland + DankMaterialShell). User is `kida`.

## Commands (justfile)

- `just build` — build without activating (no sudo). Use this to verify a change evaluates and builds.
- `just test` — activate without making it the boot default (sudo).
- `just rebuild` — `nixos-rebuild switch --flake .#atlantis` (sudo).
- `just update` — `nix flake update`.
- `just repl` — nix repl with the flake loaded.
- `just bt` — reconnect Bose 700 headphones if A2DP audio is stuck after a rebuild.

There are no tests or linter. `just fmt` runs `nix fmt`, but the flake defines no `formatter` output, so it will fail.

Flakes only see git-tracked files: a new `.nix` file must be `git add`ed before `just build` can find it.

## Layout

- `flake.nix` — only output is `nixosConfigurations.atlantis`. Home Manager runs as a NixOS module (`useGlobalPkgs`, `useUserPackages`, `backupFileExtension = "backup"`), importing `./home` for `kida`. `inputs` is passed to both NixOS and HM modules via `specialArgs`/`extraSpecialArgs`.
- `hosts/atlantis/configuration.nix` — host identity, user, base system packages; imports `modules/nixos`.
- `hosts/nixtest/` — not referenced by the flake.
- `modules/nixos/` — system-level modules, one per concern, aggregated in `default.nix`.
- `home/` — Home Manager modules, one per app, aggregated in `home/default.nix` (which also holds the general package list, shell aliases, git config). `home/ai/` holds AI coding tools (claude-code, opencode, crush, pi, etc.), aggregated in `home/ai/default.nix`.

New modules must be added to the relevant `default.nix` imports list.

## Conventions

- Stable channel is `nixos-26.05`. Packages needed from unstable are pulled inline via `inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.<pkg>` (see `home/default.nix`, `modules/nixos/immich.nix`, `modules/nixos/dms.nix`).
- Third-party flake packages use `inputs.<name>.packages.${pkgs.stdenv.hostPlatform.system}.<pkg>` (e.g. claude-code from `llm-agents`).
- Theming/desktop: DMS (dank-material-shell, `modules/nixos/dms.nix`) owns the Hyprland config (via `dms setup`), GTK theme, icons and light/dark; its settings are GUI-managed in `~/.config/dms`, not in Nix. Other apps consume DMS/matugen-generated themes (e.g. `home/dms.nix` points ghostty at `~/.config/ghostty/themes/dankcolors`). `home/theme.nix` only sets the cursor.
- Workarounds for broken packages are done with `symlinkJoin` + `makeWrapper` wrappers rather than `overrideAttrs`, to avoid rebuilds (see modrinth-app in `home/default.nix`, the Hyprland session wrapper in `modules/nixos/dms.nix`).
- Claude Code itself is configured here: `home/ai/claude-code.nix` generates `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, and skills. Edit that file instead of the generated files under `~/.claude`.
