# Backup e recuperação do sistema

Este guia cobre a recuperação do host `se4n-nixos` a partir do backup da Home feito pelo Pika Backup, em caso de perda do disco do sistema. Para uma instalação nova, sem backup, use [installation.md](installation.md).

> **Estado de validação.** Já foram testadas a extração de uma amostra do backup e a avaliação das configurações do NixOS e do Home Manager a partir da cópia restaurada. O roteiro completo ainda não foi executado. Ensaie-o em uma VM ou em um disco vazio antes de depender dele.

## O que volta e o que não volta

A configuração do sistema fica em `~/nix-config`, com `/etc/nixos` apontando para `~/nix-config/hosts/se4n-nixos`. Por isso o backup da Home inclui o necessário para reconstruir o NixOS.

| Item | Como volta |
| --- | --- |
| Arquivos pessoais, projetos e preferências | Backup do Pika |
| Sistema, drivers, serviços e boot | `nixos-install` com o `nix-config` restaurado |
| Pacotes e configurações de usuário | Home Manager |
| Aplicativos Flatpak declarados | Home Manager. Os dados em `~/.var/app` vêm do backup |
| Flatpaks instalados manualmente | Reinstalação manual, como Gabtag e Ringo Music |
| Arquivos de `~/Insync` | Novo download do OneDrive |
| Configuração do Insync | Refeita manualmente. Ver [Insync](#insync) |
| VMs em `~/VirtualBox VMs` | **Não voltam.** Exigem cópia separada |
| Containers e imagens Podman/Distrobox | Recriação. Os homes em `~/Distrobox` vêm do backup, exceto caches |
| Senha de login, redes Wi-Fi e pareamentos Bluetooth | Configuração manual, pois ficam fora da Home |

O repositório do GitHub sozinho não basta para o Home Manager. O `flake.nix` usa `path:/home/leogouveia/Projects/gnome/paperguide`, que precisa existir no disco.

## Preparação, antes de precisar

### Cópias e senhas

- [ ] Usar uma senha forte no repositório do Pika.
- [ ] Guardar fora do computador a senha do backup e o Emergency Kit do 1Password. As chaves SSH dependem do 1Password.
- [ ] Manter fora da Home qualquer exportação de senhas sem criptografia. Remover o arquivo da Home não o remove dos backups já feitos.
- [ ] Manter uma segunda cópia em um disco desconectado ou fora de casa. O disco `se4n-lx-bk` fica no mesmo computador e não protege contra roubo, surto elétrico ou ransomware.
- [ ] Copiar separadamente as VMs que não podem ser perdidas.

Para trocar um repositório por outro com senha nova, crie o novo, conclua um backup, teste a restauração e só então apague o anterior.

### Repositórios Git

- [ ] Enviar os commits pendentes do `nix-config`.
- [ ] Criar o primeiro commit e um remote para o `paperguide`.
- [ ] Conferir os demais projetos sem remote ou com commits locais.

### Exclusões do Pika

A regra abaixo exclui pastas chamadas `Insync` em qualquer nível, inclusive `~/.config/Insync` e `~/.local/share/Insync`:

```text
(^|/)(OneDrive|OneDriveOffline|OneDriveRclone|Insync)(/|$)
```

- [ ] Para incluir a configuração do Insync, substituí-la por:

```text
(^|/)(OneDrive|OneDriveOffline|OneDriveRclone)(/|$)
```

A pasta `~/Insync` continua excluída por outras regras.

- [ ] Excluir `~/.codex/.tmp`. São arquivos temporários que somavam 55 GB e mais da metade dos itens do backup em dezembro de 2026.

### Verificação periódica

- [ ] Conferir no Pika a data e o resultado do último backup.
- [ ] Restaurar alguns arquivos em uma pasta temporária e compará-los com os originais.
- [ ] Executar a verificação de integridade do repositório pelo Pika. Ela lê muitos dados e pode demorar.
- [ ] Consultar a saúde do disco.

```bash
sudo smartctl -H -A "$(findmnt -no SOURCE /mnt/se4n-lx-bk)"
```

## Recuperação

### 1. Iniciar pelo Live ISO

Use a ISO oficial do NixOS da **mesma versão do sistema**, atualmente 26.11, em modo UEFI e com rede. O `nixos-install` usa o canal da ISO. Não altere `system.stateVersion`, que registra a versão da instalação original.

Prefira o console, para evitar automontagens. Abra um shell de root e mantenha-o até o fim da instalação:

```bash
sudo -i
nix-shell -p git borgbackup
git clone https://github.com/leogouveia/nix-config.git /root/nix-config
cd /root/nix-config
```

Esse clone serve só para preparar o disco. A instalação usará a cópia restaurada.

### 2. Preparar o disco novo

> **Atenção.** Esta etapa apaga o disco escolhido inteiro. Confira modelo, tamanho e número de série para não selecionar o disco de backup ou o de outro sistema.

```bash
scripts/list-disks.sh
DISCO='/dev/disk/by-id/IDENTIFICADOR-CONFERIDO'
scripts/prepare-disk.sh --preview "$DISCO"
scripts/prepare-disk.sh "$DISCO"
findmnt --submounts --mountpoint /mnt
```

O script exige `/mnt` vazio e sem montagens. Monte o backup somente depois desta etapa. Os detalhes do layout estão em [installation.md](installation.md).

### 3. Montar o backup somente para leitura

```bash
mkdir -p /backup
mount -o ro,noload /dev/disk/by-uuid/268c6603-7107-4fa6-b08f-143f42efaa7d /backup
export REPO=/backup/Backups/se4n-nixos/Home/leogouveia
export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes
borg --bypass-lock list "$REPO"
```

O `--bypass-lock` é necessário porque a montagem é somente leitura. Use-o apenas enquanto nenhum outro programa estiver gravando no repositório. Se o backup estiver em outro disco, ajuste o UUID e o caminho.

Escolha o arquivo na lista. Normalmente é o último, mas prefira um anterior se o problema já existia no backup mais recente.

```bash
ARQUIVO='nixos-XXXXXXXX'
```

### 4. Restaurar a Home

O Borg guarda os caminhos como `home/leogouveia/...` e extrai no diretório atual. Execute a partir de `/mnt`:

```bash
cd /mnt
borg --bypass-lock extract --progress --numeric-ids \
  --exclude 'home/leogouveia/.config/autostart/insync.desktop' \
  --exclude 'home/leogouveia/.config/Insync' \
  --exclude 'home/leogouveia/.local/share/Insync' \
  --exclude 'home/leogouveia/.codex/.tmp' \
  "$REPO::$ARQUIVO"
```

As exclusões impedem que o Insync inicie com um estado antigo no primeiro login. Confira o resultado:

```bash
ls -ldn /mnt/home/leogouveia
ls /mnt/home/leogouveia/nix-config/hosts/se4n-nixos
ls /mnt/home/leogouveia/Projects/gnome/paperguide/flake.nix
```

O dono deve ser `1000` e o grupo `100`.

### 5. Atualizar a configuração de hardware

Os UUIDs do disco novo são diferentes. Gere o arquivo na cópia restaurada:

```bash
HOST=/mnt/home/leogouveia/nix-config/hosts/se4n-nixos
nixos-generate-config --root /mnt --show-hardware-config > /root/hardware-configuration.nix
diff -u "$HOST/hardware-configuration.nix" /root/hardware-configuration.nix
```

Confira os novos UUIDs, os subvolumes `@root`, `@home`, `@nix` e `@snapshots` e a ESP em `/boot`. Depois, substitua o arquivo:

```bash
install -o 1000 -g 100 -m 0644 /root/hardware-configuration.nix "$HOST/hardware-configuration.nix"
```

Revise também `configuration.nix`:

- Em `boot.loader.limine.extraEntries`, remova sistemas que não existem mais e confira os PARTUUIDs dos que restaram.
- Em `fileSystems."/mnt/se4n-lx-bk"`, ajuste o UUID se o disco de backup tiver mudado. A opção `nofail` permite iniciar sem ele.
- Se o hardware mudou, revise as opções da NVIDIA e os módulos do initrd.

### 6. Instalar o sistema

Aponte `NIXOS_CONFIG` para o repositório restaurado. A configuração usa `../../assets/avatar_profissional.png`, portanto copiar somente os arquivos do host para `/mnt/etc/nixos` faz a avaliação falhar.

```bash
NIXOS_CONFIG="$HOST/configuration.nix" nixos-install --root /mnt
nixos-enter --root /mnt -c 'passwd leogouveia'
```

Crie o link usado pelo `nixos-rebuild`. O destino é o caminho visto pelo sistema instalado, sem `/mnt`:

```bash
ls -ld /mnt/etc/nixos
ln -sT /home/leogouveia/nix-config/hosts/se4n-nixos /mnt/etc/nixos
```

Se `/mnt/etc/nixos` já existir, inspecione o conteúdo e renomeie-o antes de criar o link.

```bash
cd /
umount /backup
reboot
```

### 7. Aplicar o Home Manager

Entre como `leogouveia`. Se a sessão gráfica apresentar problemas por causa dos links ainda ausentes, use um TTY com `Ctrl+Alt+F3`.

A Home restaurada contém links para gerações do Nix que não existem no disco novo. Guarde os perfis antigos e aplique a configuração:

```bash
mv ~/.local/state/nix ~/.local/state/nix.antes-da-recuperacao
cd ~/nix-config
nix run github:nix-community/home-manager/release-26.11 -- switch --flake .#leogouveia -b antes-da-recuperacao
```

Arquivos comuns em conflito recebem o sufixo `.antes-da-recuperacao`. Encerre a sessão e entre novamente. Depois de validar tudo, a pasta de perfis antigos pode ser removida.

Os dotfiles e o repositório do yadm também vêm do backup, portanto não é preciso cloná-los novamente. Confira com `yadm status`.

### 8. Reconfigurar o restante

- [ ] Conectar ao Wi-Fi e parear os dispositivos Bluetooth.
- [ ] Entrar no 1Password e reativar o agente SSH e a integração com o CLI. Ver [primeiros-passos-nixos.md](primeiros-passos-nixos.md).
- [ ] Reinstalar os Flatpaks não declarados.
- [ ] Recriar os containers do Distrobox.
- [ ] Restaurar as VMs a partir da cópia separada.
- [ ] Abrir o Pika, conferir o repositório configurado e executar um backup manual.

Se o chaveiro do GNOME pedir a senha anterior, é porque a nova senha de login é diferente. Informe a antiga para desbloqueá-lo e altere-a no aplicativo Senhas e Chaves, se estiver instalado.

### Insync

> **Atenção.** Não inicie o Insync com bancos de dados antigos e a pasta `~/Insync` vazia. Ele pode interpretar os arquivos ausentes como apagados e propagar a exclusão ao OneDrive. Esse comportamento não foi testado, por isso o roteiro evita a situação.

1. Confira se `~/.config/Insync` e `~/.local/share/Insync` não foram restauradas.
2. Abra o Insync e entre novamente na conta.
3. Selecione as pastas, refaça as regras de exclusão e aguarde o download.
4. Reative a inicialização automática nas preferências do aplicativo.

Se precisar consultar a configuração antiga, extraia-a do backup para uma pasta separada, nunca para o local original. Ela só existe em backups feitos depois da correção da [regra de exclusão](#exclusões-do-pika).

## Conferência final

```bash
findmnt /
findmnt /home
findmnt /mnt/se4n-lx-bk
systemctl --failed
systemctl --user --failed
readlink /etc/nixos
sudo nixos-rebuild build
git -C ~/nix-config status
```

- [ ] Abrir arquivos de projetos, documentos e mídias.
- [ ] Reiniciar e testar cada entrada do menu de boot.
- [ ] Fazer commit do novo `hardware-configuration.nix`.
- [ ] Registrar aqui qualquer ajuste necessário no roteiro.

## Recuperar somente alguns arquivos

Com o sistema funcionando, abra o Pika, selecione o backup, entre em **Arquivos** e navegue pela data desejada. Copie os itens para uma pasta temporária e compare-os antes de substituir os atuais.

Se o problema for uma atualização do sistema, a Home não precisa ser restaurada. Escolha uma geração anterior no menu do Limine ou execute:

```bash
sudo nixos-rebuild switch --rollback
```
