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

  triageFile = pkgs.writeShellApplication {
    name = "triage-file";
    runtimeInputs = with pkgs; [
      coreutils
      file
      exiftool
      p7zip
      unrar
      gnugrep
      gawk
    ];
    text = ''
      if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
        echo "Uso: triage-file <archivo>" >&2
        exit 1
      fi

      target="$1"
      lower="''${target,,}"
      hash="$(sha256sum "$target" | awk '{print $1}')"

      echo "=== TRIAGE ESTÁTICO (solo lectura, sin red, sin ejecutar) ==="
      echo "Archivo : $target"
      echo "Tamaño  : $(du -h "$target" | awk '{print $1}')"
      echo "Tipo    : $(file -b "$target")"
      echo "SHA-256 : $hash"
      echo "VT Link : https://www.virustotal.com/gui/file/$hash"
      echo ""
      echo "--- Metadatos (exiftool) ---"
      exiftool "$target" 2>/dev/null | head -n 35 || true

      case "$lower" in
        *.zip|*.7z|*.rar|*.tar|*.tar.gz|*.tgz|*.tar.xz|*.tar.bz2|*.iso|*.cab)
          echo ""
          echo "--- Contenido del archivo (sin descomprimir) ---"
          if [[ "$lower" == *.rar ]]; then
            listing="$(unrar l "$target" 2>&1 || true)"
          else
            listing="$(7z l "$target" 2>&1 || true)"
          fi
          printf '%s\n' "$listing" | head -n 80

          echo ""
          echo "--- Alertas rápidas ---"
          if printf '%s\n' "$listing" | grep -qiE '(^|[/\\])\.\.([/\\]|$)'; then
            echo "[ALERTA] Posible path traversal ('..') detectado."
          fi
          if printf '%s\n' "$listing" | grep -qiE 'encrypted|password'; then
            echo "[ALERTA] Archivo con cifrado/contraseña (común en infostealers para evadir escáneres)."
          fi
          if printf '%s\n' "$listing" | grep -qiE '\.(exe|dll|scr|bat|cmd|ps1|vbs|js|hta|lnk|msi|sh|desktop)[[:space:]]*$'; then
            echo "[AVISO] Contiene ejecutables o scripts."
          fi
          ;;
      esac

      echo ""
      echo "Recordatorio: un reporte estático limpio NO garantiza que sea seguro."
      echo "Detona instaladores dudosos en la VM offline (virt-manager qemu:///session, sin red)"
      echo "o ejecuta juegos verificados en Bottles sin red bajo el usuario aislado hina."
    '';
  };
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
    triageFile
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
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///session" ];
      uris = [ "qemu:///session" ];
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
