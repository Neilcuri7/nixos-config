{ config, lib, pkgs, inputs, ... }:

let
  sddmTheme = pkgs.callPackage ./sddm-theme { };
in
{
  options.myPlatform.environment.hyprland = {
    enable = lib.mkEnableOption "Hyprland Wayland Compositor";
    autoLoginUser = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "User to auto-login, or null to disable";
    };
  };

  config = lib.mkIf config.myPlatform.environment.hyprland.enable {
    security.polkit.enable = true;
    security.pam.services.swaylock = {};

    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
    services.tumbler.enable = true; # Para miniatura de imágenes

    environment.systemPackages = with pkgs; [
      awww
      libnotify
      imagemagick
      pavucontrol
      hyprpicker
      grim
      slurp
      swappy
      wl-clipboard
      cliphist
      brightnessctl
      playerctl
      pamixer
      xdg-terminal-exec
      xdg-utils
      gnome-calendar
      yad
      glib
      dconf
      shared-mime-info
      desktop-file-utils
      xfce4-exo
      sddmTheme
    ];

    programs.dconf.enable = true;

    environment.sessionVariables = {
      TERMINAL = "kitty";
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
    };

    services.xserver = {
      enable = true;
      desktopManager.xterm.enable = false;
      excludePackages = [ pkgs.xterm ];
    };
    services.displayManager.defaultSession = "hyprland";
    services.displayManager.sddm = {
      enable = true;
      package = pkgs.kdePackages.sddm;
      wayland.enable = false;
      theme = "minimal-left";
      extraPackages = [ sddmTheme ];
      settings.General.GreeterEnvironment = "QML_XHR_ALLOW_FILE_READ=1";
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/sddm-sync 0755 rylai users -"
    ];
    services.displayManager.autoLogin = lib.mkIf (config.myPlatform.environment.hyprland.autoLoginUser != null) {
      enable = true;
      user = config.myPlatform.environment.hyprland.autoLoginUser;
    };

    xdg.portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-gtk
      ];
      config = {
        common.default = [ "gtk" ];
        hyprland.default = [ "hyprland" "gtk" ];
      };
    };

    fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      noto-fonts
      font-awesome
    ];
  };
}
