{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/shared/applications
    ../../modules/shared/environment/hyprland.nix
    ../../modules/shared/hardware
    ../../modules/shared/services/sops.nix
    ../../modules/shared/services/input-remapper.nix
    ../../modules/shared/services/rustdesk.nix
    ../../modules/shared/services/wayvnc.nix
  ];

  networking.hostName = "haimiya";

  # Parámetros del Kernel y Gráficos AMD
  boot.kernelParams = [ "radeon.cik_support=0" "amdgpu.cik_support=1" ];

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.enableRedistributableFirmware = true;

  # Gestión de Energía
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Permisos de almacenamiento local, configuración compartida de Gemini y allowlist para ruri
  systemd.tmpfiles.rules = [
    "d /mnt/storage 0755 rylai users -"

    # Directorio compartido de configuración de Gemini (skills, plugins, hooks, mcp, sidecars)
    "d /var/lib/gemini-shared 2775 root shared-dev -"
    "a+ /var/lib/gemini-shared - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"

    # Directorio compartido de proyectos para rylai y ruri
    "d /srv/shared-dev 2775 rylai shared-dev -"
    "a+ /srv/shared-dev - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"

    # Solo travesía en /home/rylai (protege .ssh, .gnupg, .config, .local, .gemini privado)
    "a+ /home/rylai - - - - g:shared-dev:--x"

    # Allowlist de carpetas visibles de trabajo en /home/rylai
    "a+ /home/rylai/Desktop - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Documents - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Downloads - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Games - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/go - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Music - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Pictures - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Public - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/skill-backups - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Templates - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
    "a+ /home/rylai/Videos - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
  ];

  # Módulos Funcionales
  myPlatform = {
    applications = {
      desktop.enable = true;
      tools.enable = true;
      dev.enable = true;
      gaming.enable = true;
      flatpak.enable = true;
    };
    environment.hyprland.enable = true;
    hardware = {
      bluetooth.enable = true;
      pipewire.enable = true;
      power.enable = false;
    };
    services = {
      sops.enable = true;
      input-remapper.enable = true;
      rustdesk.enable = true;
      wayvnc = {
        enable = true;
        allowedClients = [ "100.68.192.120" ];
      };
    };
  };

  # Dispositivos de entrada / Macros
  programs.ydotool.enable = true;
  hardware.uinput.enable = true;

  users.groups.shared-dev = {};

  users.users.rylai.extraGroups = [ "input" "uinput" "ydotool" "shared-dev" ];

  # Usuario minimalista CLI (sin wheel ni apps de escritorio)
  users.users.ruri = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "shared-dev" ];
  };

  home-manager.users.ruri = import ../../home/ruri;

  # Enlaces mutables a /var/lib/gemini-shared para rylai (solo en haimiya)
  home-manager.users.rylai = { config, ... }:
    let
      sharedGemini = "/var/lib/gemini-shared";
    in
    {
      imports = [
        ../../home/rylai/programs/media-agent.nix
      ];

      home.file = {
        ".gemini/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
        ".gemini/config/skills".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/skills";
        ".gemini/config/plugins".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/plugins";
        ".gemini/config/sidecars".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/sidecars";
        ".gemini/config/hooks.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/hooks.json";
        ".gemini/config/mcp_config.json".source = config.lib.file.mkOutOfStoreSymlink "${sharedGemini}/mcp_config.json";
      };
    };

  system.stateVersion = "24.11";
}
