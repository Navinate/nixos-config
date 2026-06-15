# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Flake-based NixOS + Home Manager config. Current host: `atlantis` (desktop, NVIDIA, Hyprland + DankMaterialShell, user `kida`). A work laptop (NixOS, different username) is planned to share some modules.

## Commands (justfile)

- `just build` — build without activating (no sudo). Use this to verify a change evaluates and builds.
- `just test` — activate without making it the boot default (sudo).
- `just rebuild` — `nixos-rebuild switch --flake .` (sudo); the host is picked by hostname.
- `just update` — `nix flake update`.
- `just repl` — nix repl with the flake loaded.
- `just bt` — reconnect Bose 700 headphones if A2DP audio is stuck after a rebuild.

There are no tests or linter. `just fmt` runs `nix fmt`, but the flake defines no `formatter` output, so it will fail.

Flakes only see git-tracked files: a new `.nix` file must be `git add`ed before `just build` can find it.

## Layout

- `flake.nix` — `mkHost hostname username` builds a host from `hosts/<hostname>/configuration.nix` with Home Manager as a NixOS module. `inputs` and `username` are passed to both NixOS and HM modules via `specialArgs`/`extraSpecialArgs`.
- `hosts/<name>/` — everything specific to one machine: `configuration.nix` (identity, user, bootloader, and the explicit list of modules it uses), `hardware-configuration.nix`, `home.nix` (personal HM config: misc packages, shell aliases, git identity), and hardware quirks (e.g. `usb-wakeup.nix`, greeter monitor layout).
- `modules/{desktop,hardware,services,apps,ai}/` — feature modules, grouped by what they are, not by system vs. user level.
- `assets/` — not referenced by Nix, but used at runtime: DMS's wallpaper path (`~/.local/state/dms/session.json`) points at `assets/totoro.jpg`. Don't move or delete it.

## Module conventions

- Nothing is shared by default: there are no aggregator `default.nix` files and no enable options. A host uses a module only by listing it in its `imports`. New modules must be added to a host's imports list.
- Every module is a NixOS module. User-level config goes inside `home-manager.users.${username} = { pkgs, ... }: { ... };` in the same file, so one feature (e.g. `modules/desktop/dms.nix`) holds both its system and user parts. Never hardcode the username in `modules/`.
- Nix installs packages; it does not own user-facing preferences. DMS owns theming (Hyprland config via `dms setup`, GTK/Qt theme, icons, cursor, light/dark; settings in `~/.config/dms`). App preferences (ghostty, VSCodium, Zed) live in the apps' own mutable config files, not in HM `settings`/`userSettings`. Apps consume DMS/matugen-generated themes.
- Stable channel is `nixos-26.05`. Unstable packages are pulled inline via `inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.<pkg>`; third-party flake packages via `inputs.<name>.packages.${pkgs.stdenv.hostPlatform.system}.<pkg>`.
- Workarounds for broken packages use `symlinkJoin` + `makeWrapper` wrappers rather than `overrideAttrs`, to avoid rebuilds (see modrinth-app in `hosts/atlantis/home.nix`, the Hyprland session wrapper in `modules/desktop/dms.nix`).
- Claude Code itself is configured in `modules/ai/claude-code.nix`, which generates `~/.claude/CLAUDE.md` and skills. Edit that file instead of the generated files under `~/.claude`. `~/.claude/settings.json` is not managed by Nix; it is a normal mutable file.
