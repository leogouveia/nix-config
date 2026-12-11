{ config, pkgs, ... }:

{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Leonardo de Albuquerque Gouveia";
        email = "dev@leogouveia.com";
        signingkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMFGnQHEifnSQ2qjDF2e0sHcjcOQUAeu4D8oy1o7bHsg";
      };

      init.defaultBranch = "main";

      gpg = {
        format = "ssh";
        ssh = {
          program = "${pkgs._1password-gui}/bin/op-ssh-sign";
          allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
        };
      };

      commit.gpgsign = true;
      tag.gpgsign = true;
    };
  };

  # Assinantes confiáveis para verificação local
  xdg.configFile."git/allowed_signers".text = ''
    dev@leogouveia.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMFGnQHEifnSQ2qjDF2e0sHcjcOQUAeu4D8oy1o7bHsg
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        IdentityFile = "~/.ssh/github.pub";
        IdentitiesOnly = true;
      };

      oracle = {
        HostName = "150.136.210.86";
        User = "ubuntu";

        # Seleciona a chave pública cujo par privado está no 1Password.
        # Não é necessário manter uma chave privada no sistema de arquivos.
        IdentityFile = "~/.ssh/oci.pub";

        IdentitiesOnly = true;
      };

      "*".IdentityAgent = "~/.1password/agent.sock";
    };
  };

  # Chave pública da "GitHub SSH" do 1Password (não é segredo)
  home.file.".ssh/github.pub".text =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPX5g6MxbipbOQoQ60GVT1AtZ6EkFV20UAXgSzwZ/H1L";

  # Pública da chave OCI; a privada permanece no 1Password.
  home.file.".ssh/oci.pub".text = ''
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPSf9oO9EXWeGchv+E/gnhufKHYqdwicLbeOnZgfw9nu
  '';

  programs.gh = {
    enable = true;

    settings = {
      git_protocol = "ssh";
    };
  };

  # Configuração do agente SSH do 1Password
  xdg.configFile."1Password/ssh/agent.toml".text = ''
    # GitHub Authentication
    [[ssh-keys]]
    item = "thtsysqacs6n3ln6prpy2xgfoe"
    vault = "2yqmvubyvgxe7u5sd6vyhc2bzi"
    # GitHub Commit Signing
    [[ssh-keys]]
    item = "5gp7w2ogtc52nq2mcvtw2g6luu"
    vault = "2yqmvubyvgxe7u5sd6vyhc2bzi"
    # Autenticação na VM OCI.
    [[ssh-keys]]
    item = "7ingo2n43dhybmf4frdpal4rmu"
    vault = "2yqmvubyvgxe7u5sd6vyhc2bzi"
  '';
}
