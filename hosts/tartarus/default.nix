# Tartarus (NVIDIA desktop).
{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "Tartarus";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # NVIDIA
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
  ];
  # Keep nvidia's fbdev (the default): it replaces simpledrm. With fbdev=0 simpledrm stays
  # as /dev/dri/card0 (fake 1024x768 "Unknown-1" output) and KWin/SDDM pick it, giving a
  # cut-off/shifted screen on first session. Also stop simpledrm registering at all.
  boot.kernelParams = [ "initcall_blacklist=simpledrm_platform_driver_init" ];
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # OBS with NVENC (wrapper needs the NVIDIA encode libs on LD_LIBRARY_PATH)
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    package = pkgs.symlinkJoin {
      # nixpkgs' OBS module wrapper reads pname + version from this package
      pname = "obs-studio-nvenc";
      inherit (pkgs.obs-studio) version;
      paths = [ pkgs.obs-studio ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/obs \
          --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
      '';
    };
  };

  # Workaround: nixpkgs' v4l2loopback 0.15.4 ships depmod output (modules.alias etc.)
  # that collides with the kernel's own in the linux-modules buildEnv. Drop it.
  boot.kernelPackages = pkgs.linuxPackages.extend (
    _: prev: {
      v4l2loopback = prev.v4l2loopback.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -f $out/lib/modules/*/modules.*
        '';
      });
    }
  );

  # SDDM greeter monitor layout. HDMI-A-1 is disabled here on purpose:
  # SDDM makes one greeter view per screen and keyboard focus always lands
  # on the last-added one regardless of kwin's primary/priority settings
  # (sddm/sddm#2052), so the only reliable fix is a single screen (DP-1).
  # Snapshot of ~/.config/kwinoutputconfig.json; re-copy if monitors change.
  systemd.tmpfiles.rules = [
    "d /var/lib/sddm/.config 0750 sddm sddm -"
    "C+ /var/lib/sddm/.config/kwinoutputconfig.json 0640 sddm sddm - ${./sddm-kwinoutputconfig.json}"
  ];

  # NVIDIA Container Toolkit — lets Docker containers see the GPU.
  # Host-specific because it depends on the NVIDIA driver above.
  hardware.nvidia-container-toolkit.enable = true;

  # GoXLR lives on this box only
  my.goxlr.enable = true;
  my.gaming.enable = true;
  my.secureboot.enable = true;

  #Tartarus-only Home Manager config, on top of home/jonathan.nix
  home-manager.users.jonathan.imports = [ ../../home/tartarus.nix ];

  # Second drive (backup) — UUID is specific to this machine
  fileSystems."/mnt/backup" = {
    device = "/dev/disk/by-uuid/ed4328c4-1a59-464a-9fcb-21105c9ca84f";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  system.stateVersion = "26.05";
}
