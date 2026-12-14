{ config, pkgs,  ...}:

{
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = false;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us,de";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "us";

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      hplip
      cups-filters
      cups-browsed
    ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;  
    openFirewall = true;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  services.greetd = {
  	enable = true;
  	settings = {
  		default_session = {
  			command = "${pkgs.tuigreet}/bin/tuigreet --asterisks --remember --time --cmd niri-session";
  			user = "greeter";
  		};
  	};
  };

  systemd.user.services.niri.enableDefaultPath = false;

  # niri implements the org.gnome.Mutter.ScreenCast D-Bus interface itself,
  # so xdg-desktop-portal-gnome handles screencasting even without gnome-shell.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-gnome
    ];
    config = {
      common.default = [ "gtk" ];
      niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        # avoid xdg-desktop-portal-gnome's file chooser, which needs nautilus (not installed)
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  programs.waybar.enable = true;
  services.power-profiles-daemon.enable = false;

  # Manage CPU governor/turbo automatically, saving power when off charger.
  programs.auto-cpufreq = {
    enable = true;
    settings = {
      charger = {
        governor = "performance";
        turbo = "auto";
      };
      battery = {
        governor = "powersave";
        turbo = "auto";
      };
    };
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.flatpak = {
  	enable = true;
	packages = [
		"sh.cider.Cider"
	];
	update.auto.enable = true;
  };

  # Provides the ydotool/ydotoold uinput-based input simulation used by apps
  # (e.g. OpenWhispr) for auto-paste on Wayland, where tools like xdotool don't work.
  programs.ydotool.enable = true;

  services.hermes-agent = {
    enable = true;
    settings.model.default = "deepseek";
    environmentFiles = [ config.sops.secrets."hermes-env".path ];
    addToSystemPackages = true;
  };

  # logind's own lid-switch handling is disabled here because its `Docked`
  # property is unreliable: it flips to false for a few seconds whenever the
  # external monitors drop into standby, even though they're still plugged
  # in, which caused spurious suspends on lid-close while docked. Suspend
  # decisions are instead made by clamshell-suspend-helper below, which
  # checks actual DRM connector status with a debounce. niri still locks the
  # session on lid-close on its own, independently of this.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
  };

  systemd.services.clamshell-suspend-helper = {
    description = "Suspend on lid-close only when no external monitor is connected";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.writeShellApplication {
        name = "clamshell-suspend-helper";
        runtimeInputs = with pkgs; [ systemd gnugrep coreutils ];
        text = builtins.readFile ./scripts/clamshell-suspend-helper.sh;
      }}/bin/clamshell-suspend-helper";
      Restart = "always";
      RestartSec = 5;
    };
  };
}
