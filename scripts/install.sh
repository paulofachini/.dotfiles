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
# Versão: 3.8.4
# Licença: MIT
# Dependências: bash, curl, git | Linux: sudo (apt-get) | Windows: Git Bash (tar, powershell.exe), winget opcional
# Plataformas: Linux/WSL (Ubuntu/Debian) | Windows/Git Bash | macOS
# =====================================================================================

set -e # Encerra o script se um comando falhar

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

# Constrói URL raw do GitHub: branches com / precisam de refs/heads/
if [[ "$DOTFILES_REF_EFFECTIVE" == */* ]]; then
  DOTFILES_RAW_REF="refs/heads/$DOTFILES_REF_EFFECTIVE"
else
  DOTFILES_RAW_REF="$DOTFILES_REF_EFFECTIVE"
fi

# Prioridade de resolução de arquivos auxiliares (usado por fetch_repo_file):
# 1) DOTFILES_RAW_BASE explícito (URL completa)
# 2) DOTFILES_REF_EFFECTIVE (= DOTFILES_REF se fornecido, senão "main")
#    Usa _EFFECTIVE (não $DOTFILES_REF direto) para garantir valor mesmo quando
#    a variável não é propagada via env inline em alguns shells (ex: MSYS2 zsh).
CANDIDATE_BASES=()
if [[ -n "${DOTFILES_RAW_BASE:-}" ]]; then
  CANDIDATE_BASES+=("$DOTFILES_RAW_BASE")
else
  CANDIDATE_BASES+=("https://raw.githubusercontent.com/paulofachini/.dotfiles/$DOTFILES_RAW_REF")
fi

# Obtém um arquivo auxiliar do repositório e imprime o caminho local:
# usa a cópia do clone (execução a partir do repositório) ou baixa do raw
# (execução via curl pipe). Retorna 1 se nenhuma origem funcionar.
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

# Diretório de instalação dos dotfiles (permite override para testes)
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

# Sincronizar dependências (delegado para sync-deps.sh)
# Usa fetch_repo_file para funcionar tanto no clone local quanto via curl pipe
SYNC_DEPS_SCRIPT="$(fetch_repo_file "scripts/sync-deps.sh")" || \
  error "Não foi possível obter scripts/sync-deps.sh."
bash "$SYNC_DEPS_SCRIPT"
# Se foi baixado (curl pipe), limpa o temp
[[ "$SYNC_DEPS_SCRIPT" != "$SCRIPT_DIR/../scripts/sync-deps.sh" ]] && rm -f "$SYNC_DEPS_SCRIPT"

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
