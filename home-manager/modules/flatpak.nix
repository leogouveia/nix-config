{ config, ... }:

{

  xdg.systemDirs.data = [
    "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
    "/var/lib/flatpak/exports/share"
  ];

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

      # Multimídia
      "io.github.celluloid_player.Celluloid"
      "de.haeckerfelix.Fragments"
      "com.spotify.Client"
      "com.stremio.Stremio"
      "com.stremio.Service"
      "org.nickvision.tubeconverter"
      # "org.gnome.Lollypop"
      "io.bassi.Amberol"
      "org.mixxx.Mixxx"
      "app.rufin.rufin"
      "org.kde.kdenlive"
      "fr.handbrake.ghb"

      # Gerenciamento
      "com.github.tchx84.Flatseal"
      "com.ranfdev.DistroShelf"
      "org.gnome.World.PikaBackup"
      "org.gnome.World.Secrets"
      "app.drey.Warp"

      # Development
      "ai.lmstudio.lm-studio"
      "com.jeffser.Alpaca"
      "com.getpostman.Postman"
      "studio.planetpeanut.Bobby"
      "io.podman_desktop.PodmanDesktop"
    ];

    uninstallUnmanaged = false;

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

    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
