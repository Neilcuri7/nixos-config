{ pkgs, lib, ... }:

let
  ffmpegSkillSrc = pkgs.fetchurl {
    url = "https://registry.npmjs.org/ffmpeg-skill/-/ffmpeg-skill-4.40.8.tgz";
    hash = "sha512-+tgfCoIHIFt0IMVw80O9qfV6o8fyhx1sjDHEyttxeVTzNslNlQwVMevjhWzorS2jGP4JvvyVvilPrG5jh8fbwg==";
  };

  ffmpegSkillPkg = pkgs.runCommand "ffmpeg-skill-4.40.8" { } ''
    mkdir -p "$out"
    tar -xzf "${ffmpegSkillSrc}" --strip-components=1 -C "$out"
  '';

  ffmpegSkillMcp = pkgs.writeShellScriptBin "ffmpeg-skill-mcp" ''
    export PATH="${lib.makeBinPath (with pkgs; [
      ffmpeg-full
      python3
      whisper-cpp
    ])}''${PATH:+:$PATH}"
    exec "${pkgs.python3}/bin/python3" "${ffmpegSkillPkg}/mcp/server.py" "$@"
  '';
in
{
  home.packages = [
    pkgs.ffmpeg-full
    ffmpegSkillMcp
  ];
}
