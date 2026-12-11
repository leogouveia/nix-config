{ ... }:

{
  imports = [
    ./modules/packages.nix
    ./modules/git.nix
    ./modules/editors.nix
    ./modules/ia.nix
    ./modules/input.nix
    ./modules/langs.nix
    ./modules/gnome.nix
    ./modules/browsers.nix
    ./modules/apps.nix
    ./modules/multimedia.nix
    ./modules/flatpak.nix
    ./modules/nix-updater.nix
    ./modules/android.nix
    ./modules/development.nix
    # Aliases, scripts, shells e integração dos terminais com a sessão gráfica.
    ./modules/shell.nix
    ./modules/scripts.nix
    ./modules/fish.nix
    ./modules/zsh.nix
    ./modules/terminals.nix
    ./modules/mime.nix
    ./modules/nix-tools.nix
    ./modules/wayland-shells.nix
    ./modules/apps/vicinae.nix
    ./modules/gnome/boxxy.nix
  ];

  home = {
    username = "leogouveia";
    homeDirectory = "/home/leogouveia";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;
}
