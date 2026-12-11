{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    ptyxis
    fd
    bat
    inputs.boxxy.packages.${stdenv.hostPlatform.system}.default
  ];

  # O yadm gerencia ~/.config/ghostty/config.ghostty.
  programs.ghostty = {
    enable = true;
    package = inputs.ghostty-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
