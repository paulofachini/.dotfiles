# =====================================================================================
# 🌍 path.zsh - Variáveis de ambiente e configuração do PATH
#
# Configurações essenciais do ambiente de desenvolvimento:
# - PATH otimizado com diretórios locais e globais
# - Variáveis do Zsh e Oh My Zsh
# - Editor padrão e configurações de localização
# - Variáveis de ambiente
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.2.0
# Licença: MIT
# =====================================================================================
# Garante entradas únicas no PATH (evita duplicação em shells aninhados).
typeset -U path PATH
path=("$HOME/bin" "$HOME/.local/bin" /usr/local/bin $path)
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM_PLUGINS="$ZSH/custom/plugins"
export EDITOR="code -w"

# Configurações de locale e PATH específicos por plataforma
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    # Windows / Git Bash: garante ferramentas MSYS2/MinGW64 no PATH ao iniciar zsh
    export PATH="/mingw64/bin:/usr/bin:$PATH"
    # pt_BR.UTF-8 não está disponível como locale no Git Bash — usa C.UTF-8
    export LANG="C.UTF-8"
    export LC_ALL="C.UTF-8"
    ;;
  *)
    # Linux / macOS
    export LANG="pt_BR.UTF-8"
    export LC_ALL="pt_BR.UTF-8"
    ;;
esac
