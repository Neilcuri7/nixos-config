{ config, pkgs, lib, ... }:

{
  programs.waybar = {
    enable = true;
    # Upstream PR #5013: fix hyprland/workspaces click & scroll on Hyprland >= 0.54 Lua IPC
    package = pkgs.waybar.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        ./waybar-hyprland-lua-ipc.patch
      ];
    });
    systemd.enable = true;
    style = lib.mkForce (builtins.readFile ./style.css);
  };

  xdg.configFile."waybar/config.jsonc" = {
    source = ./config.jsonc;
    onChange = "${pkgs.procps}/bin/pkill -SIGUSR2 waybar || true";
  };
}
