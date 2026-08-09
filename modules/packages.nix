{config, pkgs, pkgsUnstable, inputs, ...}:

{
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # --- Development & Editors ---
    code-cursor
    codex
    git
    github-cli
    neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    opencode
    vscode
    tre-command
    zoxide

    # --- Terminals ---
    alacritty
    kitty
    warp-terminal

    # --- Communication ---
    mattermost-desktop
    slack
    zoom-us

    # --- Productivity & Notes ---
    obsidian
    zotero

    # --- Security / Password Manager ---
    age
    proton-pass
    sops

    # --- System Monitoring & Power ---
    auto-cpufreq
    btop

    # --- WiFi / Networking ---
    linux-wifi-hotspot

    # --- Desktop Environment (niri) ---
    niri
    dms-shell
    fuzzel
    swaylock
    mako
    swayidle
    tuigreet
    quickshell
    hypridle
    hyprlock

    #wget
  ];
}
