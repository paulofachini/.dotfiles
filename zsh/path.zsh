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
# Versão: 1.4.0
# Licença: MIT
# =====================================================================================
# Garante entradas únicas no PATH (evita duplicação em shells aninhados).
typeset -U path PATH
path=("$HOME/bin" "$HOME/.local/bin" /usr/local/bin $path)

# macOS (Apple Silicon): garante o Homebrew no PATH de novos shells
if [[ -d /opt/homebrew/bin ]]; then
  path=(/opt/homebrew/bin $path)
  if [[ -d /opt/homebrew/sbin ]]; then
    path=(/opt/homebrew/sbin $path)
  fi
fi
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM_PLUGINS="$ZSH/custom/plugins"
export EDITOR="code -w"

# Configurações de locale (Linux / macOS)
export LANG="pt_BR.UTF-8"
export LC_ALL="pt_BR.UTF-8"
