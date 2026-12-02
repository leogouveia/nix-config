# Dicas

## Atualizar a grade de aplicativos do GNOME sem reiniciar a sessão

Depois de instalar um aplicativo pelo Home Manager, Nix ou Flatpak, o lançador pode demorar para aparecer na grade do GNOME. Execute `appsrefresh` para provocar uma nova indexação dos arquivos `.desktop`.

```bash
appsrefresh
```

O comando está na [referência de comandos locais](comandos.md#aplicativos-e-containers), também disponível no terminal com `hmhelp`.

O comando funciona para outros aplicativos gerenciados pelo Home Manager, desde que o arquivo `.desktop` esteja em um diretório que a sessão atual conheça por meio de `XDG_DATA_DIRS`.

Para conferir esses diretórios:

```bash
printf '%s\n' "${XDG_DATA_DIRS//:/$'\n'}"
```

Se o Home Manager tiver acabado de adicionar um novo diretório a `XDG_DATA_DIRS`, o GNOME iniciado anteriormente ainda poderá estar usando o ambiente antigo. Nesse caso, a reindexação não será suficiente e será necessário encerrar e iniciar a sessão uma vez.

O comando `update-desktop-database` atualiza o banco de associações MIME dos lançadores, mas, isoladamente, não força a atualização da grade do GNOME.
