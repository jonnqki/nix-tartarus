# User accounts and login shell.
{ pkgs, ... }:

{
  # Enabled at system level so it's a valid login shell.
  # Per-user zsh config (oh-my-zsh, aliases, init) lives in home/jonathan.nix.
  programs.zsh.enable = true;

  users.users."jonathan" = {
    isNormalUser = true;
    description = "Jonathan";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
    ];
    packages = with pkgs; [
      kdePackages.kate
    ];
    # Every public key in ../keys/ may SSH in as jonathan (password auth is off).
    # New machine: drop its id_ed25519.pub in keys/<name>.pub and `git add` it.
    openssh.authorizedKeys.keyFiles =
      let
        dir = ../keys;
      in
      map (f: dir + "/${f}") (builtins.attrNames (builtins.readDir dir));
  };
}
