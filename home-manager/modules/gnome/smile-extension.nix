{ pkgs, inputs, ... }:

let
  uuid = "smile-extension@mijorus.it";

  smileExtension = pkgs.stdenvNoCC.mkDerivation {
    pname = "gnome-shell-extension-smile";
    version = "unstable";

    src = inputs.smile-extension;

    patches = [ ./smile-gnome-51-compatibility.patch ];

    nativeBuildInputs = [ pkgs.jq ];

    dontBuild = true;

    installPhase = ''
      runHook preInstall

      extensionDir="$out/share/gnome-shell/extensions/${uuid}"

      mkdir -p "$extensionDir"

      cp extension.js "$extensionDir/"

      jq '.["shell-version"] = ["51"]' \
        metadata.json > "$extensionDir/metadata.json"

      runHook postInstall
    '';

    passthru.extensionUuid = uuid;
  };

in
{
  programs.gnome-shell.extensions = [
    { package = smileExtension; }
  ];
}
