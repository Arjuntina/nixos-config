
{config, pkgs, lib, ...}:

{
	# Some options to alter/toggle the config with nix declaration
	options = {
		hyprland.enable = lib.mkEnableOption "enables hyprland";
	};

	config = lib.mkIf config.hyprland.enable {
        wayland.windowManager.hyprland = {
            # Set to true but is also set to true in configuration.nix! -- Look into what should be done! (Does this install it again?)
            enable = true;
           
            # config file
            # setting to keep hyprland.conf and not switch to a lua config bc tbh I don't really know how the lua config would work
            configType = "hyprlang";
            # keeping my configuration on an external file
            # an external file allows for more seamless switching if i do ever switch in the future
            extraConfig = builtins.readFile ./hyprland.conf;
        };
	};

}
