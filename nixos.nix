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
      inputs.self.nixosModules.zen-browser
      inputs.sops-nix.nixosModules.sops
    ];

    sops = {
    defaultSopsFile = ./secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/var/lib/sops-nix/key.txt";
    secrets."hermes-env" = {};
  };

    specialArgs = {
      inherit username pkgsUnstable inputs;
    };
  };
}
