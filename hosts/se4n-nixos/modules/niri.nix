{ lib, pkgs, ... }:

{
  # Registra a sessão niri no GDM. Cada usuário usa seu próprio ~/.config/niri.
  programs.niri.enable = true;

  # O módulo do niri fixa a sessão padrão do GDM, e qualquer valor faz o GDM
  # ignorar a última sessão escolhida. Nulo mantém o comportamento anterior.
  services.displayManager.defaultSession = lib.mkForce null;

  # O niri inicia o xwayland-satellite sozinho quando ele está no PATH.
  environment.systemPackages = [ pkgs.xwayland-satellite ];
}
