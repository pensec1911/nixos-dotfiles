# System-side desktop extras on top of KDE Plasma 6 (configuration.nix).
# Plasma itself brings KWallet (unlocked by SDDM's PAM, also serves the
# Secret Service API for Proton VPN/Pass, browsers, ...), polkit-kde-agent,
# Dolphin/KIO, the KDE portal, screen locker, KScreen and Spectacle.
{ pkgs, ... }:

{
  # needed for GTK apps / settings written by Plasma's GTK integration
  programs.dconf.enable = true;

  # JetBrains Mono Nerd Font (terminal/nvim icons); Noto as fallback so
  # websites and notifications have glyphs for every script and emoji
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];

  # Baloo file indexing off (no Dolphin/KRunner file-content search needed;
  # saves CPU/disk at login). System-wide default, ~/.config/baloofilerc can
  # still override it.
  environment.etc."xdg/baloofilerc".text = ''
    [Basic Settings]
    Indexing-Enabled=false
  '';

  # KDE Connect (phone <-> laptop); also opens TCP/UDP 1714-1764 in the firewall
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    wireplumber          # wpctl (volume from the shell)
    libnotify            # notify-send
  ];

  # --- dwm session (suckless), disabled in favour of KDE ----------------
  # Plasma replaces all of this: KWallet instead of gnome-keyring,
  # polkit-kde-agent, Dolphin/KIO instead of Thunar+gvfs, KDE portal,
  # KDE screen locker instead of i3lock, KScreen instead of arandr,
  # kwalletmanager instead of seahorse, plasma-nm instead of nm-applet.
  #
  # services.gnome.gnome-keyring.enable = true;
  # security.pam.services.ly.enableGnomeKeyring = true;
  # security.polkit.enable = true;
  # services.gvfs.enable = true;
  # services.tumbler.enable = true;
  # programs.i3lock = {
  #   enable = true;
  #   package = pkgs.i3lock-color;
  # };
  # xdg.portal = {
  #   enable = true;
  #   extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  #   config.common.default = "gtk";
  # };
  # environment.systemPackages = with pkgs; [
  #   networkmanagerapplet # nm-applet + nm-connection-editor
  #   arandr               # monitor layout GUI
  #   seahorse             # GUI for the keyring
  #   # `lock`: blurred screenshot + clock, colors match dwm (Mod+Shift+x)
  #   (writeShellScriptBin "lock" ''
  #     exec ${i3lock-color}/bin/i3lock-color \
  #       --blur 8 \
  #       --clock --indicator \
  #       --time-str "%H:%M" --date-str "%A, %d.%m.%Y" \
  #       --time-size 64 --date-size 20 \
  #       --time-color eeeeeeff --date-color eeeeeeff \
  #       --inside-color 22222299 --ring-color 005577ff \
  #       --insidever-color 22222299 --ringver-color 3399ccff \
  #       --insidewrong-color 22222299 --ringwrong-color cc3333ff \
  #       --keyhl-color 3399ccff --bshl-color cc3333ff \
  #       --line-uses-inside --separator-color 00000000 \
  #       --verif-color eeeeeeff --wrong-color eeeeeeff \
  #       --verif-text "..." --wrong-text "falsch" --noinput-text "leer" \
  #       --radius 120 --ring-width 8 \
  #       --ignore-empty-password --show-failed-attempts \
  #       "$@"
  #   '')
  # ];
}
