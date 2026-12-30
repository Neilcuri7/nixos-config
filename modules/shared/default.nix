{ ... }:

{
  imports = [
    ./core.nix
    ./applications
    ./environment/hyprland.nix
    ./hardware
    ./services/sops.nix
    ./services/input-remapper.nix
    ./services/rustdesk.nix
    ./services/wayvnc.nix
  ];
}
