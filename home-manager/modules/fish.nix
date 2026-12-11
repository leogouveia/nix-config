{ ... }:

{
  programs.fish = {
    enable = true;
    # Omite a saudação padrão ao abrir shells interativos.
    # interactiveShellInit = "set -g fish_greeting";
  };
}
