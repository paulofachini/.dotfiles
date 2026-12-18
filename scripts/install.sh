#!/bin/bash
# =====================================================================================
# 📦 install.sh - Script de instalação automatizada dos .dotfiles
#
# Instala e configura automaticamente o ambiente de desenvolvimento completo:
# - Dependências essenciais (git, zsh, curl, build-essential)
# - Configuração de locale para pt_BR.UTF-8
# - Oh My Zsh + Powerlevel10k theme
# - Plugins: zsh-autosuggestions e zsh-syntax-highlighting
# - Symlinks para configurações personalizadas
# - Detecção de ambiente Docker para comportamento adequado
#
# Uso: ./install.sh ou bash -c "$(curl -fsSL URL)"
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 3.7.0
# Licença: MIT
# Dependências: bash, curl, git | Linux: sudo (apt-get) | Windows: Git Bash (tar, powershell.exe), winget opcional
# Plataformas: Linux/WSL (Ubuntu/Debian) | Windows/Git Bash | macOS
# =====================================================================================

set -e # Encerra o script se um comando falhar

# Carrega funções utilitárias compartilhadas
# Quando executado via curl pipe, BASH_SOURCE[0] fica vazio e utils.sh não
# está disponível localmente — define as funções mínimas necessárias inline.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/utils.sh" ]]; then
  # shellcheck source=scripts/utils.sh
  source "$SCRIPT_DIR/utils.sh"
else
  # Fallback inline para execução via curl pipe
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

# Auto-detecta o branch a partir do clone local quando DOTFILES_REF não foi fornecido.
# Útil quando o script é executado diretamente de um clone (bash scripts/install.sh)
# em vez de via curl pipe — elimina a dependência de export DOTFILES_REF= no shell.
if [[ -z "$DOTFILES_REF" && -n "${BASH_SOURCE[0]}" && -e "$SCRIPT_DIR/../.git" ]]; then
  _detected_ref=$(cd "$SCRIPT_DIR/.." && git rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  if [[ -n "$_detected_ref" && "$_detected_ref" != "HEAD" ]]; then
    DOTFILES_REF="$_detected_ref"
  fi
fi

# Ref padrão para operações de clone/update do repositório de dotfiles.
DOTFILES_REF_EFFECTIVE="${DOTFILES_REF:-main}"

# Prioridade de resolução de arquivos auxiliares (usado por fetch_repo_file):
# 1) DOTFILES_RAW_BASE explícito (URL completa)
# 2) DOTFILES_REF_EFFECTIVE (= DOTFILES_REF se fornecido, senão "main")
#    Usa _EFFECTIVE (não $DOTFILES_REF direto) para garantir valor mesmo quando
#    a variável não é propagada via env inline em alguns shells (ex: MSYS2 zsh).
CANDIDATE_BASES=()
if [[ -n "${DOTFILES_RAW_BASE:-}" ]]; then
  CANDIDATE_BASES+=("$DOTFILES_RAW_BASE")
else
  CANDIDATE_BASES+=("https://raw.githubusercontent.com/paulofachini/.dotfiles/$DOTFILES_REF_EFFECTIVE")
fi

# Obtém um arquivo auxiliar do repositório e imprime o caminho local:
# usa a cópia do clone (execução a partir do repositório) ou baixa do raw
# (execução via curl pipe). Retorna 1 se nenhuma origem funcionar.
fetch_repo_file() {
  local relpath="$1" dest base
  if [[ -f "$SCRIPT_DIR/../$relpath" ]]; then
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

# Diretório de instalação dos dotfiles (permite override para testes)
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

printf "📦 Verificando e instalando dependências..."; br

case "$OS" in
  linux)
    printf "🐧 Detectado sistema Linux (Ubuntu/Debian)."; br

    # O instalador cobre apenas Ubuntu/Debian (apt). Outras distros (Fedora, Arch,
    # openSUSE) não são suportadas por enquanto — falhar aqui com uma mensagem
    # clara evita o erro obscuro de "apt-get: comando não encontrado".
    if ! command_exists apt-get; then
      error "Este instalador suporta apenas Ubuntu/Debian (apt). Instale manualmente: git, zsh, curl, wget, unzip, tree, build-essential, ca-certificates e locales."
    fi

    sudo apt-get update -y

    # Pacotes essenciais vêm do manifesto os/linux/Aptfile (cópia local
    # ou baixada do raw). fastfetch e gh ficam fora: têm fallback próprio abaixo.
    PACKAGES_FILE="$(fetch_repo_file "os/linux/Aptfile")" || \
      error "Não foi possível obter os/linux/Aptfile (clone local ou raw do repositório)."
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
    # fastfetch é o sucessor do screenfetch (abandonado); as caídas cobrem
    # versões do Ubuntu onde ele ainda não está nos repositórios.
    sudo apt-get install -y fastfetch || sudo apt-get install -y neofetch || sudo apt-get install -y screenfetch || \
      printf "⚠️ Nenhum utilitário de info (fastfetch/neofetch/screenfetch) disponível. Pulando."; br
    sudo update-ca-certificates

    # Instalar GitHub CLI (apt ou repositório oficial como fallback)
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

    # 1. Verificar/Instalar Homebrew
    # Garante o brew no PATH da sessão atual quando já instalado mas fora do PATH.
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
      # O instalador não altera o PATH da sessão atual; carrega o shellenv agora.
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      else
        error "Homebrew não encontrado após a instalação. Abra um novo terminal e execute novamente."
      fi
    fi

    # 2. Instalar pacotes e casks do Brewfile (idempotente via brew bundle)
    printf "📦 Verificando e instalando dependências..."; br
    BREWFILE="$(fetch_repo_file "os/macos/Brewfile")" || \
      error "Não foi possível obter os/macos/Brewfile (clone local ou raw do repositório)."
    if brew bundle check --file="$BREWFILE" >/dev/null 2>&1; then
      printf "✅ Todas as dependências já estão instaladas."; br
    else
      # HOMEBREW_BUNDLE_NO_LOCK evita gerar Brewfile.lock.json no repositório.
      yes | HOMEBREW_BUNDLE_NO_LOCK=1 brew bundle --file="$BREWFILE"
    fi

    # 3. Iniciar Colima e Docker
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

    # 4. Definir Zsh como shell padrão (usa versão nativa do macOS)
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

    # Suporta tanto execução local quanto via curl pipe.
    # Quando install.sh é executado remotamente, baixa o helper de Windows em tempo de execução.
    INSTALL_ZSH_SCRIPT="$SCRIPT_DIR/install-zsh-gitbash.sh"
    if [[ ! -f "$INSTALL_ZSH_SCRIPT" ]]; then
      TMP_INSTALL_ZSH_SCRIPT="$(mktemp)"
      HELPER_DOWNLOADED=0

      # Prioridade de resolução definida em fetch_repo_file (topo do script):
      # DOTFILES_RAW_BASE explícito ou DOTFILES_REF_EFFECTIVE (ref atual ou "main").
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

    # Instalar GitHub CLI no Windows
    if ! command_exists gh; then
      printf "🐙 Instalando GitHub CLI no Windows..."; br
      # --silent e os acordos evitam travar em prompts interativos do winget.
      if winget install --id GitHub.cli --silent --accept-source-agreements --accept-package-agreements >/dev/null 2>&1; then
        printf "✅ GitHub CLI instalado com sucesso."; br
      else
        printf "⚠️ GitHub CLI não pode ser instalado automaticamente."; br
        printf "   Instale manualmente: https://github.com/cli/cli/releases"; br
      fi
    else
      printf "✅ GitHub CLI já está instalado."; br
    fi

    # Instalar Git LFS no Windows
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

if ! command_exists zsh; then
  error "zsh não encontrado após a etapa de instalação. Verifique os logs acima e tente novamente."
fi

# Instalar Oh My Zsh (se não estiver instalado)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    printf "🎨 Instalando Oh My Zsh..."; br
  if [[ "$OS" == "windows" ]]; then
    # No Git Bash, mantém clone direto para evitar dependência do instalador oficial.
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

# Definir Zsh como shell padrão
if [[ "$OS" == "linux" ]]; then
    # No Linux, usa chsh para definir o shell padrão via PAM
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
  # A orientação para Windows Terminal é exibida uma única vez ao final da instalação.
  true
fi

# Instalar plugins externos do Zsh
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

# Instalar tema Powerlevel10k
if [ ! -d "$THEMES_DIR/powerlevel10k" ]; then
    printf "🎨 Instalando tema Powerlevel10k..."; br
  if ! git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$THEMES_DIR/powerlevel10k" >/dev/null 2>&1; then
    error "Falha ao clonar o tema Powerlevel10k."
  fi
    printf "✅ Powerlevel10k instalado com sucesso."; br
else
    printf "✅ Powerlevel10k já está instalado."; br
fi

# Clonar o repositório .dotfiles ou atualizar se já existir
if [ ! -d "$DOTFILES_DIR" ]; then
  printf "📂 Clonando o repositório .dotfiles..."; br
  # Sem --single-branch: o dotupdate precisa alternar entre quaisquer branches.
  if ! git clone --branch "$DOTFILES_REF_EFFECTIVE" https://github.com/paulofachini/.dotfiles.git "$DOTFILES_DIR" >/dev/null 2>&1; then
    error "Falha ao clonar o repositório .dotfiles (ref: $DOTFILES_REF_EFFECTIVE)."
  fi
  printf "✅ Repositório .dotfiles clonado com sucesso."; br
else
  printf "📂 Atualizando o repositório .dotfiles..."; br
    cd "$DOTFILES_DIR" || error "Não foi possível acessar $DOTFILES_DIR."
    # Pular atualização se estiver em container (evita conflitos com arquivos copiados)
    if [ -z "$DOCKER_CONTAINER" ]; then
      if ! git fetch -q origin; then
        error "Falha ao buscar alterações do repositório .dotfiles."
      fi

      TARGET_REF="$DOTFILES_REF_EFFECTIVE"
      if ! git show-ref --verify --quiet "refs/remotes/origin/$TARGET_REF"; then
        printf "⚠️ Ref '%s' não encontrada no remoto. Usando 'main'." "$TARGET_REF"; br
        TARGET_REF="main"
      fi

      # Garante que a branch local alvo exista e esteja ativa antes de sincronizar.
      if git show-ref --verify --quiet "refs/heads/$TARGET_REF"; then
        if ! git switch "$TARGET_REF" >/dev/null 2>&1; then
          error "Falha ao trocar para a branch $TARGET_REF."
        fi
      else
        if ! git switch -c "$TARGET_REF" --track "origin/$TARGET_REF" >/dev/null 2>&1; then
          error "Falha ao criar a branch local $TARGET_REF."
        fi
      fi

      if ! git reset --hard "origin/$TARGET_REF" >/dev/null 2>&1; then
        error "Falha ao sincronizar a branch $TARGET_REF."
      fi
      # -fd (sem -x): preserva arquivos ignorados gerados localmente, como zsh/.p10k.zsh
      if ! git clean -fd -q; then
        error "Falha ao limpar arquivos não rastreados do repositório .dotfiles."
      fi
        printf "✅ Repositório .dotfiles atualizado com sucesso."; br
    else
        printf "⚠️ Pulando atualização do repositório (ambiente container)."; br
    fi
fi

# Definir permissões de execução para todos os scripts
chmod +x "$DOTFILES_DIR/scripts/"*.sh

# Seleciona o tema do Powerlevel10k apenas se ainda não houver tema aplicado.
# DOTFILES_THEME (1|2|3) é encaminhado como argumento, valendo também no
# terminal interativo; sem a variável, o select-theme.sh decide (menu com TTY,
# padrão sem TTY). Temas já aplicados são preservados.
if [ ! -f "$DOTFILES_DIR/zsh/.p10k.zsh" ]; then
  if [[ -n "${DOTFILES_THEME:-}" ]]; then
    "$DOTFILES_DIR/scripts/select-theme.sh" "$DOTFILES_THEME"
  else
    "$DOTFILES_DIR/scripts/select-theme.sh"
  fi
fi

# Executar o script de restauração para criar os symlinks
"$DOTFILES_DIR/scripts/restore.sh"

# Banner de boas-vindas e instalação concluída!
"$DOTFILES_DIR/scripts/banner.sh"

# Orientação para WSL: .wslconfig pertence ao perfil do Windows, não ao $HOME do WSL,
# por isso não pode ser um symlink gerenciado pelo restore.sh.
# Checagens extras evitam falso positivo: container Docker no host WSL também tem
# "microsoft" em /proc/version, mas não tem /mnt/c nem usuário do Windows.
if [[ "$OS" == "linux" ]] && grep -qi microsoft /proc/version 2>/dev/null \
  && [[ -d /mnt/c ]] && [[ ! -f /.dockerenv && "${DOCKER_CONTAINER:-}" != "true" ]]; then
  _wsl_profile="$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$_wsl_profile" ]]; then
    _wsl_profile="/mnt/c/Users/$USER"
  fi
  if [[ -n "$_wsl_profile" && -d "$_wsl_profile" && ! -f "$_wsl_profile/.wslconfig" ]]; then
    br
    printf "⚙️ Para ajustar memória/CPU do WSL2, copie um dos arquivos para o seu perfil do Windows:\n"
    printf "   cp ~/.dotfiles/os/linux/.wslconfig_desktop \"%s/.wslconfig\"\n" "$_wsl_profile"
    printf "   (alternativas: .wslconfig_desktop | .wslconfig_note — veja a seção de estrutura do README)\n"
  fi
fi

# Orientação final para criar perfil ZSH com Git Bash no Windows Terminal
if [[ "$OS" == "windows" ]]; then
    br
    # shellcheck source=scripts/messages.sh
    source "$DOTFILES_DIR/scripts/messages.sh"
    show_windows_terminal_guidance
fi

# Verifica se o arquivo .p10k.zsh foi criado corretamente
if [ ! -f "$DOTFILES_DIR/zsh/.p10k.zsh" ]; then
    printf "⚠️ Arquivo .p10k.zsh não encontrado, restaurando arquivo padrão."; br
    cp "$DOTFILES_DIR/zsh/.p10k-clean.zsh" "$DOTFILES_DIR/zsh/.p10k.zsh"
fi
