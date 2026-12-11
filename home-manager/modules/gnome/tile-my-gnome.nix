{ pkgs, ... }:

let
  uuid = "tile-my-gnome@augvic";
  version = "1.0.0";

  extension = pkgs.stdenvNoCC.mkDerivation {
    pname = "gnome-shell-extension-tile-my-gnome";
    inherit version;

    # O ZIP oficial já vem compilado. Ao trocar a versão, atualize também o hash.
    src = pkgs.fetchurl {
      url = "https://github.com/augvic/tile-my-gnome/releases/download/v${version}/tile-my-gnome%40augvic.shell-extension.zip";
      sha256 = "44b8975d181a1a2c712ac73446792ea1fd109fb78d57461763da4571b9cb9f1b";
    };

    nativeBuildInputs = [ pkgs.unzip ];
    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      extensionDir="$out/share/gnome-shell/extensions/${uuid}"
      mkdir -p "$extensionDir"
      unzip -q "$src" -d "$extensionDir"
      test -f "$extensionDir/extension.js"
      test -f "$extensionDir/metadata.json"
      test -f "$extensionDir/schemas/gschemas.compiled"

      runHook postInstall
    '';

    passthru.extensionUuid = uuid;
  };
in
{
  programs.gnome-shell.extensions = [ { package = extension; } ];

  # Permite que as áreas de trabalho também mudem nos monitores secundários.
  dconf.settings."org/gnome/mutter".workspaces-only-on-primary = false;
}
