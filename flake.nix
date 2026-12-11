{
	description = "a NixOS Configuration Flake";

	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

		home-manager = {
			url = "github:nix-community/home-manager/release-26.11";

            # ensures that home-manager uses the same nixpkgs source as nixpkgs so that no duplication occurs -- may slightly break home manager but shouldn't really 
			inputs.nixpkgs.follows = "nixpkgs"; 
        };

		hyprland.url = "github:hyprwm/Hyprland";

	};

	outputs = { self, nixpkgs, home-manager, hyprland, ... }@inputs: {              # taken away nixos-hardware, maybe add it back one day once I know what it means?
		nixosConfigurations.arjunslaptop = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			specialArgs = { inherit inputs; };
			modules = [
				./systemConfigurations/configuration-mac.nix

				home-manager.nixosModules.home-manager  {
                    # Whether to use the nix-pkgs options specified in the configuration.nix OR to use a private pkgs instance specified by home manager
                    # Want it to be true bc unites the whole system & prevents an extra evaluation of Nixpkgs 
                    # Also this configuration is not for multiple users - it should just be for me
					home-manager.useGlobalPkgs = true;
                    # Install packages to /etc/profiles instead of $HOME/.nix-profile
                    # This is good because it keeps the packages installed in a declarative way instead of a modifiable way
                    # also keeps the home directory cleaner
					home-manager.useUserPackages = true;
					home-manager.users.arjuntina = import ./homeConfigurations/home.nix;

                    # backup to store gtk settings
                    home-manager.backupFileExtension = "backup";
				}

			];
		};
	};
}
