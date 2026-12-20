# =====================================================================================
# 🔌 plugins.zsh - Configuração de plugins do Oh My Zsh
#
# Plugins carregados pelo próprio Oh My Zsh via array `plugins`:
# - zsh-autosuggestions: Sugestões automáticas de comandos baseadas no histórico
# - zsh-syntax-highlighting: Destaque de sintaxe em tempo real na linha de comando
#
# Ambos são empacotados no núcleo do Oh My Zsh (não exigem clones externos).
# `zsh-syntax-highlighting` deve ser sempre o último plugin da lista.
#
# Dependências: Oh My Zsh instalado
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.2.0
# Licença: MIT
# =====================================================================================
plugins=(
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# =====================================================================================
# 🔄 Atualizações do Oh My Zsh
# Define antes do carregamento do Oh My Zsh (requisito do próprio OMZ).
# `mode auto` aplica atualizações disponíveis sem pedir confirmação.
# Outras opções disponíveis: mode (prompt|auto|reminder|disabled),
# frequency (dias), cooldown (dias) e verbose (default|minimal|silent).
# =====================================================================================
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 7

# =====================================================================================
# 🚀 Inicialização do Oh My Zsh
# =====================================================================================
if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  echo "⚠️ Oh My Zsh não encontrado em $ZSH. Execute scripts/install.sh para instalá-lo." >&2
fi
