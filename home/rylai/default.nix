{ config, pkgs, inputs, lib, ... }:

let
  doclingFhsEnv = pkgs.buildFHSEnv {
    name = "docling-fhs-env";
    targetPkgs = pkgs: (with pkgs; [
      python311
      python311Packages.pip
      python311Packages.virtualenv

      # C/C++ system libraries required by PyTorch, OpenCV, OCR and layout rendering
      stdenv.cc.cc.lib
      zlib
      glib
      libGL
      libGLU
      fontconfig
      freetype
      libjpeg
      openjpeg
      libpng
      poppler-utils
      tesseract
      pandoc
    ]);
    runScript = "bash";
  };

  converterWrapper = pkgs.writeShellScriptBin "converter" ''
    export PATH="${lib.makeBinPath (with pkgs; [
      pandoc
      antiword
      poppler-utils
      doclingFhsEnv
    ])}''${PATH:+:$PATH}"
    export DOCLING_FHS_BIN="${doclingFhsEnv}/bin/docling-fhs-env"
    exec "${config.home.homeDirectory}/scripts/converter" "$@"
  '';
in
{
  imports = [
    ./flatpak.nix
    ./hyprland
    ./waybar
    ./programs
    ./theme
  ];

  home.packages = [
    pkgs.pandoc
    doclingFhsEnv
    converterWrapper
    (pkgs.python3.withPackages (ps: with ps; [
      numpy
      scipy
      uharfbuzz
      opencv4
      playwright
    ]))
    pkgs.chromium
  ];

  home.username = "rylai";
  home.homeDirectory = "/home/rylai";

  home.sessionVariables = {
    BROWSER = "brave";
    TERMINAL = "kitty";
    EDITOR = "micro";
    VISUAL = "kwrite";
    CLIPHIST_DB_PATH = "$XDG_RUNTIME_DIR/cliphist.db";
  };

  home.sessionPath = [
    "$HOME/scripts"
  ];

  xdg.configFile."xdg-terminals.list".text = "kitty.desktop\n";

  dconf.settings = {
    "org/gnome/desktop/default-applications/terminal" = {
      exec = "kitty";
      exec-arg = "-e";
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "brave-browser.desktop";
      "application/xhtml+xml" = "brave-browser.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "text/plain" = "org.kde.kwrite.desktop";
      "text/markdown" = "typora.desktop";
      "text/x-csrc" = "org.kde.kwrite.desktop";
      "text/x-c++src" = "org.kde.kwrite.desktop";
      "text/x-chdr" = "org.kde.kwrite.desktop";
      "text/x-java" = "org.kde.kwrite.desktop";
      "text/x-python" = "org.kde.kwrite.desktop";
      "text/x-script.python" = "org.kde.kwrite.desktop";
      "text/javascript" = "org.kde.kwrite.desktop";
      "application/javascript" = "org.kde.kwrite.desktop";
      "application/typescript" = "org.kde.kwrite.desktop";
      "text/css" = "org.kde.kwrite.desktop";
      "application/json" = "org.kde.kwrite.desktop";
      "application/x-shellscript" = "org.kde.kwrite.desktop";
      "text/x-shellscript" = "org.kde.kwrite.desktop";
      "text/rust" = "org.kde.kwrite.desktop";
      "text/x-go" = "org.kde.kwrite.desktop";
      "text/x-sql" = "org.kde.kwrite.desktop";
      "text/x-nix" = "org.kde.kwrite.desktop";
      "text/x-yaml" = "org.kde.kwrite.desktop";
      "application/x-yaml" = "org.kde.kwrite.desktop";
      "application/xml" = "org.kde.kwrite.desktop";
      "text/xml" = "org.kde.kwrite.desktop";
      "image/png" = "imv.desktop";
      "image/jpeg" = "imv.desktop";
      "image/gif" = "imv.desktop";
      "image/webp" = "imv.desktop";
      "image/bmp" = "imv.desktop";
      "image/tiff" = "imv.desktop";
      "image/svg+xml" = "imv.desktop";
      "image/heif" = "imv.desktop";
      "image/avif" = "imv.desktop";
    };
  };

  xdg.desktopEntries.brave-dev = {
    name = "Brave (Dev Mode)";
    genericName = "Web Browser";
    comment = "Brave Browser with Remote Debugging";
    exec = "brave --remote-debugging-address=127.0.0.1 --remote-debugging-port=9222 --user-data-dir=${config.home.homeDirectory}/.config/brave-dev %U";
    terminal = false;
    icon = "brave-browser";
    categories = [ "Network" "WebBrowser" ];
  };

  home.file."Pictures/wallpapers" = {
    source = ../../modules/shared/assets/wallpapers;
    recursive = true;
  };

  # Copiar scripts filtrando archivos de cache bytecode de python
  home.file."scripts" = {
    source = lib.cleanSourceWith {
      src = ./scripts;
      filter = name: type:
        let baseName = baseNameOf (toString name); in
        !(type == "directory" && baseName == "__pycache__") &&
        !(lib.hasSuffix ".pyc" baseName);
    };
    recursive = true;
    executable = true;
  };

  home.stateVersion = "24.11";
}
