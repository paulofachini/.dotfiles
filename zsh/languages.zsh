# =====================================================================================
# 🛠️ languages.zsh - Configurações de linguagens de programação
#
# Configurações otimizadas para ambientes de desenvolvimento:
# - Node.js/NVM: Gerenciamento de versões do Node.js
# - Python: Configuração de virtualenv e pip
# - Go: Variáveis de ambiente e GOPATH
#
# Dependências: nvm, pyenv, go
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.3.0
# Licença: MIT
# =====================================================================================

# Detectar Sistema Operacional
_detect_os() {
  case "$(uname -s)" in
    Linux*)   echo "linux"   ;;
    Darwin*)  echo "macos"   ;;
    *)        echo "unknown" ;;
  esac
}

# Configurações específicas por Sistema Operacional
case "$(_detect_os)" in
  macos)

    # ======================================================================
    # 🍎 macOS - Python 3.12 (Homebrew)
    # ======================================================================
    if [ -d "/opt/homebrew/opt/python@3.12/libexec/bin" ]; then
      path=("/opt/homebrew/opt/python@3.12/libexec/bin" $path)
    fi

    # ======================================================================
    # 🟩 NVM via Homebrew (macOS)
    # ======================================================================
    export NVM_DIR="$HOME/.nvm"
    [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
    [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

    ;;
esac

# Gerenciadores de linguagens (Linux e macOS)
case "$(_detect_os)" in
  linux|macos)

    # ======================================================================
    # 🟩 NVM (Node Version Manager)
    # ======================================================================
    export NVM_DIR="$HOME/.nvm"
    if [ -s "$NVM_DIR/nvm.sh" ]; then
      source "$NVM_DIR/nvm.sh"
    fi
    if [ -s "$NVM_DIR/bash_completion" ]; then
      source "$NVM_DIR/bash_completion"
    fi

    # ======================================================================
    # 🐍 Pyenv
    # ======================================================================
    export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
    if [ -d "$PYENV_ROOT/bin" ]; then
      path=("$PYENV_ROOT/bin" $path)
    fi
    if command -v pyenv >/dev/null; then
      eval "$(pyenv init -)"
      if command -v pyenv-virtualenv-init >/dev/null; then
        eval "$(pyenv virtualenv-init -)"
      fi
    fi

    # ======================================================================
    # 🐹 Go Lang
    # ======================================================================
    if [ -z "$GOROOT" ] && [ -d /usr/local/go ]; then
      export GOROOT=/usr/local/go
    fi
    if [ -n "$GOROOT" ] && [ -d "$GOROOT/bin" ]; then
      path=("$GOROOT/bin" $path)
    fi
    export GOPATH="${GOPATH:-$HOME/go}"
    if [ -d "$GOPATH/bin" ]; then
      path=("$GOPATH/bin" $path)
    fi

    ;;
esac
