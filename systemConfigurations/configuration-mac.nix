{ config, lib, pkgs, inputs, ... }:

{
	imports = [ # Include the results of the hardware scan.
        ./hardware-configuration-mac.nix
        ./systemHardware/graphics.nix
        ./systemHardware/network.nix
	];

	config = {
        # Wifi Stuff (>:((((( ) -- bc uses mac wifi driver needs to be marked as "insecure"
        # I think the statements below will allow all broadcom-sta packages to be insecure and will not break the system any longer
        nixpkgs.config.allowInsecurePredicate = pkg:
            builtins.elem (lib.getName pkg) [
                "broadcom-sta"
            ];
        # Enable NetworkManager
        networking.networkmanager.enable = true;
        # Devices NetworkManager should ignore (VirtualBox host-only)
        networking.networkmanager.unmanaged = [ "vboxnet0" ];
        # Proprietary Broadcom Wi-Fi
        hardware.enableRedistributableFirmware = true;
        # Load wl driver and ensure module built for the kernel
        boot.kernelModules = [ "wl" ];
        boot.kernelParams = [ "fsck.repair=preen" ];
        boot.extraModulePackages = with config.boot.kernelPackages; [ broadcom_sta ];
        # Blacklist conflicting open-source Broadcom drivers
        boot.blacklistedKernelModules = [ "b43" "ssb" "bcma" "brcmsmac" "kvm_intel" ];
        # kvm_intel added here from below!!!
        # Optional: ensure your Wi-Fi is up after boot
        # You can also turn on Wi-Fi via nmcli if blocked
        # systemd.services.enableRfKill = {
        #   enable = true;
        #   wantedBy = [ "multi-user.target" ];
        # };


		# NIX STUFF
		nix.settings.experimental-features = [ "nix-command" "flakes" ];

		# HARDWARE STUFF
		# Ofc not real hardware (that is in hardware-configuration) but this is for the input devices configuration information

        # To enable all firmware? idk
        # It's part of my attempt to get network working on mac
        hardware.enableAllFirmware = true;

		# Enable CUPS to print documents.
		# services.printing.enable = true;

		# Modifying the sound servers.
        # Necessary background info:
        # Pulseaudio & Pipewire are intermediary programs between apps (eg. firefox) and ALSA - Advanced Linux Sound Architecture, which talks directly to sound cards
        # Is necessary because ALSA is a very low level program and does not support mixing or multi-app support
        # PulseAudio was the old default, also JACK? (which worked alongside pulseaudio i think? but idk)
        # Pipewire is the new default for modern systems
        # Most modern desktop environments now use Pipewire
        # For compatibility reasons, pipewire can emulate a pulseaudio server (which is shown below with the pulse.enable option)
        # Sound options:
		# hardware.pulseaudio.enable = true;
		# OR
		services.pipewire = {
		    enable = true;
			pulse.enable = true;
		};
        # For lower level control of sound, see ALSA (I think that's just something end users don't really touch)
        # For higher level control of sound, can use gui programs like pavucontrol

		# Enable touchpad support (enabled default in most desktopManager).
		services.libinput.enable = true;

		# Configure keymap in X11
		services.xserver.xkb.layout = "us"; # add latam as a keyboard variant?
        # Configure keybinds with keyd
        services.keyd = {
            enable = true;
            keyboards = {
                # The name is just the name of the configuration file, it does not really matter
                default = {
                    ids = [ "*" ]; # what goes into the [id] section -- here we select all keyboards
                    settings = {
                        main = {
                            # Move capslock to escape when pressed & control when held
                            capslock = "overload(control, esc)";
                            # Remaps the escape key to capslock
                            esc = "capslock";
                        };
                    };
                };
            };
        };

		# Apple webcam (only enabled for mac)
		hardware.facetimehd.enable = true;

        # graphics stuff?
        myGraphics = "nouveau";
        # This helps programs like brave and chrome not freeze
        # Actually nvm - the code below does NOT work
        # environment.variables = {
        #     CHROME_FLAGS = "--disable-gpu";
        # };

		# BACKGROUND PROCESSES STUFF
		# lower level things that form the "base" of the system

		# Use the systemd-boot EFI boot loader.
		boot.loader.systemd-boot.enable = true;
		boot.loader.efi.canTouchEfiVariables = true;

		# Set your time zone.
		time.timeZone = "America/New_York";

		# Select internationalisation properties.
		i18n.defaultLocale = "en_US.UTF-8";
		# console = {
		#   font = "Lat2-Terminus16";
		#   keyMap = "us";
		#   useXkbConfig = true; # use xkb.options in tty.
		# };
		
		# enables autofill for zsh commands
		environment.pathsToLink = [ "/share/zsh" ];



		# DISPLAY + VISUAL STUFF

		# Enable the X11 windowing system.
		services.xserver.enable = true;

		# Enable display/login manager
		# services.displayManager.sddm.enable = true;
		services.displayManager.ly = {
			enable = true;
		};
        # Differeny lock screens
		programs.hyprlock.enable = true;

		# Desktop environment
        # Gnome stuff
        services.desktopManager.gnome.enable = true;
        services.gnome.core-apps.enable = false;
        services.gnome.core-developer-tools.enable = false;
        services.gnome.games.enable = false;
        environment.gnome.excludePackages = with pkgs; [ gnome-tour gnome-user-docs ];

        # KDE stuff
		services.desktopManager.plasma6.enable = true;
        # environment.plasma6.excludePackages = with pkgs.kdePackages; [
            # kwallet
            # kwalletmanager
        # k];

		# X-org window managers
		services.xserver.windowManager = {
			# Qtile
			qtile.enable = false;
			# DWM
			dwm.enable = false;
			# I3
			i3.enable = false;
			i3.configFile = ./windowManagers/i3/config;
		};
		# HYPRLAND
		programs.hyprland = {
			enable = true;
			xwayland.enable = true;
		};



		# USER ACCOUNT AND PACKAGES
		# Define a user account. Don't forget to set a password with ‘passwd’.
		users.users.arjuntina = {
			isNormalUser = true;
			initialPassword = "123";
			extraGroups = [ 
				"wheel"   # Enable ‘sudo’ for the user.
				"video"   # Enable user to control screen brightness + whatnot
			];

			# Packages for download
			# Packages here have since been moved to home manager
			shell = pkgs.zsh;
		};

		# More program configuration? hm hm hm
		programs.steam.enable = true;
		programs.steam.gamescopeSession.enable = true;
		programs.gamemode.enable = true;

		# Virtual machines? hm hm hm
		virtualisation.virtualbox.host.enable = true;
		users.extraGroups.vboxusers.members = ["arjuntina"];
		# Do not include this line -- this is only meant for NixOS being run on a virtual machine! virtualisation.virtualbox.guest.enable = true;
		#virtualisation.virtualbox.guest.dragAndDrop = true;

        # idk anymore is blacklisted above too
        # boot.blacklistedKernelModules = [ "kvm_intel" ]; # Disable kvm virtualization on this intel CPU - this allows virtualbox to use the virtualization features of the CPU

		# Root user packages & configuration options
		environment.systemPackages = [ #had to get rid of the with pkgs; line unfortunately :(
			pkgs.vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
			pkgs.wget
            pkgs.brightnessctl # Replacement for light that works well with all compositors apparently
		];

		# Not sure where these should go so they're just chilling here for now
		nixpkgs.config.allowUnfree = true;
		nixpkgs.config.nvidia.acceptLicense = true;

		programs.zsh.enable = true;
		users.defaultUserShell = pkgs.zsh;

		fonts.packages = with pkgs; [
			font-awesome                    # for fun icons!
            nerd-fonts.fira-code
            nerd-fonts.iosevka
            nerd-fonts.jetbrains-mono
		];

        services.flatpak.enable = true;
        systemd.services.flatpak-repo = {
            wantedBy = [ "multi-user.target" ];
            path = [ pkgs.flatpak ];
            script = ''
                flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
            '';
        };

        # Getting rid of old/unused packages & generations (that are more than 14 days old)
        nix.gc = {
            automatic = true;                           # Automatically runs garbage collect w/ systemd timer
            persistent = true;                          # Runs garbage collect on boot if computer was asleep
            dates = "weekly";                           # Runs the garbage collection every week
            options = "--delete-older-than 14d -d";     # Deletes generations older than 14d, then garbage collects those generations
        };

        # Force chromium apps to not use nouveau drivers bc that causes crashes (copied from chatGPT - sort through later)
        environment.variables = {
             # ------------------------------------------------------------
             # Chromium / QtWebEngine flags
             # ------------------------------------------------------------
             QTWEBENGINE_CHROMIUM_FLAGS = "--disable-gpu --disable-software-rasterizer";
             # --disable-gpu: prevent Chromium from using GPU acceleration
             # --disable-software-rasterizer: prevent fallback software rasterizer (forces CPU path)
             QTWEBENGINE_DISABLE_GPU = "1";
             # Explicitly disables GPU for QtWebEngine (redundant safety flag)
             # ------------------------------------------------------------
             # Qt Quick / SceneGraph backend (affects Anki, Discord, other Qt apps)
             # ------------------------------------------------------------
             QT_QUICK_BACKEND = "software";
             # Force Qt Quick to use software rendering instead of OpenGL/GBM/Vulkan
             QSG_RHI_BACKEND = "software";
             # Force Qt SceneGraph RHI backend to software (CPU-based rendering)
             QSG_RENDER_LOOP = "basic";
             # Disable threaded SceneGraph loop
             # Important for Wayland/Nouveau to avoid crashes on GPU buffer handling
             # ------------------------------------------------------------
             # Wayland-specific flags for Qt
             # ------------------------------------------------------------
             QT_WAYLAND_DISABLE_HW_ACCEL = "1";
             # Disable Wayland hardware acceleration (prevents Nouveau/GBM segfaults)
             QT_ENABLE_GLYPH_CACHE_WORKAROUND = "1";
             # Minor Qt workaround for font cache issues that may appear with software rendering
             QT_XCB_GL_INTEGRATION = "none";
             # Prevent Qt from using XCB GL integration (irrelevant for Wayland, avoids conflicts)
             # ------------------------------------------------------------
             # Optional: Vulkan/GBM overrides for stubborn systems (comment out if unnecessary)
             # ------------------------------------------------------------
             # VK_ICD_FILENAMES = "";
             # Prevent Vulkan from loading ICDs (optional, avoids Vulkan fallback issues)
             # QT_KMS_ATOMIC = "0";
             # Disable KMS atomic mode in Qt (optional for Nouveau stability)
             # MESA_LOADER_DRIVER_OVERRIDE = "llvmpipe";
             # Force Mesa software rasterizer (CPU) instead of GPU driver (very safe, slow)
        };


		# OTHER STUFF THAT I DON'T REALLY UNDERSTAND AND NEED/WANT TO FIGURE OUT


		# Some programs need SUID wrappers, can be configured further or are
		# started in user sessions.
		# programs.mtr.enable = true;
		# programs.gnupg.agent = {
		#   enable = true;
		#   enableSSHSupport = true;
		# };

		# List services that you want to enable:

		# Enable the OpenSSH daemon.
		# services.openssh.enable = true;

		# Open ports in the firewall.
		# networking.firewall.allowedTCPPorts = [ ... ];
		# networking.firewall.allowedUDPPorts = [ ... ];
		# Or disable the firewall altogether.
		# networking.firewall.enable = false;

		# Copy the NixOS configuration file and link it from the resulting system
		# (/run/current-system/configuration.nix). This is useful in case you
		# accidentally delete configuration.nix.
		# system.copySystemConfiguration = true;

		# This option defines the first version of NixOS you have installed on this particular machine,
		# and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
		#
		# Most users should NEVER change this value after the initial install, for any reason,
		# even if you've upgraded your system to a new NixOS release.
		#
		# This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
		# so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
		# to actually do that.
		#
		# This value being lower than the current NixOS release does NOT mean your system is
		# out of date, out of support, or vulnerable.
		#
		# Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
		# and migrated your data accordingly.
		#
		# For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
		system.stateVersion = "24.11"; # Did you read the comment?
	};
}

