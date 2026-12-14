{ inputs, ... }:

let
  system = "x86_64-linux";
  pkgs = inputs.nixpkgsStable.legacyPackages.${system};
  pkgsUnstable = inputs.nixpkgsUnstable.legacyPackages.${system};
  username = "suuper-lit";
in {
  flake.nixosConfigurations.nixos = inputs.nixpkgsStable.lib.nixosSystem {
    inherit system;

    modules = [
      ./system/configuration.nix
      ./modules/sops.nix
      inputs.self.nixosModules.zen-browser
      inputs.self.nixosModules.openwhispr
      inputs.hermes-agent.nixosModules.default
      inputs.sops-nix.nixosModules.sops
      inputs.auto-cpufreq.nixosModules.default
      inputs.nix-flatpak.nixosModules.nix-flatpak
    ];

    specialArgs = {
      inherit username pkgsUnstable inputs;
    };
  };
}
