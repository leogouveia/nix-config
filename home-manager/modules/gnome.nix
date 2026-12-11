{
  pkgs,
  inputs,
  unstablePkgs,
  lib,
  ...
}:

{
  imports = [
    ./gnome/smile-extension.nix
    ./gnome/tile-my-gnome.nix
    ./gnome/multi-monitors-bar.nix
    inputs.paperguide.homeManagerModules.default
  ];

  programs.paperguide = {
    enable = true;
    shortcut = "<Super><Alt>F1";
    paperwmPackage = inputs.paperwm.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

  programs.gnome-shell = {
    enable = true;

    extensions = with pkgs.gnomeExtensions; [
      { package = appindicator; }
      {
        package = unstablePkgs.gnomeExtensions.blur-my-shell;
      }
      { package = dash-to-dock; }
      # { package = gspotify; }
      { package = kimpanel; }
      { package = panel-date-format; }
      { package = tiling-assistant; }
      { package = user-themes; }
      # {
      #   package = inputs.gspotify-lab.packages.${pkgs.stdenv.hostPlatform.system}.default;
      # }
      { package = now-playing-card; }
      { package = inputs.paperwm.packages.${pkgs.stdenv.hostPlatform.system}.default; }

      { package = unstablePkgs.gnomeExtensions.vicinae; }
    ];
  };

  gtk.enable = true;

  # Tema GTK3/GTK4 — adw-gtk3 replica o visual do libadwaita em apps GTK3
  gtk.theme = {
    name = "adw-gtk3-dark";
    package = pkgs.adw-gtk3;
  };

  # Ícones
  gtk.iconTheme = {
    name = "Papirus";
    package = pkgs.papirus-icon-theme;
  };

  dconf = {
    enable = true;

    settings = {
      "org/gnome/shell" = {
        always-show-log-out = true;
      };

      # GNOME Shell — atalhos de teclado para funcionalidades do shell,
      # como capturas de tela, visão geral de atividades e notificações.
      "org/gnome/shell/keybindings" = {
        show-screenshot-ui = [
          "Print"
          "<Super><Shift>s"
        ];
      };

      "org/gnome/desktop/interface" = {
        accent-color = "purple";
        icon-theme = "Papirus";
        gtk-theme = "adw-gtk3-dark";
        color-scheme = "prefer-dark";
      };

      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,close";
      };

      # Formato de data utilizado no CachyOS
      "org/gnome/shell/extensions/panel-date-format" = {
        format = "%A, %d/%m/%Y • %H:%M";
      };

      # Terminal Ptyxis
      "org/gnome/Ptyxis" = {
        use-system-font = false;
        font-name = "MesloLGMDZ Nerd Font 12";
      };

      # IBus — desabilita os atalhos nativos do seletor de emojis.
      "desktop/ibus/panel/emoji" = {
        hotkey = lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
      };

      # GNOME Settings Daemon — atalhos globais de teclado.
      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/smile/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/keyhint/"
        ];
      };

      # Atalhos personalizados — Smile (seletor de emojis).
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/smile" = {
        name = "Smile";
        command = "flatpak run it.mijorus.smile";
        binding = "<Super>period";
      };

      # Atalhos personalizados — Vicinae (runner).
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae" = {
        name = "Vicinae";
        command = "vicinae toggle";
        binding = "<Super>space";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/keyhint" = {
        name = "KeyHint";
        command = lib.getExe (pkgs.callPackage ../packages/keyhint.nix { });
        binding = "<Control>F1";
      };

      # <Super>space era utilizado como switch input source do keyboard
      "org/gnome/desktop/wm/keybindings" = {
        switch-input-source = [ ];
      };
    };
  };
}
