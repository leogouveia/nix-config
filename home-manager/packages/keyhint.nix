{
  lib,
  python3Packages,
  fetchPypi,
  wrapGAppsHook4,
  gobject-introspection,
  gtk4,
  glib,
  libadwaita,
}:

python3Packages.buildPythonApplication rec {
  pname = "keyhint";
  version = "0.6.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-mOpzLN6pfvv63oDPZkFii8WEuGgtvU4VmW6EP93DoGY="; # Hash capturado do repositorio pelo script update-keyhint.sh
  };

  nativeBuildInputs = [
    wrapGAppsHook4
    gobject-introspection
  ];

  buildInputs = [
    gtk4
    glib
    libadwaita
  ];

  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    pygobject3
    pycairo
  ];

  passthru.updateScript = ./update-keyhint.sh;

  meta = {
    description = "Keyboard shortcut cheat sheets";
    homepage = "https://github.com/dynobo/keyhint";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "keyhint";
  };
}
