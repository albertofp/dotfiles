{
  description = "Alberto's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprpaper = {
      url = "github:hyprwm/hyprpaper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      agenix,
      zen-browser,
      hyprpaper,
      rust-overlay,
      ...
    }:
    let
      linuxSystem = "x86_64-linux";
      rustOverlay = {
        nixpkgs.overlays = [ rust-overlay.overlays.default ];
      };
    in
    {
      # ── NixOS ────────────────────────────────────────────────────────────────
      #   sudo nixos-rebuild switch --flake .#alberto
      nixosConfigurations.alberto = nixpkgs.lib.nixosSystem {
        system = linuxSystem;
        modules = [
          ./nixos/system.nix
          rustOverlay
          home-manager.nixosModules.home-manager
          agenix.nixosModules.default
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.alberto = import ./nixos/home.nix;
              extraSpecialArgs = {
                zen-browser-pkg = zen-browser.packages.${linuxSystem}.default;
                hyprpaper-pkg = hyprpaper.packages.${linuxSystem}.hyprpaper;
              };
            };

            # ── Secrets ─────────────────────────────────────────────────────
            age.secrets.shell-secrets = {
              file = ./secrets/shell-secrets.age;
              owner = "alberto";
              mode = "0400";
            };

            environment.systemPackages = [ agenix.packages.${linuxSystem}.default ];
          }
        ];
      };

      # ── Formatters ───────────────────────────────────────────────────────────
      formatter.${linuxSystem} = nixpkgs.legacyPackages.${linuxSystem}.nixfmt;
    };
}
