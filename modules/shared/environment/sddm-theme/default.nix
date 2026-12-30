{ stdenvNoCC }:

stdenvNoCC.mkDerivation {
  pname = "sddm-minimal-left";
  version = "1.0";
  src = ./.;

  installPhase = ''
    mkdir -p $out/share/sddm/themes/minimal-left
    cp $src/Main.qml $out/share/sddm/themes/minimal-left/
    cp $src/metadata.desktop $out/share/sddm/themes/minimal-left/
    cp $src/theme.conf $out/share/sddm/themes/minimal-left/
    cp ${../../assets/wallpapers/angel.jpg} $out/share/sddm/themes/minimal-left/fallback.jpg
  '';
}
