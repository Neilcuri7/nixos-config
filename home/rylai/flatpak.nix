{ ... }:

{
  # Declarative Flatpak overrides for untrusted apps & downloads.
  # Note: Flatpak 1.18+ supports `devices=!all;dri;input;` so Bottles retains GPU
  # and gamepad support without exposing /dev/uinput or arbitrary host devices.
  home.file = {
    ".local/share/flatpak/overrides/com.usebottles.bottles".text = ''
      [Context]
      shared=!network;
      devices=!all;dri;input;
      filesystems=!host;!home;!xdg-download;/home/rylai/Games;/mnt/storage/games/bottles-library/Z;/mnt/storage/bottles-sandbox:rw;
    '';

    ".local/share/flatpak/overrides/org.telegram.desktop".text = ''
      [Context]
      filesystems=!host;!home;!xdg-download;/mnt/storage/quarantine:rw;
    '';

    ".local/share/flatpak/overrides/org.qbittorrent.qBittorrent".text = ''
      [Context]
      filesystems=!host;!home;!xdg-download;/home/rylai/Downloads/qBit:rw;/mnt/storage/quarantine:rw;
    '';
  };
}
