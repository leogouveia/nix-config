{ pkgs, ... }:

let
  # Um tipo MIME específico associa config.ghostty ao Zed.
  ghosttyConfigMime =
    pkgs.runCommand "ghostty-config-mime"
      {
        nativeBuildInputs = [ pkgs.shared-mime-info ];
      }
      ''
        mkdir -p "$out/share/mime/packages" "$out/share/applications"
        cat > "$out/share/mime/packages/ghostty-config.xml" <<'EOF'
        <?xml version="1.0" encoding="UTF-8"?>
        <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
          <mime-type type="text/x-ghostty-config">
            <comment>Ghostty configuration</comment>
            <sub-class-of type="text/plain"/>
            <glob pattern="config.ghostty" weight="80"/>
          </mime-type>
        </mime-info>
        EOF
        XDG_DATA_DIRS="$out/share" update-mime-database "$out/share/mime"

        cat > "$out/share/applications/mimeapps.list" <<'EOF'
        [Default Applications]
        text/x-ghostty-config=dev.zed.Zed.desktop;
        EOF
      '';
in
{
  # Expõe o registro MIME e a associação de aplicativo à sessão gráfica.
  xdg.systemDirs.data = [ "${ghosttyConfigMime}/share" ];
}
