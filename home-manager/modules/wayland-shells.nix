{ config, pkgs, ... }:

{
  home.packages = [ pkgs.ironbar ];

  # Os SVGs continuam junto aos dotfiles do Hyprland, gerenciados pelo yadm.
  xdg.dataFile."hypr-ironbar/layouts".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.xdg.configHome}/hypr/ironbar/assets/layouts";
}
