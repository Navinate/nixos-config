{
  description = "NixOS Wayland compositor configuration";

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Home Manager master, for hosts built with `channel = "unstable"`.
    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    helium.url = "github:FKouhai/helium2nix/main";
    herdr.url = "github:herdrdev/herdr/v0.8.0";
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    dfiles = {
      url = "github:duxlabs-dev/dux-files/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/v2.1.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, home-manager-unstable, ... }@inputs:
    let
      channels = {
        stable = { nixpkgs = nixpkgs; home-manager = home-manager; };
        unstable = { nixpkgs = nixpkgs-unstable; home-manager = home-manager-unstable; };
      };

      # Builds a host from hosts/<hostname>/configuration.nix, with Home Manager
      # as a NixOS module.
      #   channel           "stable" (nixos-26.05 + HM release-26.05) or
      #                     "unstable" (nixos-unstable + HM master)
      #   workMachine       true on the work laptop; modules use it to leave out
      #                     what work policy forbids there
      #   extraModules      more NixOS modules, for hosts whose machine-specific
      #                     config lives outside this repo
      #   extraSpecialArgs  more args for both NixOS and Home Manager modules
      # Exported as lib.mkHost so a private flake can build a host from this
      # repo plus its own modules. Must not set nixpkgs.pkgs (modules may only
      # set nixpkgs.config when it is unset).
      mkHost =
        {
          hostname,
          username,
          channel ? "stable",
          workMachine ? false,
          extraModules ? [ ],
          extraSpecialArgs ? { },
        }:
        let
          ch = channels.${channel} or (throw "mkHost: unknown channel '${channel}'");
          args = { inherit inputs username workMachine; } // extraSpecialArgs;
        in
        ch.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = args;
          modules = [
            ./hosts/${hostname}/configuration.nix

            ch.home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = args;
              };
            }
          ] ++ extraModules;
        };
    in
    {
      lib = { inherit mkHost; };

      nixosConfigurations.atlantis = mkHost { hostname = "atlantis"; username = "kida"; };
    };
}
