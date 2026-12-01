{ pkgs, ... }:

{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Leonardo de Albuquerque Gouveia";
        email = "leogouv@gmail.com";
      };

      init.defaultBranch = "main";

      user.signingkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMFGnQHEifnSQ2qjDF2e0sHcjcOQUAeu4D8oy1o7bHsg";

      gpg = {
        format = "ssh";
        ssh.program = "${pkgs._1password-gui}/bin/op-ssh-sign";
      };

      commit.gpgsign = true;
      tag.gpgsign = true;
    };
  };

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
        # Manter o arquivo privado legado como opção até validar o 1Password.
        IdentityFile = [
          "~/.ssh/id_ed25519_oracle.pub"
          "~/.ssh/id_ed25519_oracle"
        ];
        IdentitiesOnly = true;
      };

      "*".IdentityAgent = "~/.1password/agent.sock";
    };
  };

  # Chave pública da "GitHub SSH" do 1Password (não é segredo)
  home.file.".ssh/github.pub".text =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPX5g6MxbipbOQoQ60GVT1AtZ6EkFV20UAXgSzwZ/H1L";

  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
    };
  };

  xdg.configFile."1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    item = "thtsysqacs6n3ln6prpy2xgfoe"
    vault = "2yqmvubyvgxe7u5sd6vyhc2bzi"
    # GitHub Commit Signing
    [[ssh-keys]]
    item = "5gp7w2ogtc52nq2mcvtw2g6luu"
    vault = "2yqmvubyvgxe7u5sd6vyhc2bzi"
  '';
}
