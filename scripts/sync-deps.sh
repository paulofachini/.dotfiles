#!/bin/bash
# =====================================================================================
# 🔄 sync-deps.sh - Sincroniza dependências do ambiente de desenvolvimento
#
# Instala/atualiza apenas as dependências do sistema e ferramentas de desenvolvimento:
# - Pacotes do sistema (apt no Linux, brew no macOS, winget no Windows)
# - Oh My Zsh
# - Plugins Zsh (autosuggestions, syntax-highlighting)
# - Tema Powerlevel10k
# - GitHub CLI, Git LFS, locale, etc.
#
# NÃO faz: clone do repo .dotfiles, restore.sh, banner.sh, seleção de tema.
# É chamado por install.sh (instalação completa) e dotupdate() (atualização incremental).
#
# Uso: ./sync-deps.sh (chamado automaticamente)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.2.1
# Licença: MIT
# Dependências: bash, curl, git | Linux: sudo (apt-get) | Windows: Git Bash, winget opcional
# =====================================================================================

set -e

# Detecta se está rodando via curl pipe (bash -c "$(curl ...)" ou curl | bash)
# Nesses casos, BASH_SOURCE[0] pode ser:
# - vazio (bash -c "string")
# - "bash" (alguns ambientes)
# - caminho para temp file em /tmp (curl | bash, ou Git Bash)
# Em todos esses casos, não há utils.sh local disponível.
# NOTA: não usar ! -t 0 pois também é verdadeiro em CI (GitHub Actions, etc.)
_is_curl_pipe=0
if [[ "${BASH_SOURCE[0]}" == "bash" ]] || [[ -z "${BASH_SOURCE[0]}" ]] || [[ ! -f "${BASH_SOURCE[0]}" ]] || [[ "$(dirname "${BASH_SOURCE[0]}" 2>/dev/null)" == "/tmp" ]]; then
  _is_curl_pipe=1
fi

# Carrega funções utilitárias compartilhadas
if [[ $_is_curl_pipe -eq 0 ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # shellcheck source=scripts/utils.sh
  source "$SCRIPT_DIR/utils.sh"
else
  # Fallback inline para execução via curl pipe
  SCRIPT_DIR="$(mktemp -d)"
  detect_os() {
    case "$(uname -s)" in
      Linux*)               echo "linux"   ;;
      Darwin*)              echo "macos"   ;;
      MINGW*|MSYS*|CYGWIN*) echo "windows" ;;
      *)                    echo "unknown" ;;
    esac
  }
  is_git_bash()    { [[ "$MSYSTEM" == MINGW* || "$MSYSTEM" == "MSYS" ]]; }
  br()             { local n="${1:-1}"; for ((i=0;i<n;i++)); do printf "\n"; done; }
  error()          { printf "❌ %s" "$1"; br; exit 1; }
  command_exists() { command -v "$1" >/dev/null 2>&1; }
fi

OS=$(detect_os)

# Constrói URL raw do GitHub: branches com / precisam de refs/heads/
if [[ "${DOTFILES_REF_EFFECTIVE:-main}" == */* ]]; then
  DOTFILES_RAW_REF="refs/heads/${DOTFILES_REF_EFFECTIVE:-main}"
else
  DOTFILES_RAW_REF="${DOTFILES_REF_EFFECTIVE:-main}"
fi

# Prioridade de resolução de arquivos auxiliares
CANDIDATE_BASES=()
if [[ -n "${DOTFILES_RAW_BASE:-}" ]]; then
  CANDIDATE_BASES+=("$DOTFILES_RAW_BASE")
else
  CANDIDATE_BASES+=("https://raw.githubusercontent.com/paulofachini/.dotfiles/$DOTFILES_RAW_REF")
fi

# Obtém um arquivo auxiliar do repositório
fetch_repo_file() {
  local relpath="$1" dest base
  if [[ $_is_curl_pipe -eq 0 && -f "$SCRIPT_DIR/../$relpath" ]]; then
    printf '%s\n' "$SCRIPT_DIR/../$relpath"
    return 0
  fi
  dest="$(mktemp)"
  for base in "${CANDIDATE_BASES[@]}"; do
    if curl -fsSL "$base/$relpath" -o "$dest"; then
      printf '%s\n' "$dest"
      return 0
    fi
  done
  rm -f "$dest"
  return 1
}

printf "📦 Verificando e instalando dependências..."; br

case "$OS" in
  linux)
    printf "🐧 Detectado sistema Linux (Ubuntu/Debian)."; br

    if ! command_exists apt-get; then
      error "Este instalador suporta apenas Ubuntu/Debian (apt). Instale manualmente: git, zsh, curl, wget, unzip, tree, build-essential, ca-certificates e locales."
    fi

    sudo apt-get update -y

    # Pacotes essenciais do Aptfile
    PACKAGES_FILE="$(fetch_repo_file "os/linux/Aptfile")" || \
      error "Não foi possível obter os/linux/Aptfile."
    APT_PKGS=()
    while IFS= read -r pkg || [ -n "$pkg" ]; do
      pkg="${pkg%$'\r'}"
      case "$pkg" in ''|'#'*) continue ;; esac
      APT_PKGS+=("$pkg")
    done < "$PACKAGES_FILE"
    if [ "${#APT_PKGS[@]}" -eq 0 ]; then
      error "Manifesto os/linux/Aptfile sem pacotes válidos."
    fi
    sudo apt-get install -y "${APT_PKGS[@]}"

    # fastfetch/neofetch/screenfetch (fallbacks)
    sudo apt-get install -y fastfetch || sudo apt-get install -y neofetch || sudo apt-get install -y screenfetch || \
      printf "⚠️ Nenhum utilitário de info (fastfetch/neofetch/screenfetch) disponível. Pulando."; br
    sudo update-ca-certificates

    # GitHub CLI
    if ! command_exists gh; then
      printf "🐙 Instalando GitHub CLI..."; br
      if sudo apt-get install -y gh; then
        printf "✅ GitHub CLI instalado com sucesso."; br
      else
        printf "⚠️ Pacote gh indisponível nos repositórios padrão. Usando repositório oficial..."; br
        _gh_keyring="$(mktemp)"
        if curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o "$_gh_keyring" \
          && sudo mkdir -p -m 755 /etc/apt/keyrings \
          && sudo install -m 644 "$_gh_keyring" /etc/apt/keyrings/githubcli-archive-keyring.gpg; then
          echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
            | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null || true
          sudo apt-get update -y || true
          sudo apt-get install -y gh || true
        fi
        rm -f "$_gh_keyring"
        if command_exists gh; then
          printf "✅ GitHub CLI instalado com sucesso."; br
        else
          printf "⚠️ Não foi possível instalar o GitHub CLI automaticamente."; br
          printf "   Instale manualmente: https://github.com/cli/cli#installation"; br
        fi
      fi
    else
      printf "✅ GitHub CLI já está instalado."; br
    fi

    sudo locale-gen pt_BR.UTF-8
    sudo update-locale LANG=pt_BR.UTF-8 LC_ALL=pt_BR.UTF-8
    printf "🌐 Locale para pt_BR.UTF-8 configurado."; br
    ;;

  macos)
    printf "🍎 Detectado macOS."; br

    # Homebrew
    if ! command -v brew &>/dev/null; then
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi
    fi

    if command -v brew &>/dev/null; then
      printf "✅ Homebrew já instalado."; br
      printf "🔄 Atualizando Homebrew..."; br
      brew update
    else
      printf "🚀 Instalando Homebrew..."; br
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      br
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      else
        error "Homebrew não encontrado após a instalação. Abra um novo terminal e execute novamente."
      fi
    fi

    # Brewfile
    printf "📦 Verificando e instalando dependências..."; br
    BREWFILE="$(fetch_repo_file "os/macos/Brewfile")" || \
      error "Não foi possível obter os/macos/Brewfile."
    if brew bundle check --file="$BREWFILE" >/dev/null 2>&1; then
      printf "✅ Todas as dependências já estão instaladas."; br
    else
      yes | HOMEBREW_BUNDLE_NO_LOCK=1 brew bundle --file="$BREWFILE"
    fi

    # Colima/Docker
    printf "🐳 Configurando Docker com Colima..."; br
    if command -v colima &>/dev/null; then
      if ! colima list 2>/dev/null | grep -q "default"; then
        printf "   Iniciando Colima..."; br
        colima start >/dev/null 2>&1 || true
        printf "✅ Colima iniciado."; br
      else
        printf "✅ Colima já está rodando."; br
      fi

      if ! brew services list | grep -q "colima.*started"; then
        printf "   Configurando Colima como serviço..."; br
        brew services start colima >/dev/null 2>&1 || true
        printf "✅ Colima configurado como serviço."; br
      else
        printf "✅ Colima já está configurado como serviço."; br
      fi
    fi

    # Zsh como shell padrão
    if [ "$SHELL" = "/bin/zsh" ]; then
      printf "✅ Zsh já é o shell padrão."; br
    else
      printf "🐚 Configurando Zsh como shell padrão..."; br
      if chsh -s /bin/zsh 2>/dev/null; then
        printf "✅ Zsh definido como shell padrão."; br
      else
        printf "⚠️ Não foi possível definir Zsh como padrão. Tente manualmente:"; br
        printf "   chsh -s /bin/zsh"; br
      fi
    fi

    printf "✅ Configuração do macOS concluída."; br
    printf "🔄 Abra um novo terminal para que as mudanças tenham efeito."; br
    ;;

  windows)
    printf "🪟 Detectado Git Bash (Windows)."; br

    if ! is_git_bash 2>/dev/null; then
      error "Windows suportado apenas via Git Bash.\nInstale o Git for Windows e execute este script dentro do Git Bash."
    fi

    # install-zsh-gitbash.sh
    INSTALL_ZSH_SCRIPT="$SCRIPT_DIR/install-zsh-gitbash.sh"
    if [[ ! -f "$INSTALL_ZSH_SCRIPT" ]]; then
      TMP_INSTALL_ZSH_SCRIPT="$(mktemp)"
      HELPER_DOWNLOADED=0

      printf "📥 Script local não encontrado. Baixando helper de instalação do zsh..."; br
      for base in "${CANDIDATE_BASES[@]}"; do
        if curl -fsSL "$base/scripts/install-zsh-gitbash.sh" -o "$TMP_INSTALL_ZSH_SCRIPT"; then
          HELPER_DOWNLOADED=1
          break
        fi
      done

      if [[ "$HELPER_DOWNLOADED" != "1" ]]; then
        printf "❌ Falha ao baixar scripts/install-zsh-gitbash.sh."; br
        printf "   URLs tentadas:"; br
        for base in "${CANDIDATE_BASES[@]}"; do
          printf "   - %s/scripts/install-zsh-gitbash.sh\n" "$base"
        done
        printf "   Dica: para forçar uma ref específica, use DOTFILES_REF=<ref>."; br
        printf "   Como alternativa, execute a partir do repositório clonado:"; br
        printf "   git clone https://github.com/paulofachini/.dotfiles.git ~/.dotfiles"; br
        printf "   bash ~/.dotfiles/scripts/install.sh"; br
        exit 1
      fi

      chmod +x "$TMP_INSTALL_ZSH_SCRIPT"
      INSTALL_ZSH_SCRIPT="$TMP_INSTALL_ZSH_SCRIPT"
    fi

    bash "$INSTALL_ZSH_SCRIPT"

    # GitHub CLI no Windows
    if ! command_exists gh; then
      printf "🐙 Instalando GitHub CLI no Windows..."; br
      if winget install --id GitHub.cli --silent --accept-source-agreements --accept-package-agreements >/dev/null 2>&1; then
        printf "✅ GitHub CLI instalado com sucesso."; br
      else
        printf "⚠️ GitHub CLI não pode ser instalado automaticamente."; br
        printf "   Instale manualmente: https://github.com/cli/cli/releases"; br
      fi
    else
      printf "✅ GitHub CLI já está instalado."; br
    fi

    # Git LFS no Windows
    if ! command_exists git-lfs; then
      printf "📦 Instalando Git LFS no Windows..."; br
      if winget install --id GitHub.GitLFS --silent --accept-source-agreements --accept-package-agreements >/dev/null 2>&1; then
        printf "✅ Git LFS instalado com sucesso."; br
      else
        printf "⚠️ Git LFS não pode ser instalado automaticamente."; br
        printf "   Instale manualmente: https://git-lfs.github.com/"; br
      fi
    else
      printf "✅ Git LFS já está instalado."; br
    fi
    ;;

  *)
    error "Sistema operacional não suportado: $(uname -s)"
    ;;
esac

# Verifica zsh
if ! command_exists zsh; then
  error "zsh não encontrado após a etapa de instalação. Verifique os logs acima e tente novamente."
fi

# Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    printf "🎨 Instalando Oh My Zsh..."; br
  if [[ "$OS" == "windows" ]]; then
    if ! git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" >/dev/null 2>&1; then
      error "Falha ao clonar o Oh My Zsh."
    fi
  else
    _omz_installer="$(mktemp)"
    if ! curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$_omz_installer" \
      || ! sh "$_omz_installer" "" --unattended; then
      rm -f "$_omz_installer"
      error "Falha ao instalar o Oh My Zsh."
    fi
    rm -f "$_omz_installer"
  fi
    printf "✅ Oh My Zsh instalado com sucesso."; br
else
    printf "✅ Oh My Zsh já está instalado."; br
fi

# Zsh como shell padrão (Linux)
if [[ "$OS" == "linux" ]]; then
    if [ "$SHELL" != "/usr/bin/zsh" ]; then
        if sudo chsh -s "$(which zsh)" "$USER"; then
            printf "🐚 Zsh definido como shell padrão.\n"
        else
            printf "⚠️ Não foi possível definir Zsh como padrão.\n"
        fi
    else
        printf "🐚 Zsh definido como shell padrão.\n"
    fi
elif [[ "$OS" == "windows" ]]; then
  # No Git Bash, chsh não está disponível.
  true
fi

# Plugins Zsh
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
PLUGINS_DIR="$ZSH_CUSTOM/plugins"
THEMES_DIR="$ZSH_CUSTOM/themes"

# zsh-autosuggestions
if [ ! -d "$PLUGINS_DIR/zsh-autosuggestions" ]; then
    printf "🧩 Instalando o plugin zsh-autosuggestions..."; br
  if ! git clone https://github.com/zsh-users/zsh-autosuggestions "$PLUGINS_DIR/zsh-autosuggestions" >/dev/null 2>&1; then
    error "Falha ao clonar o plugin zsh-autosuggestions."
  fi
    printf "✅ zsh-autosuggestions instalado com sucesso."; br
else
    printf "✅ zsh-autosuggestions já está instalado."; br
fi

# zsh-syntax-highlighting
if [ ! -d "$PLUGINS_DIR/zsh-syntax-highlighting" ]; then
    printf "🧩 Instalando o plugin zsh-syntax-highlighting..."; br
  if ! git clone https://github.com/zsh-users/zsh-syntax-highlighting "$PLUGINS_DIR/zsh-syntax-highlighting" >/dev/null 2>&1; then
    error "Falha ao clonar o plugin zsh-syntax-highlighting."
  fi
    printf "✅ zsh-syntax-highlighting instalado com sucesso."; br
else
    printf "✅ zsh-syntax-highlighting já está instalado."; br
fi

# Powerlevel10k
if [ ! -d "$THEMES_DIR/powerlevel10k" ]; then
    printf "🎨 Instalando tema Powerlevel10k..."; br
  if ! git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$THEMES_DIR/powerlevel10k" >/dev/null 2>&1; then
    error "Falha ao clonar o tema Powerlevel10k."
  fi
    printf "✅ Powerlevel10k instalado com sucesso."; br
else
    printf "✅ Powerlevel10k já está instalado."; br
fi

printf "✅ Dependências sincronizadas com sucesso!"; br
