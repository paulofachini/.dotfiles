# =====================================================================================
# 🌐 .zshenv - Variáveis de ambiente para todas as invocações do zsh
#
# Este arquivo é lido pelo zsh em TODA invocação: login, não-login,
# interativo e não-interativo (scripts, hooks, automações).
# Use-o apenas para variáveis de ambiente que precisam existir sempre.
#
# NÃO coloque aqui: aliases, funções, temas, plugins ou carregamento de nvm.
# Configurações específicas da máquina vão em ~/.zshenv.local (não versionado).
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.0.1
# Licença: MIT
# =====================================================================================

# Configurações locais da máquina (certificados, tokens, paths internos)
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"

# =====================================================================================
# 🧭 PATH - diretórios de ferramentas locais (válido para todos os shells)
#
# Guardado para não duplicar entradas a cada shell aninhado.
# =====================================================================================
path_prepend() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$1:$PATH" ;;
  esac
}
[[ -d "$HOME/.local/bin" ]] && path_prepend "$HOME/.local/bin"
[[ -d /opt/homebrew/opt/python@3.10/libexec/bin ]] && path_prepend /opt/homebrew/opt/python@3.10/libexec/bin
