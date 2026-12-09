{
  config,
  lib,
  pkgs,
  ...
}:

let
  nixConfig = lib.escapeShellArg config.local.paths.nixConfig;
  distroboxHomes = lib.escapeShellArg config.local.paths.distroboxHomes;
  commandGuide = lib.escapeShellArg "${../../docs/comandos.md}";
  nix-auth = pkgs.writeShellApplication {
    name = "nix-auth";

    runtimeInputs = [
      pkgs.gh
    ];

    text = ''
      token="$(gh auth token --hostname github.com)"

      export NIX_CONFIG="''${NIX_CONFIG:-}
      access-tokens = github.com=$token"

      exec "$@"
    '';
  };
in
{
  # Instala os comandos no PATH para uso em qualquer shell.
  home.packages = [
    (pkgs.writeShellApplication {
      name = "hmhelp";
      runtimeInputs = [ pkgs.coreutils ];
      text = ''
        # Lê a mesma referência publicada no repositório.
        exec cat -- ${commandGuide}
      '';
    })

    (pkgs.writeShellApplication {
      name = "hmup";
      runtimeInputs = [ nix-auth ];

      text = ''
        if [[ $# -eq 1 && $1 == --help ]]; then
          printf '%s\n' 'Uso: hmup [input ...]' \
            'Atualiza todos os inputs do flake, ou apenas os informados, e ativa o Home Manager.'
          exit 0
        fi

        # Atualiza os inputs com autenticação no GitHub.
        nix-auth nix flake update --flake "${nixConfig}" --refresh "$@"

        # Ativa a configuração somente se a atualização for bem-sucedida.
        exec nix-auth home-manager switch --flake "${nixConfig}"
      '';
    })

    (pkgs.writeShellApplication {
      name = "boxcreate";
      runtimeInputs = [ pkgs.coreutils ];
      text = ''
        if [[ $# -eq 1 && $1 == --help ]]; then
          printf 'Uso: boxcreate <nome> <imagem>\nDiretório dos containers: %s\n' ${distroboxHomes}
          exit 0
        fi

        if [[ $# -ne 2 ]]; then
          printf 'Uso: boxcreate <nome> <imagem>\n' >&2
          exit 1
        fi

        # O nome também é usado como componente do caminho do diretório pessoal.
        case "$1" in
          "" | -* | . | .. | */*)
            printf 'Nome de container inválido: %s\n' "$1" >&2
            exit 1
            ;;
        esac

        box_home=${distroboxHomes}/"$1"
        mkdir -p -- "$box_home"
        exec distrobox create --name "$1" --image "$2" --home "$box_home"
      '';
    })

    (pkgs.writeShellApplication {
      name = "appsrefresh";
      runtimeInputs = [ pkgs.coreutils ];
      text = ''
        # A criação e remoção do lançador notificam o monitor de arquivos do GNOME.
        applications_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/applications"
        mkdir -p -- "$applications_dir"
        refresh_file="$(mktemp -- "$applications_dir/.refresh.XXXXXXXX.desktop")"
        rm -- "$refresh_file"
      '';
    })

  ];
}
