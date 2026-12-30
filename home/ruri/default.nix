{ pkgs, ... }:

{
  imports = [
    ../shared/gemini.nix
  ];

  home.username = "ruri";
  home.homeDirectory = "/home/ruri";

  # Solo terminfo de kitty (sin instalar la app GUI) para evitar errores al usar `su - ruri` desde Kitty
  home.packages = [ pkgs.kitty.terminfo ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      safe.directory = [ "/srv/shared-dev/nixos-proyect/mi-config/nixos-config" ];
    };
  };

  programs.micro.enable = true;

  home.stateVersion = "24.11";
}
