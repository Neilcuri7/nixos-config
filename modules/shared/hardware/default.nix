{ config, lib, pkgs, ... }:

{
  options.myPlatform.hardware = {
    bluetooth.enable = lib.mkEnableOption "Bluetooth Support";
    pipewire.enable = lib.mkEnableOption "Pipewire Audio";
    power.profile = lib.mkOption {
      type = lib.types.enum [ "none" "tlp" "ppd" ];
      default = "none";
      description = "Power management backend (none, tlp, or power-profiles-daemon)";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf config.myPlatform.hardware.bluetooth.enable {
      hardware.bluetooth.enable = true;
      services.blueman.enable = true;
    })

    (lib.mkIf config.myPlatform.hardware.pipewire.enable {
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
    })

    (lib.mkIf (config.myPlatform.hardware.power.profile == "tlp") {
      services.tlp.enable = true;
      services.upower.enable = true;
    })

    (lib.mkIf (config.myPlatform.hardware.power.profile == "ppd") {
      services.power-profiles-daemon.enable = true;
      services.upower.enable = true;
    })
  ];
}
