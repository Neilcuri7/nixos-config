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
      findutils
      file
      binutils
      exiftool
      p7zip
      unrar
      gnugrep
      gawk
    ];
    text = ''
      if [ "$#" -ne 1 ] || { [ ! -f "$1" ] && [ ! -d "$1" ]; }; then
        echo "Uso: triage-file <archivo|carpeta>" >&2
        exit 1
      fi

      target="$1"
      vt_max_bytes=681574400 # 650 MiB (límite de VirusTotal)

      if [ -d "$target" ]; then
        echo "=== TRIAGE DE CARPETA (ejecutables/scripts, maxdepth 3, solo lectura) ==="
        echo "Carpeta : $target"
        echo ""
        found=0
        while IFS= read -r -d "" f; do
          found=$((found + 1))
          sz_bytes="$(stat -c%s "$f")"
          sz_human="$(du -h "$f" | awk '{print $1}')"
          ftype="$(file -b "$f")"
          echo "[$found] $f ($sz_human)"
          echo "    Tipo   : $ftype"
          if [ "$sz_bytes" -le "$vt_max_bytes" ]; then
            h="$(sha256sum "$f" | awk '{print $1}')"
            echo "    SHA256 : $h"
            echo "    VT     : https://www.virustotal.com/gui/file/$h"
          else
            echo "    SHA256 : (omitido: > 650 MB, excede el límite de VirusTotal)"
          fi
        done < <(find "$target" -maxdepth 3 -type f \( \
          -iname '*.exe' -o -iname '*.msi' -o -iname '*.bat' -o -iname '*.cmd' \
          -o -iname '*.ps1' -o -iname '*.vbs' -o -iname '*.scr' -o -iname '*.lnk' \
          -o -iname '*.sh' \) -print0 | head -z -n 15)

        if [ "$found" -eq 0 ]; then
          echo "No se encontraron ejecutables ni scripts (hasta maxdepth 3)."
        fi
        echo ""
        echo "Tip: ejecuta 'triage-file <ruta-del-.exe>' para ver metadatos e indicadores internos."
        exit 0
      fi

      lower="''${target,,}"
      base="$(basename "$target")"
      base_lower="''${base,,}"
      size_bytes="$(stat -c%s "$target")"
      size_human="$(du -h "$target" | awk '{print $1}')"
      file_type="$(file -b "$target")"

      echo "=== TRIAGE ESTÁTICO (solo lectura, sin red, sin ejecutar) ==="
      echo "Archivo : $target"
      echo "Tamaño  : $size_human"
      echo "Tipo    : $file_type"

      if [ "$size_bytes" -le "$vt_max_bytes" ]; then
        hash="$(sha256sum "$target" | awk '{print $1}')"
        echo "SHA-256 : $hash"
        echo "VT Link : https://www.virustotal.com/gui/file/$hash"
      else
        echo "SHA-256 : (omitido: > 650 MB — VirusTotal no acepta archivos tan grandes; extrae y analiza los .exe)"
      fi

      # Detección de doble extensión y discrepancia tipo/extensión
      if printf '%s\n' "$base_lower" | grep -qE '\.(pdf|txt|doc|docx|jpg|jpeg|png|mp4|mp3|zip|rar)\.(exe|scr|bat|cmd|ps1|vbs|js|hta|lnk|msi)$'; then
        echo ""
        echo "[ALERTA ALTA] Doble extensión sospechosa detectada: $base"
      fi

      if printf '%s\n' "$base_lower" | grep -qE '\.(pdf|txt|doc|docx|jpg|jpeg|png|mp4|mp3)$' \
        && printf '%s\n' "$file_type" | grep -qiE 'PE32|ELF|MS-DOS executable|shell script|PowerShell'; then
        echo ""
        echo "[ALERTA ALTA] La extensión no coincide con el tipo real (ejecutable/script disfrazado)."
      fi

      echo ""
      echo "--- Metadatos (exiftool) ---"
      exiftool "$target" 2>/dev/null | head -n 35 || true

      # Indicadores rápidos en ejecutables/scripts pequeños (< 20 MB)
      if [ "$size_bytes" -le 20971520 ] \
        && printf '%s\n' "$file_type" | grep -qiE 'PE32|ELF|script|text|MS-DOS'; then
        hits="$(strings -n 6 "$target" 2>/dev/null | grep -iE 'Login Data|\\tdata|powershell[^[:cntrl:]]*-enc|Invoke-Expression|Invoke-WebRequest|FromBase64String|cmd\.exe /c' | head -n 10 || true)"
        if [ -n "$hits" ]; then
          echo ""
          echo "--- Indicadores sospechosos (strings) ---"
          printf '%s\n' "$hits"
        fi
      fi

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
      echo "y juega en Bottles sin red (!network) y sin unidad Z:."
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
