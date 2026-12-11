{ pkgs, inputs, ... }:

let
  # Empacota uma extensão JavaScript do GNOME Shell.
  # O passthru permite ao módulo do Home Manager identificar e habilitar
  # a extensão pelo UUID, sem manter enabled-extensions manualmente.
  mkExtension =
    {
      pname,
      uuid,
      src,
      compileSchemas ? false,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname src;
      version = "unstable";

      nativeBuildInputs = pkgs.lib.optionals compileSchemas [
        pkgs.glib
      ];

      dontBuild = true;

      installPhase = ''
        runHook preInstall

        extensionDir="$out/share/gnome-shell/extensions/${uuid}"
        mkdir -p "$extensionDir"
        cp -r extension/. "$extensionDir/"

        ${pkgs.lib.optionalString compileSchemas ''
          # As preferências da Companion usam um schema GSettings.
          # Compile no build, não no diretório do usuário em tempo de execução.
          glib-compile-schemas "$extensionDir/schemas"
        ''}

        runHook postInstall
      '';

      passthru.extensionUuid = uuid;
    };

  companion = mkExtension {
    pname = "gnome-shell-extension-boxxy-companion";
    uuid = "boxxy@boxxy.dev";
    src = inputs.boxxy-gnome-companion;
    compileSchemas = true;
  };

  bridge = mkExtension {
    pname = "gnome-shell-extension-boxxy-mcp-bridge";
    uuid = "gnome-mcp-bridge@boxxy.dev";
    src = inputs.boxxy-gnome-mcp;
  };
in
{
  # Companion: menu, personagens e integração com o terminal.
  # Bridge: ponte D-Bus usada pelo GNOME MCP Server.
  programs.gnome-shell.extensions = [
    { package = companion; }
    { package = bridge; }
  ];

  dconf.settings."org/gnome/shell/extensions/boxxy-companion" = {
    # Abre o seletor de personagens com Super+/.
    shortcut-spotlight = [ "<Super>slash" ];

    # Não escurece o desktop quando o Spotlight está aberto.
    spotlight-dim-background = false;

    # Vazio: reutiliza o último personagem selecionado.
    # Para fixar um personagem, informe seu slug ou ID.
    default-spotlight-character = "";

    # Inicia uma conversa nova, exceto se o personagem já estiver em uso.
    always-new-conversation = true;

    # Ação dos atalhos individuais de personagem:
    # "spotlight", "quick-chat" ou "open-terminal".
    shortcut-action = "spotlight";

    # Expande automaticamente a lista no menu quando há poucos personagens.
    auto-expand-characters = true;

    # last-spotlight-character é estado de uso, não uma preferência fixa.
    # Deixe a extensão atualizá-lo em vez de declará-lo aqui.
  };
}
