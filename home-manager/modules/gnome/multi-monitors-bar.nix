{ pkgs, inputs, ... }:

let
  uuid = "multi-monitors-bar@frederykabryan";

  multiMonitorsBar = pkgs.stdenvNoCC.mkDerivation {
    pname = "gnome-shell-extension-multi-monitors-bar";
    version = "60";
    src = inputs.multi-monitors-bar;

    nativeBuildInputs = [ pkgs.glib ];
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      extensionDir="$out/share/gnome-shell/extensions/${uuid}"
      mkdir -p "$extensionDir"
      cp -R . "$extensionDir/"
      glib-compile-schemas "$extensionDir/schemas"

      runHook postInstall
    '';

    passthru.extensionUuid = uuid;
  };
in
{
  programs.gnome-shell.extensions = [
    { package = multiMonitorsBar; }
  ];
}
