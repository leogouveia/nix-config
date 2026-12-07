# Teste do Hyprland no se4n-nixos (usuário descartável)

Objetivo: testar o Hyprland sem tocar no GNOME nem no ~ do leogouveia.
Regra de ouro: NUNCA entrar no Hyprland com o usuário leogouveia durante o teste.

## 0. Rede de segurança (como leogouveia, no GNOME)

    dconf dump / > ~/gnome-dconf-backup.ini
    sudo btrfs subvolume snapshot -r /home /.snapshots/home-pre-hyprland

(Se o snapshot reclamar, pule; o backup do dconf já cobre o GNOME.)

## 1. Módulo hosts/se4n-nixos/modules/hyprland.nix

    { pkgs, ... }:
    {
      programs.hyprland = { enable = true; xwayland.enable = true; };

      # Usuário descartável: o Hyprland nunca toca no seu ~
      users.users.hyprtest = {
        isNormalUser = true;
        description = "Teste Hyprland";
        initialPassword = "hyprtest";
      };

      environment.systemPackages = with pkgs; [ kitty wofi ];
    }

Adicionar ./modules/hyprland.nix nos imports do configuration.nix.
NÃO usar environment.sessionVariables (vazaria pro GNOME).

## 2. Aplicar sem compromisso

Rebuild do jeito de sempre, mas com `test` no lugar de `switch`.
`test` ativa agora e não cria entrada de boot: reboot = volta ao estado anterior.

## 3. Antes de sair do GNOME

    cp ~/nix-config/docs/hyprland-teste.md /tmp/

## 4. Entrar

GDM -> usuário "Teste Hyprland" -> engrenagem (canto inferior direito) -> Hyprland
Senha: hyprtest

Config padrão gerada na 1ª vez:
- SUPER+Q  abre o kitty
- SUPER+M  sai da sessão
- SUPER+R  launcher (se configurado)

Ler este guia no kitty:

    less /tmp/hyprland-teste.md

## 5. Ajustes NVIDIA e teclado (dentro do hyprtest)

    Hyprland --version

### 0.57+ (Lua): editar ~/.config/hypr/hyprland.lua e adicionar

    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NIXOS_OZONE_WL", "1")
    hl.config({ input = { kb_layout = "us", kb_variant = "intl" } })

### Abaixo de 0.57 (.conf): editar ~/.config/hypr/hyprland.conf

    env = LIBVA_DRIVER_NAME,nvidia
    env = __GLX_VENDOR_LIBRARY_NAME,nvidia
    env = NIXOS_OZONE_WL,1
    input {
        kb_layout = us
        kb_variant = intl
    }

Aplicar:

    hyprctl reload

Se o cursor sumir/piscar:
- Lua:   hl.config({ cursor = { no_hardware_cursors = true } })
- .conf: cursor { no_hardware_cursors = true }

Editor disponível sem instalar nada: `nano` (Ctrl+O salva, Ctrl+X sai).

## 6. Não fazer no hyprtest

- Não instalar nwg-look, qt5ct/qt6ct ou ferramentas de tema.
- Não mexer em nada fora de /home/hyprtest.

## 7a. Desistir

1. Tirar o import do hyprland.nix do configuration.nix.
2. Rebuild com `switch` (ou só reiniciar, se nunca deu `switch` com o Hyprland).
3. Limpar o que sobra fora do Nix:

       sudo rm -rf /home/hyprtest /var/lib/AccountsService/users/hyprtest
       sudo nix-collect-garbage -d

(O NixOS remove o usuário sozinho, porque ele era declarativo.)

## 7b. Gostou

Trocar `test` por `switch`, levar a config do Hyprland pro home-manager e só
então pensar em usar com o leogouveia.

## Emergência no GNOME

    dconf load / < ~/gnome-dconf-backup.ini
