# Configuração de sistema (NixOS) do host se4n-nixos.
# Referência das opções: `man configuration.nix` ou https://search.nixos.org/options

{
  config,
  pkgs,
  ...
}:

{
  # Partes da configuração separadas em arquivos próprios.
  imports = [
    ./hardware-configuration.nix # gerado pelo nixos-generate-config (discos, CPU)
    ./modules/fhs-compat.nix # expõe fontes, ícones e temas em /usr/share
    ./modules/fonts.nix # fontes instaladas no sistema
    ./modules/plymouth.nix # tela de boot animada
    ./modules/podman.nix # containers com Podman (compatível com Docker)
    ./modules/virtualbox.nix # VirtualBox
    ./modules/keyboard.nix # layout de teclado US internacional com ç
    ./modules/hyperland.nix # sessão Hyprland, selecionável no GDM
    ./modules/niri.nix # sessão niri, selecionável no GDM
  ];

  # Permitir pacotes proprietários
  nixpkgs.config.allowUnfree = true;

  services.espanso = {
    enable = true;
    package = pkgs.espanso-wayland;
  };

  # Opções de montagem dos subvolumes Btrfs.
  #   - compress=zstd: comprime os dados de forma transparente.
  #   - noatime: não grava a data de acesso a cada leitura, evitando escritas.
  fileSystems."/".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/home".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/nix".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/.snapshots".options = [
    "compress=zstd"
    "noatime"
  ];

  # Disco de backup (ext4).
  fileSystems."/mnt/se4n-lx-bk" = {
    device = "/dev/disk/by-uuid/268c6603-7107-4fa6-b08f-143f42efaa7d";
    fsType = "ext4";
    options = [
      "nofail" # o boot continua mesmo se o disco estiver ausente
      "x-gvfs-show" # mostra o disco no gerenciador de arquivos
    ];
  };

  # Shell de resgate no initrd. Sem isto o /etc/shadow do initrd é
  # "root:*" e uma falha de initrd deixa a máquina sem nenhum acesso.
  # Acesso não autenticado, exige acesso físico ao console.
  boot.initrd.systemd.emergencyAccess = false;

  # Bootloader Limine (UEFI).
  boot.loader.limine = {
    enable = true;
    # Quantidade de gerações do NixOS mantidas no menu de boot, para rollback.
    maxGenerations = 10;

    # Chainload dos outros sistemas, cada um na sua própria partição EFI.
    # Sintaxe conferida no CONFIG.md da tag v12.5.2 e nos símbolos do
    # BOOTX64.EFI instalado (limine 12.5.2):
    #   protocol: efi            -> aliases "uefi" e "efi_chainload"
    #   path:                    -> alias "image_path"
    #   uuid(...) / guid(...)    -> casa UUID de filesystem OU GUID de
    #                               partição GPT, em namespace unificado
    # Os valores abaixo são os PARTUUID (GUID de partição GPT) das ESPs.
    # Isto só escreve na ESP do NixOS; nada é alterado nas ESPs alheias.
    extraEntries = ''
      /Windows Boot Manager
          protocol: efi
          path: uuid(2c4e5de9-d219-444b-bbc2-5e9fe3ffe60d):/EFI/Microsoft/Boot/bootmgfw.efi

      /Fedora
          protocol: efi
          path: uuid(55208c40-a4a8-40ba-943f-2b4053b465f9):/EFI/fedora/shimx64.efi
    '';
    # Pré-seleciona no menu a última entrada escolhida.
    extraConfig = ''
      remember_last_entry: yes
    '';
  };

  # Permite registrar a entrada do bootloader na NVRAM da UEFI.
  boot.loader.efi.canTouchEfiVariables = true;

  # Nome da máquina na rede.
  networking.hostName = "se4n-nixos";

  # Gerencia Wi-Fi e rede cabeada (pela interface gráfica, nmcli ou nmtui).
  networking.networkmanager.enable = true;

  # Fuso horário de Brasília
  time.timeZone = "America/Sao_Paulo";

  # Formatos regionais (data, moeda, números) em português do Brasil,
  # com as mensagens e a interface dos programas em inglês.
  i18n = {
    defaultLocale = "pt_BR.UTF-8";
    extraLocaleSettings = {
      LC_MESSAGES = "en_US.UTF-8";
      LANGUAGE = "en_US:en";
    };
  };

  # Console de texto (TTY)
  console = {
    font = "Lat2-Terminus16";
    # Usa no TTY o mesmo layout de teclado definido em ./modules/keyboard.nix.
    useXkbConfig = true;
  };

  # Servidor gráfico X11 e suas configurações (teclado, driver de vídeo).
  services.xserver.enable = true;

  # GDM é a tela de login; GNOME é o ambiente de desktop.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Serviço D-Bus que guarda os dados das contas de usuário, como o avatar.
  services.accounts-daemon.enable = true;

  # Define a foto de perfil (tela de login e GNOME) a cada boot, chamando o
  # accounts-daemon via D-Bus. A chamada a FindUserById faz o daemon carregar
  # o usuário antes de SetIconFile.
  systemd.services.gnome-user-avatar = {
    description = "Configurar o avatar de leogouveia no GNOME";
    wantedBy = [ "multi-user.target" ]; # executa durante o boot
    requires = [ "accounts-daemon.service" ];
    after = [ "accounts-daemon.service" ];
    serviceConfig.Type = "oneshot"; # roda uma vez e termina

    script = ''
      uid="$(${pkgs.coreutils}/bin/id -u leogouveia)"
      busctl=${pkgs.systemd}/bin/busctl

      "$busctl" --system call \
        org.freedesktop.Accounts /org/freedesktop/Accounts \
        org.freedesktop.Accounts FindUserById x "$uid" >/dev/null

      "$busctl" --system call \
        org.freedesktop.Accounts "/org/freedesktop/Accounts/User$uid" \
        org.freedesktop.Accounts.User SetIconFile \
        s "${../../assets/avatar_profissional.png}"
    '';
  };

  # Impressão via CUPS — Epson EcoTank L3250 (ESC/P-R)
  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr ];
  };

  # Áudio com PipeWire.
  # O rtkit concede prioridade de tempo real ao áudio, evitando falhas no som.
  security.rtkit.enable = true;

  # Desligado porque o PipeWire substitui o PulseAudio.
  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true; # compatibilidade com aplicativos ALSA
    alsa.support32Bit = true; # inclusive os de 32 bits
    pulse.enable = true; # compatibilidade com aplicativos PulseAudio
  };

  # Bluetooth (pilha BlueZ).
  hardware.bluetooth.enable = true;

  # NVIDIA RTX 3080 Ti
  # Usa o driver da NVIDIA em vez do nouveau.
  services.xserver.videoDrivers = [ "nvidia" ];

  # Aceleração gráfica (OpenGL, Vulkan).
  hardware.graphics.enable = true;

  hardware.nvidia = {
    # Kernel mode setting, necessário para sessões Wayland.
    modesetting.enable = true;
    # Módulos de kernel abertos da NVIDIA (o restante do driver é proprietário).
    open = true;
    # Salva a memória de vídeo ao suspender, evitando falhas gráficas ao voltar.
    powerManagement.enable = true;
    # Diretório do arquivo temporário onde essa memória é salva (padrão: /tmp).
    moduleParams.nvidia.NVreg_TemporaryFilePath = "/var/tmp";
    # Instala o painel gráfico nvidia-settings.
    nvidiaSettings = true;
    # Versão estável do driver, compilada para o kernel em uso.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Carrega o driver já no initrd, para o vídeo funcionar desde o início do boot.
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_drm"
  ];

  # Virtualização com QEMU/KVM
  virtualisation.libvirtd.enable = true; # serviço que gerencia as VMs
  programs.virt-manager.enable = true; # interface gráfica para o libvirt
  # VirtualBox: ver ./modules/virtualbox.nix

  # Conta de usuário. A senha é definida com `passwd`.
  users.users.leogouveia = {
    isNormalUser = true;
    description = "Leonardo"; # nome exibido na tela de login
    extraGroups = [
      "networkmanager" # alterar configurações de rede
      "wheel" # usar sudo
      "libvirtd" # gerenciar VMs sem senha de administrador
      "kvm" # acessar a virtualização por hardware
      "i2c" # acessar o barramento I2C (ver hardware.i2c)
    ];
    shell = pkgs.fish; # shell de login
  };

  # Servidor SSH, para acesso remoto a esta máquina. A porta 22 é aberta no
  # firewall automaticamente e o login por senha é permitido (padrão).
  # services.openssh = {
  #   enable = true;
  # };

  # Guarda uma cópia deste arquivo em /run/current-system/configuration.nix,
  # útil caso o original seja apagado. Os arquivos importados não são copiados.
  system.copySystemConfiguration = true;

  # Versão do NixOS da instalação original, usada para manter a compatibilidade
  # com dados existentes (ex.: bancos de dados). NÃO alterar ao atualizar o
  # sistema; não define a versão dos pacotes.
  system.stateVersion = "26.05";

  # Habilita a nova CLI `nix` e o suporte a flakes.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # 1Password — aplicativo, CLI e integração com navegadores
  programs._1password.enable = true; # CLI `op`
  programs._1password-gui = {
    enable = true;
    # Usuários que podem desbloquear o 1Password com a autenticação do sistema.
    polkitPolicyOwners = [ "leogouveia" ];
  };

  # Autoriza o Zen Browser, que o 1Password não reconhece por padrão, a se
  # conectar ao aplicativo pela extensão.
  environment.etc."1password/custom_allowed_browsers" = {
    text = ''
      .zen-wrapped
      zen
    '';
    mode = "0755";
  };

  # Ferramentas administrativas, disponíveis para todos os usuários.
  environment.systemPackages = with pkgs; [
    btrfs-progs # administração de volumes Btrfs
    smartmontools # saúde dos discos (smartctl)
    system-config-printer # interface para configurar impressoras
    usbutils # lsusb
    dmidecode # informações de BIOS e hardware
    efibootmgr # entradas de boot da UEFI
    ethtool # diagnóstico de placas de rede
    pciutils # lspci
    lshw # inventário de hardware
    gjs # JavaScript do GNOME, para scripts e extensões
  ];

  # Não instala o navegador padrão do GNOME (Epiphany).
  environment.gnome.excludePackages = [ pkgs.epiphany ];

  # Atualizações de firmware
  services.fwupd.enable = true;

  programs.firefox.enable = true; # navegador
  programs.vim.enable = true; # editor de texto
  programs.zsh.enable = true; # shell alternativo
  programs.fish.enable = true; # shell de login do usuário
  services.flatpak.enable = true; # aplicativos em formato Flatpak
  programs.git.enable = true; # controle de versão

  # Compatibilidade para executáveis Linux baixados fora do Nix:
  # ferramentas instaladas por aplicativos, atualizadores ou downloads manuais.
  #
  # Esses executáveis normalmente esperam o carregador e as bibliotecas nos
  # caminhos tradicionais das distribuições Linux. O nix-ld faz a ponte para
  # o carregador do NixOS e disponibiliza as bibliotecas listadas abaixo,
  # além da base já fornecida pelo módulo do NixOS.
  #
  # Quando alterar esta lista:
  # - Se um executável externo falhar com "error while loading shared libraries"
  #   ou indicar que uma biblioteca .so não foi encontrada, identifique qual
  #   pacote fornece essa biblioteca e adicione-o aqui.
  # - Depois de aplicar a configuração do sistema, teste novamente o executável.
  # - Não adicione bibliotecas apenas por precaução.
  #
  # Isto não substitui as dependências dos pacotes Nix nem dos ambientes de
  # desenvolvimento. Para projetos, prefira devShell/direnv; para aplicações
  # empacotadas, ajuste o pacote ou seu wrapper.
  # Também não resolve, por si só, incompatibilidades de versão das bibliotecas.
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      glib
      # Fornece libglib-2.0, libgobject-2.0 e libgio-2.0.
      # Necessária para iniciar o GNOME MCP Server baixado pelo Boxxy.
      # Security and cryptography
      nspr
      nss

      # GTK and accessibility
      gtk3
      at-spi2-core
      at-spi2-atk
      cairo
      pango

      # Desktop integration
      cups
      dbus
      expat

      # X11 and window management
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxcb
      libxkbcommon

      # Graphics
      libgbm

      # Audio
      alsa-lib

      # Graphics and hardware acceleration
      libglvnd
    ];
  };

  # Integração NVIDIA com containers: permite que eles usem a GPU.
  hardware.nvidia-container-toolkit = {
    enable = true;

    # Arquivos extras montados nos containers para que as APIs gráficas
    # encontrem o driver da NVIDIA.
    mounts = [
      # EGL
      {
        hostPath = "${pkgs.writeText "10_nvidia.json" (
          builtins.toJSON {
            file_format_version = "1.0.0";
            ICD.library_path = "libEGL_nvidia.so.0";
          }
        )}";

        containerPath = "/usr/share/glvnd/egl_vendor.d/10_nvidia.json";
      }
      # Vulkan
      {
        hostPath = "${pkgs.writeText "nvidia_icd.json" (
          builtins.toJSON {
            file_format_version = "1.0.1";
            ICD = {
              library_path = "libGLX_nvidia.so.0";
              api_version = "1.4.329";
            };
          }
        )}";

        containerPath = "/usr/share/vulkan/icd.d/nvidia_icd.json";
      }
    ];
  };

  # Suporte gráfico para aplicativos de 32 bits
  hardware.graphics.enable32Bit = true;

  # Acesso ao barramento I2C, usado por ferramentas como o ddcutil para
  # controlar o monitor (brilho, entrada de vídeo).
  hardware.i2c.enable = true;

  # Suporte a AppImage.
  programs.appimage = {
    enable = true;
    binfmt = true; # permite executar arquivos .AppImage diretamente
  };
}
