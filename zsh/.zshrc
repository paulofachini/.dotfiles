# =====================================================================================
# 🔃 .zshrc - Configuração principal do Zsh
#
# Arquivo principal de configuração do Zsh que orquestra o carregamento modular:
# - Setup básico: instant prompt, opções de shell, histórico
# - Variáveis de ambiente e PATH otimizado
# - Tema Powerlevel10k com configuração personalizada
# - Plugins essenciais do Oh My Zsh
# - Linguagens de programação (Node.js, Python, Go)
# - Aliases e funções personalizadas
#
# Ordem crítica de carregamento:
# 1. Setup (instant prompt + opções)
# 2. PATH e variáveis de ambiente
# 3. Linguagens e gerenciadores
# 4. Tema (Powerlevel10k)
# 5. Plugins externos
# 6. Aliases e funções
# 7. Configurações locais (.zshrc.local, se existir)
#
# Dependências: Oh My Zsh, Powerlevel10k, plugins instalados
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.3.1
# Licença: MIT
# =====================================================================================
# Resolve o caminho real do repositório a partir deste arquivo (segue symlinks)
DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}"
DOTFILES_DIR="${DOTFILES_ZSH_DIR:h}"

# =============================================================================
# 1️⃣ Setup básico (instant prompt + opções de shell, histórico, autocomplete)
# =============================================================================
source "$DOTFILES_ZSH_DIR/setup.zsh"

# ⚠️ ALERTA: Nunca mude a ordem do carregamento abaixo
# Instant Prompt deve ser carregado antes do Powerlevel10k
# Powerlevel10k (theme) deve ser carregado antes de plugins e aliases

# =============================================================================
# 2️⃣ Variáveis de ambiente e PATH
# =============================================================================
source "$DOTFILES_ZSH_DIR/path.zsh"

# =============================================================================
# 3️⃣ Linguagens e gerenciadores
# =============================================================================
source "$DOTFILES_ZSH_DIR/languages.zsh"

# =============================================================================
# 4️⃣ Powerlevel10k e Oh My Zsh
# =============================================================================
source "$DOTFILES_ZSH_DIR/theme.zsh"

# ⚠️ Verificação de ordem
if [[ -z "$DOTFILES_SETUP_LOADED" ]]; then
  echo "⚠️ AVISO ⚠️"
  echo "O setup do Zsh (Powerlevel10k Instant Prompt) não foi carregado corretamente!"
  echo "Não altere a ordem de carregamento no .zshrc."
fi

# =============================================================================
# 5️⃣ Plugins externos
# =============================================================================
source "$DOTFILES_ZSH_DIR/plugins.zsh"

# =============================================================================
# 6️⃣ Aliases, helpers e funções
# =============================================================================
source "$DOTFILES_ZSH_DIR/aliases.zsh"
source "$DOTFILES_ZSH_DIR/functions.zsh"

# =============================================================================
# 7️⃣ Carrega configurações locais, se existirem (não versionado)
# =============================================================================
if [[ -f "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
