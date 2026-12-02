# Laptop hardware: power profiles, thermals, backlight.
{ pkgs, ... }:

{
  # power-profiles-daemon: Power Saver / Balanced / Performance, switchable
  # from Plasma's battery widget. Replaces TLP, whose main job here (charge
  # thresholds) doesn't work: Libreboot exposes no charge_control_*_threshold.
  services.power-profiles-daemon.enable = true;

  # Intel thermal daemon: throttles smarter than the firmware alone
  services.thermald.enable = true;

  # Backlight: brightnessctl for the XF86MonBrightness keys (bound in dwm).
  # The udev rule + video group let it write without sudo.
  environment.systemPackages = [ pkgs.brightnessctl ];
  services.udev.packages = [ pkgs.brightnessctl ];
  users.users.user.extraGroups = [ "video" ];
}
