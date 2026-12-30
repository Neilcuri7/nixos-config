{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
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

  # Permisos de almacenamiento local, cuarentena, usuario aislado hina y proyecto compartido con ruri
  systemd.tmpfiles.rules = [
    "d /mnt/storage 0750 rylai users -"
    "a+ /mnt/storage - - - - u:hina:--x"
    "d /mnt/storage/quarantine 0750 rylai users -"
    "d /mnt/storage/bottles-sandbox 0750 rylai users -"
    "d /mnt/storage/hina 0700 hina hina -"
    "d /mnt/storage/hina-inbox 0750 rylai hina -"
    "d /mnt/storage/vms 0750 rylai users -"

    # Directorio compartido de configuración de Gemini (solo lectura para ruri / shared-dev)
    "d /var/lib/gemini-shared 2755 root shared-dev -"
    "A /var/lib/gemini-shared - - - - d:g:shared-dev:r-X,g:shared-dev:r-X"

    # Directorio compartido de proyectos para rylai y ruri
    "d /srv/shared-dev 2775 rylai shared-dev -"
    "a+ /srv/shared-dev - - - - d:g:shared-dev:rwx,g:shared-dev:rwx,d:m::rwx"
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
      power.profile = "ppd";
    };
    services = {
      sops.enable = true;
      input-remapper.enable = true;
      rustdesk.enable = true;
      triageVm.enable = true;
      wayvnc = {
        enable = true;
        bindAddress = "100.123.215.68";
        allowedClients = [ "100.68.192.120" ];
      };
    };
  };

  users.groups.shared-dev = {};
  users.groups.hina = {};

  users.users.rylai.extraGroups = [ "shared-dev" ];

  # Usuario aislado sin privilegios para juegos y software no confiable
  users.users.hina = {
    isNormalUser = true;
    group = "hina";
    shell = pkgs.zsh;
    extraGroups = [ "video" "render" "audio" ];
  };

  home-manager.users.hina = import ../../home/hina;

  # Usuario minimalista CLI (sin wheel ni apps de escritorio)
  users.users.ruri = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "shared-dev" ];
  };

  home-manager.users.ruri = import ../../home/ruri;

  # Enlaces mutables a /var/lib/gemini-shared para rylai (solo en haimiya)
  home-manager.users.rylai = {
    imports = [
      ../../home/rylai/programs/media-agent.nix
      ../../home/shared/gemini.nix
    ];
  };

  system.stateVersion = "24.11";
}
