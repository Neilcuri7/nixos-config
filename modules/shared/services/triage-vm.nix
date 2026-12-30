{ config, lib, pkgs, ... }:

let
  cfg = config.myPlatform.services.triageVm;
in
{
  options.myPlatform.services.triageVm = {
    enable = lib.mkEnableOption "Unprivileged KVM/QEMU + virt-manager stack for offline file detonation";
  };

  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;

    # Note: intentionally do NOT add users to the `libvirtd` group (root-equivalent).
    # Use unprivileged `qemu:///session` connections in virt-manager instead.
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };
  };
}
