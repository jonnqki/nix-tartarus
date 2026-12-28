# Display stack: graphics, SDDM, Plasma 6 and the Niri session.
{ pkgs, lib, ... }:

{
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true; # Steam
  security.polkit.enablePkexecWrapper = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = with pkgs; [ sddm-astronaut ];
  };
  services.desktopManager.plasma6.enable = true;
  environment.systemPackages = [ (pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; }) ];

  services.displayManager.defaultSession = lib.mkForce "niri";

  # The greeter's QML cache is keyed on /run/current-system paths and fixed Nix
  # store mtimes, so it survives Plasma upgrades and loads stale compiled themes.
  systemd.tmpfiles.rules = [ "R /var/lib/sddm/.cache - - - - -" ];

  programs.niri.enable = true;

  # Desktop integration
  programs.dconf.enable = true;
  services.gvfs.enable = true; # Nautilus trash, mounts, network shares
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    #Make gtk (reads gsettings)
    config.niri."org.freedesktop.impl.portal.Settings" = [ "gtk" ];
  };
}
