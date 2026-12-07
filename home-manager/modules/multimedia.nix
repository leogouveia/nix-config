{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    celluloid
    decibels
    showtime
    spotdl
    vlc
    orchard
    ffmpeg-full
    # inputs.rishabh-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.stremio
  ];
}
