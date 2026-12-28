{
  description = "NixOS configuration for the Zenyx VPS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, disko, ... }: {
    nixosConfigurations.zenyx-vps = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        disko.nixosModules.disko
        ./hosts/zenyx-vps/disk-config.nix
        ./hosts/zenyx-vps/configuration.nix
        ./hosts/zenyx-vps/hardware-configuration.nix
      ];
    };
  };
}
