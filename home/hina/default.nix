{ pkgs, ... }:

{
  home.username = "hina";
  home.homeDirectory = "/home/hina";

  programs.zsh.enable = true;
  programs.kitty.enable = true;

  home.packages = [
    pkgs.rofi
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "hyprlang";
    settings = {
      "$mod" = "SUPER";
      monitor = ",preferred,auto,1";
      exec-once = [
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
      ];
      bind = [
        "$mod, Return, exec, kitty"
        "$mod SHIFT, Return, exec, rofi -show drun -show-icons"
        "$mod, Q, killactive"
        "$mod, F, fullscreen"
        "$mod SHIFT, X, exit"
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
      ];
    };
  };

  home.file.".local/share/flatpak/overrides/com.usebottles.bottles".text = ''
    [Context]
    shared=!network;
    devices=!all;dri;input;
    filesystems=!host;!home;!xdg-download;/mnt/storage/hina:rw;/mnt/storage/hina-inbox:ro;
  '';

  home.stateVersion = "24.11";
}
