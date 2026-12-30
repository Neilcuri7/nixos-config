{ pkgs, ... }:

{
  imports = [
    ./security/hardening.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # Localización y Zona Horaria
  time.timeZone = "America/Bogota";
  time.hardwareClockInLocalTime = true;
  i18n.defaultLocale = "es_CO.UTF-8";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Red y Firewall
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
  };
  services.tailscale.enable = true;

  # Servicios de Sistema
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Configuración del Administrador de Paquetes Nix
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Virtualización
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    dockerSocket.enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # Shell y Usuario Base
  programs.zsh.enable = true;

  users.users.rylai = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
    autoSubUidGidRange = true;
  };

  fonts.fontconfig.defaultFonts = {
    monospace = [ "JetBrainsMono Nerd Font" ];
    sansSerif = [ "Noto Sans" ];
    serif = [ "Noto Serif" ];
  };
}
