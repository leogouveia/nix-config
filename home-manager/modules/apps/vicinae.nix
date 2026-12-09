{
  unstablePkgs,
  inputs,
  pkgs,
  ...
}:
{
  programs.vicinae = {
    enable = true;
    package = unstablePkgs.vicinae;
    extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
      # Development
      nix
      github
      zed-recents
      vscode-recents
      it-tools
      jwt
      npm
      crates-io
      port-killer
      case-converter

      # Design & UI
      iconify
      nerdfont-search
      color-picker
      color-converter

      # Hyprland
      hypr
      hypr-keybinds
      hyprland-monitors

      # GNOME
      gnome-extensions
      gnome-settings
      gnome-dnd

      # System
      process-manager
      power-profile
      flathub-search
      custom-commands

      # AI
      ai-token-usage
      agent-skills-sh
      prompt-deck

      # Utilities
      pdf-tools
      timer
      clean-keyboard
    ];
    systemd = {
      enable = true;
      autoStart = true;
    };
  };
}
