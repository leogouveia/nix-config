{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    font-manager
    gcolor3
    gpick
    libreoffice
    hunspellDicts.pt_BR
    meld
    pavucontrol
    resources
    file-roller
    rclone
    (insync.override {
      buildFHSEnv =
        args:
        buildFHSEnv (
          args
          // {
            # The GTK 3 file chooser needs its GSettings schemas inside the FHS environment.
            profile = (args.profile or "") + ''

              export XDG_DATA_DIRS="${glib.getSchemaDataDirPath gtk3}:$XDG_DATA_DIRS"
            '';
          }
        );
    })
    gnome-tweaks
    inputs.artcraft-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.photocraft
    distrobox
    ddcutil
    ddcui
    discord
    (varia.overrideAttrs (old: {
      # D-Bus activation can run without the Home Manager profile in PATH.
      postFixup = (old.postFixup or "") + ''
        substituteInPlace "$out/share/dbus-1/services/io.github.giantpinkrobots.varia.service" \
          --replace-fail 'Exec=varia' "Exec=$out/bin/varia"
      '';
    }))
    inputs.arcmd.packages.${pkgs.system}.default
    (callPackage ../packages/keyhint.nix { })

    cider-2
  ];
}
