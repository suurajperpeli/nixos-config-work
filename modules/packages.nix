{config, pkgs, pkgsUnstable, inputs, ...}:

{
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # zotero bundles firefox-esr-140, which is EOL and marked insecure upstream
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # --- Development & Editors ---
    claude-code
    code-cursor
    codex
    git
    github-cli
    neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    opencode
    vscode
    tre-command
    zoxide
    stow

    # --- Terminals ---
    alacritty
    kitty
    warp-terminal

    # --- Communication ---
    mattermost-desktop
    slack

    # --- Productivity & Notes ---
    obsidian
    zotero
    ferdium
    pkgsUnstable.joplin-cli
    pkgsUnstable.joplin-desktop
    brave
    figma-linux

    # --- Security / Password Manager ---
    age
    proton-pass
    sops

    # --- System Monitoring & Power ---
    btop

    # --- WiFi / Networking ---
    linux-wifi-hotspot
    openconnect

    # --- Desktop Environment (niri) ---
    niri
    xwayland-satellite # provides XWayland for X11-only apps (e.g. warp-terminal), spawned in niri startup.kdl
    dux-shell
    fuzzel
    mako # dormant fallback notification daemon: only D-Bus-activates if dux-shell isn't running
    tuigreet
    quickshell
    hypridle # idle-timeout lock/DPMS only; DMS owns the lock screen and sleep-time locking
    wl-mirror

    #wget
  ];
}
