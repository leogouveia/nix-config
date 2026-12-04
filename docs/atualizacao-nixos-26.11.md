# Atualizar o NixOS e o Home Manager para 26.11

Este guia cobre o host `se4n-nixos2` e a configuração do Home Manager de `leogouveia`. Execute os comandos no terminal do host. O NixOS 26.11 chama-se Zokor. [Anúncios oficiais do NixOS](https://discourse.nixos.org/c/announcements/nixos-releases/29)

## 1. Confira a versão de partida

Em 3 de dezembro de 2026, o sistema estava em `26.05.20261202.02c2b5b` e o canal local de root em `26.05.15522.8c5f4a7eea85`. O [lock do host](../hosts/se4n-nixos2/flake.lock) fixava o Nixpkgs em `02c2b5b48355`. O [lock da raiz](../flake.lock) fixava o Nixpkgs em `8c5f4a7eea85` e o Home Manager em `8427ce843886`, da branch `release-26.05`.

```bash
nixos-version
sudo nix-channel --list
readlink -f /etc/nixos
sudo nixos-rebuild list-generations
home-manager generations
```

Anote a geração do sistema e o caminho da geração do Home Manager que você usa agora. Guarde um backup dos dados importantes e um ponto de restauração dos dois `flake.nix` e dos dois `flake.lock`. Preserve as gerações anteriores até terminar de testar.

Leia as notas de versão antes do upgrade. Este host usa GNOME e habilita o Podman. Se você depende de containers locais, confira as mudanças do Podman e preserve os dados dos volumes. [Notas do NixOS 26.11](https://nixos.org/manual/nixos/unstable/release-notes.html) · [Módulo do Podman](../hosts/se4n-nixos2/modules/podman.nix)

## 2. Altere as referências dos flakes

| Arquivo | Input | Referência atual | Nova referência |
| --- | --- | --- | --- |
| [Flake do host](../hosts/se4n-nixos2/flake.nix) | `nixpkgs` | `nixos-26.05` | `nixos-26.11` |
| [Flake da raiz](../flake.nix) | `nixpkgs` | `nixos-26.05` | `nixos-26.11` |
| [Flake da raiz](../flake.nix) | `home-manager` | `release-26.05` | `release-26.11` |

Edite apenas as referências desse quadro. Preserve `system.stateVersion = "26.05"` em [configuration.nix](../hosts/se4n-nixos2/configuration.nix) e `home.stateVersion = "26.05"` em [home.nix](../home-manager/home.nix), pois esses valores selecionam padrões de compatibilidade da instalação. [Manual do NixOS](https://nixos.org/manual/nixos/stable/#sec-upgrading) · [Releases do Home Manager](https://github.com/nix-community/home-manager#releases)

## 3. Atualize os locks e faça os builds

Rode primeiro o build do sistema. O prefixo `path:` usa os arquivos locais, inclusive edições ainda fora de um commit. O build pode baixar ou compilar pacotes e cria um link `result` no diretório atual.

```bash
cd "$HOME/nix-config/hosts/se4n-nixos2"
nix flake update nixpkgs --flake "path:$PWD"
sudo nixos-rebuild build --flake "path:$PWD#se4n-nixos2"
./result/sw/bin/nixos-version
```

A versão do build deve começar com `26.11`. Em seguida, atualize o lock da raiz e compile a configuração do usuário.

```bash
cd "$HOME/nix-config"
nix flake update nixpkgs home-manager --flake "path:$PWD"
home-manager build --flake "path:$PWD#leogouveia"
```

Se algum build falhar, corrija o erro e repita o build correspondente antes de ativar. Revise as mudanças nos locks com `git diff` e confira se os inputs principais apontam para as branches do passo 2.

## 4. Ative e teste

Com os dois builds concluídos, ative o sistema com sudo e o Home Manager com seu usuário.

```bash
sudo nixos-rebuild switch --flake "path:$HOME/nix-config/hosts/se4n-nixos2#se4n-nixos2"
home-manager switch --flake "path:$HOME/nix-config#leogouveia"

nixos-version
home-manager generations
```

Confirme que a versão ativa começa com `26.11` e que apareceu uma geração nova do Home Manager. Reinicie para carregar o kernel atualizado. Depois do login, confira a sessão GNOME, os atalhos que você usa e, se aplicável, os containers com `podman ps -a`.

## 5. Atualize o canal de root se você ainda o usa

Os builds dos passos anteriores usam os locks dos flakes. O canal de root é atualizado separadamente. Se você ainda usa ferramentas que leem o canal `nixos`, atualize-o depois de validar o sistema.

```bash
sudo nix-channel --add https://channels.nixos.org/nixos-26.11 nixos
sudo nix-channel --update nixos
sudo nix-channel --list
```

Para reconstruir a partir do lock do host, continue passando `--flake` explicitamente. Os aliases `nixbuild`, `nixswitch` e `nixupdate` hoje chamam o rebuild sem essa opção. [Referência de comandos locais](comandos.md)

## Voltar para a geração anterior

Se o sistema ainda inicializa e a geração imediatamente anterior é a que você quer recuperar, rode `sudo nixos-rebuild switch --rollback`. Se o login ou o boot falhar, selecione a geração anterior no menu do systemd-boot. Reinicie se precisar voltar também ao kernel anterior.

Para restaurar o Home Manager, liste as gerações com `home-manager generations`. Copie o caminho completo da geração antiga que você anotou no passo 1 e execute o script `activate` daquele diretório como seu usuário.

```bash
/nix/store/<caminho-da-geracao-anterior>/activate
```

Substitua o caminho de exemplo pelo caminho real, incluindo o sufixo `-home-manager-generation`. Se for permanecer no 26.05, restaure também os quatro arquivos salvos no passo 1 antes de fazer outro rebuild. Se atualizou o canal de root, recadastre a URL do 26.05 e rode `sudo nix-channel --update nixos` para voltar a usar esse canal.
