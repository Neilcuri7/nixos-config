{ config, pkgs, ... }:

let
  sharedGemini = "/var/lib/gemini-shared";
in
{
  home.username = "ruri";
  home.homeDirectory = "/home/ruri";

  # Usuario minimalista CLI: sin temas ni aplicaciones gráficas de Stylix
  stylix.autoEnable = false;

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
      safe.directory = "*";
    };
  };

  programs.micro.enable = true;

  # Symlinks mutables a la configuración compartida de Gemini (sin tokens ni estado)
  home.file = {
    ".gemini/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
    ".gemini/config/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
    ".gemini/config/plugins".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/plugins";
    ".gemini/config/sidecars".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/sidecars";
    ".gemini/config/hooks.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/hooks.json";
    ".gemini/config/mcp_config.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/mcp_config.json";
  };

  home.stateVersion = "24.11";
}
