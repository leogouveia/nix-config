{ ... }:

{
  programs.zsh = {
    enable = true;

    enableCompletion = true;
    # Os plugins do Antidote fornecem sugestões e destaque de sintaxe.
    autosuggestion.enable = false;
    syntaxHighlighting.enable = false;

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      share = true;
    };

    antidote = {
      enable = true;

      plugins = [
        # Completions
        "zsh-users/zsh-completions"

        # Integração com Git
        "ohmyzsh/ohmyzsh path:plugins/git"

        # Sugestões e highlighting
        "zsh-users/zsh-autosuggestions"
        "zdharma-continuum/fast-syntax-highlighting"

        # Prompt
        "romkatv/powerlevel10k"
      ];
    };

    initContent = ''
      # Carrega as preferências do prompt Powerlevel10k quando o arquivo existe.
      [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
    '';
  };
}
