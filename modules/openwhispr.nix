{inputs, ...}:
let
  system = "x86_64-linux";
  pkgs = inputs.nixpkgsStable.legacyPackages.${system};

  pname = "open-whispr";
  version = "1.10.0";

  src = pkgs.fetchurl {
    url = "https://github.com/OpenWhispr/openwhispr/releases/download/v${version}/OpenWhispr-${version}-linux-x86_64.AppImage";
    sha256 = "0ll1bpl7g64j3lkz6zim1hb9lb7d49bpmf8q8s3fvjkca6m2kfrs";
  };

  appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  openwhispr = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs = pkgs: with pkgs; [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      gdk-pixbuf
      glib
      gtk3
      libdrm
      libnotify
      libpulseaudio
      libuuid
      libxkbcommon
      mesa
      nspr
      nss
      pango
      systemd
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxtst
      libxcb
      libxshmfence
      wtype
    ];

    # OpenWhispr's Linux auto-paste only takes the compositor-native `wtype` path
    # (instead of blindly sending a paste keystroke to whatever currently has focus)
    # when it recognizes the compositor as "wlroots-like" via a hardcoded
    # XDG_CURRENT_DESKTOP/XDG_SESSION_DESKTOP/DESKTOP_SESSION allowlist that niri
    # isn't on (see OpenWhispr src/helpers/linuxSession.js). Since niri implements
    # the same virtual-keyboard protocol wtype needs, spoof XDG_SESSION_DESKTOP
    # for this app only so it takes that path instead of guessing the focused window.
    extraBwrapArgs = [ "--setenv" "XDG_SESSION_DESKTOP" "wayfire" ];

    extraInstallCommands = ''
      install -Dm444 ${appimageContents}/open-whispr.desktop -t $out/share/applications
      install -Dm444 ${appimageContents}/usr/share/icons/hicolor/256x256/apps/open-whispr.png \
        $out/share/icons/hicolor/256x256/apps/open-whispr.png
      substituteInPlace $out/share/applications/open-whispr.desktop \
        --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} --no-sandbox %U'
    '';
  };
in {
  flake.nixosModules.openwhispr = {
    environment.systemPackages = [ openwhispr ];
  };
}
