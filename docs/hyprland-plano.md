# Plano de implementação do Hyprland no `se4n-nixos`

Implemente a configuração declarativa e modular do Hyprland no repositório `/home/leogouveia/nix-config`. Preserve as ferramentas em uso e organize os arquivos para que adicionar um atalho, ajustar um monitor ou integrar um serviço tenha um lugar previsível.

## Escopo e autorização

- Leia `~/.config/hypr` e edite os arquivos do repositório necessários para implementar este plano. Use `/tmp` para cópias de validação e artefatos temporários. Pode executar verificações e builds sem ativação.
- Preserve as mudanças existentes e o staging. Não faça commit e não atualize `flake.lock` por rotina.
- Não altere `~/.config/hypr`, o perfil do usuário ou o sistema ativo. Não execute `sudo`, `nixos-rebuild switch`, `nixos-rebuild test`, `nixos-rebuild boot` ou `home-manager switch`. Não reinicie nem recarregue a sessão gráfica.
- Se uma etapa depender de ativação ou de uma decisão que mude o escopo, conclua o restante e registre a dependência no relatório.

## 1. Levantar a configuração atual

- Leia as instruções do repositório, rode `git status` e confira os imports do host, o flake e os módulos do Home Manager.
- Use `~/.config/hypr` como referência funcional. Leia `hyprland.lua`, `appearance.lua`, `bindings.lua`, `launch-app.js`, `input/Compose` e os arquivos do Ironbar. Identifique a origem do HyprGuia antes de declarar o pacote.
- Preserve Ironbar, Wofi com o lançador GJS, HyprGuia, Ghostty, Nautilus, Firefox, o teclado `us_br` com Compose e o cursor Adwaita. Mantenha a disposição dos monitores, os atalhos ativos, as regras visuais e as exceções de escala e lançamento por aplicativo.
- Na revisão anterior, `Hyprland` e `hyprctl` falharam com erros `GLIBCXX` no ambiente do terminal. `env -u LD_LIBRARY_PATH -u LD_PRELOAD Hyprland --version` confirmou a versão 0.57.2. Reconfirme antes de validar. Se necessário, remova essas variáveis apenas do comando de diagnóstico. Preserve o ambiente global.

## 2. Modularizar e migrar para o Home Manager

- Mantenha no módulo NixOS existente a sessão no GDM, o compositor, XWayland e os portais. Reuse as configurações de XKB, PipeWire e NVIDIA. Acrescente a integração PAM do `hyprlock`.
- Crie `home-manager/modules/hyprland/default.nix` e importe-o conforme o padrão do repositório. Use `xdg.configFile` para publicar os arquivos versionados. Mantenha uma única declaração do Ironbar, em `wayland-shells.nix` ou no novo módulo. Use o compositor e o portal declarados no NixOS.
- Use `hyprland.lua` como entrada, com imports explícitos e ordem legível. Separe aparência, monitores e áreas de trabalho, teclado e cursor, comandos dos aplicativos, atalhos e sessão em `appearance.lua`, `displays.lua`, `input.lua`, `apps.lua`, `bindings.lua` e `session.lua`. Mantenha o GJS, o Compose e os arquivos Corn/CSS do Ironbar em arquivos próprios. Preserve a configuração do editor se continuar aplicável.
- Resolva o diretório de configuração uma vez, respeitando `XDG_CONFIG_HOME` quando absoluto. Mantenha uma definição por opção. Inclua comentários para decisões como o deslocamento do AOC, a composição da cedilha e as exceções de escala no lançador.
- Organize os atalhos por função. Preserve teclas, ações e descrições ativas, e verifique se o HyprGuia consegue acompanhar as descrições registradas. Atualize comentários incorretos e retire da versão declarativa blocos experimentais comentados que dependem de scripts ou plugins ausentes.
- Reproduza o HyprGuia a partir de uma origem identificada, sem fixar um caminho de `/nix/store`. Se a origem não estiver disponível, registre a pendência e preserve o acesso ao guia local sem sobrescrever o link existente.

## 3. Completar a sessão

- Adicione `hyprlock` e `hypridle`. Reative `Super+L`, configure o bloqueio por inatividade e antes da suspensão, e defina um tempo separado para apagar os monitores. Documente os valores e onde ajustá-los.
- Adicione `swaync` e dê acesso à central de notificações pelo Ironbar. Reaproveite `wpctl` e `pavucontrol` para o volume. Preserve os módulos de áreas de trabalho, janela focada, CPU, memória, relógio e bandeja.
- Adicione `grim` e `slurp` para reativar `Super+Shift+S` com o `wl-copy` existente. Ao cancelar a seleção, preserve a área de transferência.
- Adicione `hyprpaper`. Reuse o papel de parede se houver uma referência válida. Caso contrário, documente onde defini-lo e mantenha a sessão funcional até lá.
- Verifique se já há agente Polkit na sessão do Hyprland. Adicione `hyprpolkitagent` se faltar um agente adequado. Se a confirmação depender da sessão gráfica, registre o teste pendente.
- Use um único mecanismo de inicialização para cada serviço, restrito à sessão Hyprland, com encerramento no logout. Trate `cliphist`, `playerctl`, `hyprpicker`, Waypaper e `wtype` como opcionais fora da instalação básica.
- Preserve como ponto de partida a disposição e a escala atuais dos monitores. Adicione uma regra genérica para outras saídas e documente a relação entre escala lógica e posição do AOC. Só ajuste a disposição depois de conferir a geometria na sessão gráfica.

## 4. Validar e entregar

- Verifique a sintaxe Nix e Lua e avalie o Home Manager e a configuração do host pelos pontos de entrada que o repositório usa. Confira se o host usa flake ou canal antes de escolher o comando. Se a avaliação do flake ignorar arquivos novos fora do índice Git, use uma cópia temporária que os inclua, sem alterar o staging do repositório.
- Faça os builds sem ativação que o ambiente permitir. Use o modo de verificação de configuração do Hyprland instalado, se disponível. Execute `git diff --check` e revise o diff e os arquivos novos.
- Atualize `docs/hyprland-teste.md` com o mapa dos módulos e como adicionar um atalho, uma regra de janela ou um serviço. Alinhe o guia ao nome real do módulo e ao estado do usuário de teste. Registre as colisões possíveis em `~/.config/hypr`, o backup antes da migração e como voltar à geração anterior.
- Registre os testes que dependem da sessão gráfica: entrada e saída pelo GDM, monitores, cedilha e acentos, Wofi/GJS, HyprGuia, Ironbar, bandeja do Insync, áudio, bloqueio e desbloqueio, suspensão e retorno, captura, Polkit, seletor de arquivos Flatpak, compartilhamento de tela e retorno ao GNOME. Verifique também se os serviços iniciam apenas uma vez e encerram ao sair.
- Termine com um relatório em português com os arquivos alterados, os componentes adicionados, as verificações realizadas, os bloqueios e as decisões tomadas. Inclua os comandos de ativação e rollback adequados ao host, sem executá-los, e identifique o que ainda depende de sessão gráfica ou autorização.
