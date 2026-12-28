{
  config,
  pkgs,
  ...
}:

{

  xdg.systemDirs.data = [
    "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
    "/var/lib/flatpak/exports/share"
  ];

  # O CEF do Readest exibe uma janela vazia com aceleração de GPU nesta máquina.
  xdg.dataFile."applications/com.bilingify.readest.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Readest
    Comment=Your online library
    Icon=com.bilingify.readest
    Categories=Office;
    Terminal=false
    StartupWMClass=readest
    Exec=flatpak run --file-forwarding com.bilingify.readest --disable-gpu @@u %u @@
    MimeType=application/epub+zip;application/x-mobipocket-ebook;application/vnd.amazon.ebook;application/vnd.amazon.mobi8-ebook;application/x-fictionbook+xml;application/vnd.comicbook+zip;application/pdf;text/plain;text/markdown;application/x-readest-books;x-scheme-handler/readest;x-scheme-handler/readest-onedrive;x-scheme-handler/com.googleusercontent.apps.209390247301-ctpmep68ppfa56r1b8tr35e4qi4p60kq;
    X-Flatpak=com.bilingify.readest
  '';

  services.flatpak = {
    enable = true;

    packages = [
      # Produtividade
      "net.donnybeelo.Convey"
      "org.onlyoffice.desktopeditors"
      "com.github.marktext.marktext"
      "be.alexandervanhee.gradia"
      "io.github.tobagin.karere"
      "io.github.diegoivan.pdf_metadata_editor"
      "md.obsidian.Obsidian"
      "it.mijorus.smile"
      "com.github.tenderowl.frog"
      "com.bilingify.readest"

      # Multimídia
      "io.github.celluloid_player.Celluloid"
      "de.haeckerfelix.Fragments"
      "com.spotify.Client"
      "com.stremio.Stremio"
      "com.stremio.Service"
      "org.nickvision.tubeconverter"
      "ca.edestcroix.Recordbox"

      # "org.gnome.Lollypop"
      "io.bassi.Amberol"
      "org.mixxx.Mixxx"
      "app.rufin.rufin"
      "org.kde.kdenlive"
      "fr.handbrake.ghb"
      "page.codeberg.grinka.Transition"
      "org.mediaharbor.MediaHarbor"
      "re.fossplant.songrec"
      "org.gnome.EasyTAG"
      "net.fhannenheim.musicfetch"
      "org.gnome.Platform//51"
      "org.gnome.Sdk//51"
      "org.soundconverter.SoundConverter"
      "io.github.masakk1.press"
      "io.github.tntwise.REAL-Video-Enhancer"

      # Gerenciamento
      "com.github.tchx84.Flatseal"
      "com.ranfdev.DistroShelf"
      "org.gnome.World.PikaBackup"
      "org.gnome.World.Secrets"
      "app.drey.Warp"
      "it.mijorus.gearlever"

      # Development
      "ai.lmstudio.lm-studio"
      "com.jeffser.Alpaca"
      "com.getpostman.Postman"
      "studio.planetpeanut.Bobby"
      "io.podman_desktop.PodmanDesktop"

    ];

    uninstallUnmanaged = false;

    # A sessão niri aponta XCOMPOSEFILE para ~/.config/niri/input/Compose, que
    # contém o ç de acento agudo + c. A sandbox não enxerga o HOME, então sem
    # este acesso o Flatpak volta à tabela padrão e produz "ć".
    #
    # O runtime org.freedesktop.Platform (Spotify, ONLYOFFICE) não traz tema de
    # cursor: apps X11 nele ignoram XCURSOR_THEME=Adwaita e usam o cursor do X.
    # O Flatpak não monta /nix, então expõe só o Adwaita do Nix. /usr/share/icons
    # vem antes para os runtimes GNOME continuarem usando o próprio.
    overrides.settings.global = {
      Context.filesystems = [
        "xdg-config/niri/input:ro"
        "${pkgs.adwaita-icon-theme}/share/icons:ro"
      ];
      Environment.XCURSOR_PATH = "/usr/share/icons:${pkgs.adwaita-icon-theme}/share/icons";
    };

    overrides.settings."com.spotify.Client" = {
      Context = {
        sockets = [
          "!wayland"
          "x11"
        ];
        unset-environment = [
          "WAYLAND_DISPLAY"
          "XDG_SESSION_TYPE"
        ];
      };

      Environment = {
        WAYLAND_DISPLAY = "";
        XDG_SESSION_TYPE = "";
      };
    };

    overrides.settings."net.donnybeelo.Convey" = {
      # O tema Papirus do perfil Nix não está nos caminhos padrão do Flatpak.
      Context.filesystems = [ "${pkgs.papirus-icon-theme}:ro" ];
      Environment = {
        # O runtime precisa de um locale UTF-8 para iniciar o WebKit.
        LC_ALL = "C.UTF-8";
        XDG_DATA_DIRS = "/app/share:/usr/share:/usr/share/runtime/share:/run/host/user-share:/run/host/share:${pkgs.papirus-icon-theme}/share";
      };
    };

    overrides.settings."io.github.MedaiP90.RingoMusic" = {
      # O Flatpak não consegue ler diretamente o tema Papirus do perfil Nix.
      Context.filesystems = [ "${pkgs.papirus-icon-theme}:ro" ];
      Environment.XDG_DATA_DIRS = "/app/share:/usr/share:/usr/share/runtime/share:/run/host/user-share:/run/host/share:${pkgs.papirus-icon-theme}/share";
    };

    overrides.settings."org.soundconverter.SoundConverter" = {
      Environment = {
        LC_ALL = "C.UTF-8";
      };
    };

    overrides.settings."com.github.tenderowl.frog" = {
      # O Flatpak não consegue ler diretamente o tema Papirus do perfil Nix.
      Context.filesystems = [ "${pkgs.papirus-icon-theme}:ro" ];
      Environment.XDG_DATA_DIRS = "/app/share:/usr/share:/usr/share/runtime/share:/run/host/user-share:/run/host/share:${pkgs.papirus-icon-theme}/share";
    };

    overrides.settings."com.stremio.Stremio".Environment.LC_ALL = "C.UTF-8";

    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
