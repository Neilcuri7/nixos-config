{ config, ... }:

let
  sharedGemini = "/var/lib/gemini-shared";
in
{
  home.file = {
    ".gemini/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
    ".gemini/config/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
    ".gemini/config/plugins".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/plugins";
    ".gemini/config/sidecars".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/sidecars";
    ".gemini/config/hooks.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/hooks.json";
    ".gemini/config/mcp_config.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/mcp_config.json";
  };
}
