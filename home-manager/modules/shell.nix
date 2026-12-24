{ config, lib, ... }:

{
  # Caminhos compartilhados pelos aliases e pelos scripts instalados no PATH.
  options.local.paths = {
    nixConfig = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/nix-config";
      description = "Diretório do flake do Home Manager.";
    };

    distroboxHomes = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/Distrobox";
      description = "Diretório que contém os homes dos containers Distrobox.";
    };
  };

  config.home.shellAliases = {
    # sudoedit chama o editor como usuário e grava o arquivo com os privilégios necessários.
    ez = "SUDO_EDITOR='zeditor --wait' sudoedit";
    ec = "SUDO_EDITOR='code --wait' sudoedit";

    ghpub = "gh repo create --public --source=. --remote=origin --push";
    ghpriv = "gh repo create --private --source=. --remote=origin --push";

    # Atualiza somente as instalações Flatpak do usuário.
    fpupdate = "flatpak update --user";
  };
}
