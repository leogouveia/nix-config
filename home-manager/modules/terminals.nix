{ pkgs, inputs, ... }:

{
  home.packages = [
    pkgs.ptyxis
    inputs.boxxy.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # O yadm gerencia ~/.config/ghostty/config.ghostty.
  programs.ghostty = {
    enable = true;
    package = inputs.ghostty-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
