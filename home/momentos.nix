# Home Manager bits that only make sense on Momentos (laptop).
{ ... }:

{
  # Screen layout. config.kdl includes "outputs.kdl"; each machine supplies its own.
  xdg.configFile."niri/outputs.kdl".source = ./dotfiles/niri/outputs-momentos.kdl;
}

