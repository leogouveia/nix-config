{ pkgs, ... }:

{
  # Registra a sessão Hyprland no GDM. Cada usuário usa seu próprio ~/.config/hypr.
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Terminal e lançador usados pelos atalhos da sessão.
  environment.systemPackages = with pkgs; [
    kitty
    wofi
  ];
}
