{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "Momentos";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Laptop power management
  services.power-profiles-daemon.enable = true;

  # Optional features (see the switches above)
  # my.gaming.enable = true;

  # NVIDIA: see "GTX 960 notes" below. Do NOT copy Tartarus's NVIDIA block.

  # Home Manager bits only for this machine
  home-manager.users.jonathan.imports = [ ../../home/momentos.nix ];

  # Copy this value from /etc/nixos/configuration.nix on the new machine.
  # Never change it afterwards.
  system.stateVersion = "26.11";
}

