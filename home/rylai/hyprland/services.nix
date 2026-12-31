{ config, pkgs, lib, osConfig, ... }:

{
  programs.wlogout = {
    enable = true;
    style = ''
      @import "colors.css";

      * {
        background-image: none;
        box-shadow: none;
        font-family: "JetBrainsMono Nerd Font", monospace;
      }

      window {
        background-color: alpha(@background, 0.85);
      }

      button {
        color: @foreground;
        background-color: alpha(@surface, 0.6);
        border: 2px solid alpha(@outline, 0.4);
        border-radius: 0;
        margin: 12px;
        transition: all 0.2s ease-in-out;
      }

      button:focus, button:active, button:hover {
        color: @primary;
        background-color: alpha(@primary, 0.2);
        border-color: @primary;
      }
    '';
    layout = [
      {
        label = "shutdown";
        action = "sleep 1; systemctl poweroff";
        text = "Shutdown";
        keybind = "s";
      }
      {
        label = "reboot";
        action = "sleep 1; systemctl reboot";
        text = "Reboot";
        keybind = "r";
      }
      {
        label = "logout";
        action = "sleep 1; hyprctl dispatch exit";
        text = "Exit";
        keybind = "e";
      }
      {
        label = "suspend";
        action = "sleep 1; systemctl suspend";
        text = "Suspend";
        keybind = "u";
      }
      {
        label = "lock";
        action = "sleep 1; swaylock";
        text = "Lock";
        keybind = "l";
      }
      {
        label = "hibernate";
        action = "sleep 1; systemctl hibernate";
        text = "Hibernate";
        keybind = "h";
      }
    ];
  };

  programs.swaylock = {
    enable = true;
    package = pkgs.swaylock-effects;
    settings = {
      daemonize = true;
      show-failed-attempts = true;
      clock = true;
      indicator = true;
      indicator-radius = 100;
      indicator-thickness = 7;
      grace = 0;
      fade-in = 0;
      font = "JetBrainsMono Nerd Font";
      image = "/var/lib/sddm-sync/wallpaper";
      scaling = "fill";
      effect-blur = "7x5";
      effect-vignette = "0.5:0.5";
      color = "1e1e2e";
      ring-color = "89b4fa";
      inside-color = "1e1e2ecc";
      text-color = "cdd6f4";
      key-hl-color = "a6e3a1";
      bs-hl-color = "f38ba8";
      ring-ver-color = "89b4fa";
      inside-ver-color = "1e1e2ecc";
      text-ver-color = "cdd6f4";
      ring-wrong-color = "f38ba8";
      inside-wrong-color = "1e1e2ecc";
      text-wrong-color = "f38ba8";
      ring-clear-color = "f9e2af";
      inside-clear-color = "1e1e2ecc";
      text-clear-color = "cdd6f4";
      line-color = "00000000";
      separator-color = "00000000";
    };
  };

  services.swaync = {
    enable = true;
    style = ''
      @import "colors.css";

      * {
        font-family: "JetBrainsMono Nerd Font", monospace;
        font-size: 13px;
        box-shadow: none;
      }

      .control-center {
        background: @cc-bg;
        border: 1px solid @border-color;
        border-radius: 16px;
        padding: 12px;
      }

      .control-center-list {
        background: transparent;
      }

      .floating-notifications {
        background: transparent;
      }

      .notification-row {
        outline: none;
        margin: 6px 12px;
      }

      .notification {
        background: @noti-bg;
        border: 1px solid alpha(@border-color, 0.4);
        border-radius: 16px;
        padding: 10px;
        transition: all 0.2s ease-in-out;
      }

      .notification:hover {
        background: @noti-bg-hover;
        border-color: @accent-color;
      }

      .notification-content {
        color: @text-color;
      }

      .notification-default-action {
        color: @text-color;
      }

      .notification-action {
        color: @text-color;
        border: 1px solid @border-color;
        border-radius: 8px;
        background: alpha(@noti-bg-hover, 0.8);
      }

      .notification-action:hover {
        background: alpha(@accent-color, 0.3);
      }

      .close-button {
        color: @text-color;
        border-radius: 8px;
        background: transparent;
      }

      .close-button:hover {
        color: @accent-color;
      }

      .widget-title {
        color: @text-color;
        font-weight: bold;
        font-size: 15px;
        margin: 6px;
      }

      .widget-title > button {
        color: @text-color;
        border: 1px solid alpha(@border-color, 0.5);
        border-radius: 8px;
        padding: 4px 8px;
        background: alpha(@noti-bg, 0.6);
      }

      .widget-title > button:hover {
        background: alpha(@accent-color, 0.25);
        color: @accent-color;
      }

      .widget-dnd {
        margin: 6px;
        border-radius: 8px;
        background: alpha(@noti-bg, 0.6);
        color: @text-color;
        padding: 6px 10px;
      }

      .widget-dnd > switch {
        border-radius: 8px;
        background: alpha(@noti-bg-hover, 0.8);
        border: 1px solid alpha(@border-color, 0.5);
      }

      .widget-dnd > switch:checked {
        background: @accent-color;
      }

      .widget-mpris {
        background: alpha(@noti-bg, 0.8);
        border: 1px solid alpha(@border-color, 0.3);
        border-radius: 8px;
        padding: 10px;
        margin: 6px;
        color: @text-color;
      }

      .widget-volume,
      .widget-backlight {
        background: alpha(@noti-bg, 0.6);
        border: 1px solid alpha(@border-color, 0.25);
        border-radius: 8px;
        padding: 8px;
        margin: 6px;
        color: @text-color;
      }
    '';
    settings = {
      positionX = "right";
      positionY = "top";
      control-center-margin-top = 10;
      control-center-margin-bottom = 10;
      control-center-margin-right = 10;
      control-center-margin-left = 10;
      notification-icon-size = 64;
      notification-body-image-height = 100;
      notification-body-image-width = 200;
      timeout = 10;
      timeout-low = 5;
      timeout-critical = 0;
      fit-to-screen = false;
      control-center-width = 400;
      control-center-height = 600;
      notification-window-width = 450;
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      transition-time = 200;
      hide-on-clear = false;
      hide-on-action = true;
      script-fail-notify = true;
      widgets = [
        "title"
        "mpris"
        "volume"
        "backlight"
        "dnd"
        "notifications"
      ];
      widget-config = {
        title = {
          text = "Notifications 🍃";
          clear-all-button = true;
          button-text = "󰆴";
        };
        dnd = {
          text = "Do Not Disturb";
        };
        label = {
          max-lines = 1;
          text = "Notifications 🍃";
        };
        mpris = {
          image-size = 96;
          image-radius = 7;
        };
        volume = {
          label = "󰕾";
        };
        backlight = {
          label = "󰃟";
        };
      };
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "${pkgs.procps}/bin/pidof swaylock || ${config.programs.swaylock.package}/bin/swaylock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
        inhibit_sleep = 3;
      };
      listener = [
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 600;
          on-timeout = "${pkgs.hyprland}/bin/hyprctl dispatch dpms off";
          on-resume = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
        }
      ];
    };
  };

  services.wayvnc = lib.mkIf (osConfig.myPlatform.services.wayvnc.enable or false) {
    enable = true;
    autoStart = false;
    settings = {
      address = osConfig.myPlatform.services.wayvnc.bindAddress or "127.0.0.1";
      port = 5900;
    };
  };
}
