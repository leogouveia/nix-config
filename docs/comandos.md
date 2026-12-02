# Comandos locais

Execute `hmhelp` no terminal para consultar esta referência. Os comandos ficam disponíveis após aplicar a configuração do Home Manager.

## Home Manager

| Comando | O que faz |
| --- | --- |
| `hmsyntax` | Verifica a sintaxe de `home-manager/home.nix`. |
| `hmcheck` | Avalia a configuração do usuário sem fazer build. |
| `hmbuild` | Faz o build da configuração sem ativá-la. |
| `hmswitch` | Faz o build e ativa a configuração. |
| `hmup [input …]` | Atualiza os inputs do flake e, se a atualização passar, ativa a configuração. Use `hmup nixpkgs` para atualizar só esse input ou `hmup --help` para consultar a sintaxe. |
| `hmgens` | Lista as gerações do Home Manager. |
| `hmnews` | Mostra as novidades do Home Manager. |
| `hmsearch <termo>` | Busca pacotes na revisão do Nixpkgs fixada pelo flake. Exemplo `hmsearch ripgrep`. |
| `flakeupdate [input …]` | Atualiza os inputs em `flake.lock` sem ativar a configuração. |
| `flakeshow` | Mostra as saídas do flake. |
| `flakemetadata` | Mostra os metadados e as revisões dos inputs do flake. |

## NixOS e manutenção

| Comando | O que faz |
| --- | --- |
| `nixcheck` | Avalia a configuração do sistema a partir dos canais. |
| `nixbuild` | Faz o build da configuração do sistema sem ativá-la. |
| `nixswitch` | Faz o build, ativa a configuração do sistema e registra a geração para o próximo boot. |
| `nixboot` | Registra a configuração para o próximo boot sem ativá-la na sessão atual. |
| `nixupdate` | Atualiza os canais do sistema e aplica a configuração. |
| `nixdiff` | Compara o sistema em execução com o build apontado por `result` no diretório atual. |
| `nixgc` | Executa a coleta de lixo do Nix como usuário. |
| `nixgcsys` | Executa a coleta de lixo do Nix com `sudo`. |

## Aplicativos e containers

| Comando | O que faz |
| --- | --- |
| `fpupdate` | Atualiza as instalações Flatpak do usuário. |
| `appsrefresh` | Cria e remove um lançador temporário para provocar a atualização da grade de aplicativos do GNOME. Usa `$XDG_DATA_HOME/applications` ou, por padrão, `~/.local/share/applications`. |
| `boxcreate <nome> <imagem>` | Cria um Distrobox com diretório pessoal próprio em `~/Distrobox/<nome>` por padrão. Use `boxcreate --help` para consultar a sintaxe e o diretório configurado. |
| `ez <arquivo>` | Abre um arquivo com `sudoedit` usando o Zed. |
| `ec <arquivo>` | Abre um arquivo com `sudoedit` usando o VS Code. |

Para diagnosticar lançadores que continuam ausentes, consulte [as dicas do GNOME](tips.md#atualizar-a-grade-de-aplicativos-do-gnome-sem-reiniciar-a-sessão).
