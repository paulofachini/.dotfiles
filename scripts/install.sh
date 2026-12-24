#!/bin/bash
# =====================================================================================
# 📦 install.sh - Script de instalação automatizada dos .dotfiles
#
# Instala e configura automaticamente o ambiente de desenvolvimento completo:
# - Dependências essenciais (git, zsh, curl, build-essential)
# - Configuração de locale para pt_BR.UTF-8
# - Oh My Zsh (com plugins) + Powerlevel10k theme
# - Symlinks para configurações personalizadas
# - Detecção de ambiente Docker para comportamento adequado
#
# Uso: ./install.sh ou bash -c "$(curl -fsSL URL)"
# Canais: DOTFILES_CHANNEL=stable (padrão, última release) ou branch/tag
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 3.10.2
# Licença: MIT
# Dependências: bash, curl, git | Linux: sudo (apt-get) | macOS: Homebrew
# Plataformas: Linux/WSL (Ubuntu/Debian) | macOS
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
      *)                    echo "unknown" ;;
    esac
  }
  br()             { local n="${1:-1}"; for ((i=0;i<n;i++)); do printf "\n"; done; }
  error()          { printf "❌ %s" "$1"; br; exit 1; }
  command_exists() { command -v "$1" >/dev/null 2>&1; }
fi

OS=$(detect_os)

# Diretório de instalação dos dotfiles (permite override para testes)
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

# Repositório de origem (permite override para testes)
REPO_SLUG="${DOTFILES_REPO_SLUG:-paulofachini/.dotfiles}"
REPO_URL="https://github.com/$REPO_SLUG.git"

# Codifica os caracteres que quebram o path/URL de uma ref Git
urlencode_ref() {
  local ref="$1"
  ref="${ref//%/%25}"
  ref="${ref//#/%23}"
  ref="${ref//\?/%3F}"
  printf '%s' "$ref"
}

# Resolve o canal de instalação/atualização:
# 1) DOTFILES_CHANNEL explícito
# 2) DOTFILES_REF (compatibilidade com testes/CI)
# 3) canal gravado no clone existente (dotfiles.channel)
# 4) branch do clone local (execução via bash scripts/install.sh)
# 5) padrão: stable (última GitHub Release)
if [[ -z "${DOTFILES_CHANNEL:-}" && -z "${DOTFILES_REF:-}" && -e "$DOTFILES_DIR/.git" ]]; then
  _stored_channel="$(git -C "$DOTFILES_DIR" config --local --get dotfiles.channel 2>/dev/null || true)"
  if [[ -n "$_stored_channel" ]]; then
    DOTFILES_CHANNEL="$_stored_channel"
  fi
fi
if [[ -z "${DOTFILES_CHANNEL:-}" && -z "${DOTFILES_REF:-}" \
  && -n "${BASH_SOURCE[0]}" && -e "$SCRIPT_DIR/../.git" ]]; then
  _detected_ref=$(cd "$SCRIPT_DIR/.." && git rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  if [[ -n "$_detected_ref" && "$_detected_ref" != "HEAD" ]]; then
    DOTFILES_CHANNEL="$_detected_ref"
  fi
fi
DOTFILES_CHANNEL="${DOTFILES_CHANNEL:-${DOTFILES_REF:-stable}}"

# Obtém scripts/update.sh do próprio bootstrap (fonte única da lógica de canais).
# Em modo local usa a cópia do clone; em curl pipe tenta o próprio canal
# (heads/tags) e cai para a main (bootstrap compatível com releases antigas).
if [[ $_is_curl_pipe -eq 0 && -f "$SCRIPT_DIR/update.sh" ]]; then
  UPDATE_SCRIPT="$SCRIPT_DIR/update.sh"
else
  UPDATE_SCRIPT="$(mktemp)"
  _update_urls=()
  if [[ "$DOTFILES_CHANNEL" != "stable" ]]; then
    _encoded_channel="$(urlencode_ref "$DOTFILES_CHANNEL")"
    _update_urls+=("https://raw.githubusercontent.com/$REPO_SLUG/refs/heads/$_encoded_channel/scripts/update.sh")
    _update_urls+=("https://raw.githubusercontent.com/$REPO_SLUG/refs/tags/$_encoded_channel/scripts/update.sh")
  fi
  _update_urls+=("https://raw.githubusercontent.com/$REPO_SLUG/main/scripts/update.sh")
  _update_fetched=0
  for _update_url in "${_update_urls[@]}"; do
    if curl -fsSL "$_update_url" -o "$UPDATE_SCRIPT"; then
      _update_fetched=1
      break
    fi
  done
  if [[ "$_update_fetched" -ne 1 ]]; then
    error "Não foi possível obter scripts/update.sh."
  fi
fi

# Resolve o canal para uma ref concreta: "tag <ref>" ou "branch <ref>"
if ! _resolved="$(bash "$UPDATE_SCRIPT" resolve "$DOTFILES_CHANNEL")"; then
  error "Não foi possível resolver o canal '$DOTFILES_CHANNEL'."
fi
TARGET_KIND="${_resolved%% *}"
TARGET_REF="${_resolved#* }"
if [[ -z "$TARGET_KIND" || -z "$TARGET_REF" ]]; then
  error "Resolução inválida para o canal '$DOTFILES_CHANNEL'."
fi

# Base raw do ref alvo (usada para baixar arquivos auxiliares via curl pipe)
CANDIDATE_BASES=()
if [[ -n "${DOTFILES_RAW_BASE:-}" ]]; then
  CANDIDATE_BASES+=("$DOTFILES_RAW_BASE")
else
  _encoded_target_ref="$(urlencode_ref "$TARGET_REF")"
  if [[ "$TARGET_KIND" == "tag" ]]; then
    CANDIDATE_BASES+=("https://raw.githubusercontent.com/$REPO_SLUG/refs/tags/$_encoded_target_ref")
  else
    CANDIDATE_BASES+=("https://raw.githubusercontent.com/$REPO_SLUG/refs/heads/$_encoded_target_ref")
  fi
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

# Sincronizar dependências (delegado para sync-deps.sh)
# Usa fetch_repo_file para funcionar tanto no clone local quanto via curl pipe
SYNC_DEPS_SCRIPT="$(fetch_repo_file "scripts/sync-deps.sh")" || \
  error "Não foi possível obter scripts/sync-deps.sh (o canal '$DOTFILES_CHANNEL' pode ser de um layout anterior ao instalador atual)."
# Garante que sync-deps.sh também baixe manifestos do ref alvo (canal)
DOTFILES_RAW_BASE="${CANDIDATE_BASES[0]}" bash "$SYNC_DEPS_SCRIPT"
# Se foi baixado (curl pipe), limpa o temp
[[ "$SYNC_DEPS_SCRIPT" != "$SCRIPT_DIR/../scripts/sync-deps.sh" ]] && rm -f "$SYNC_DEPS_SCRIPT"

# Clonar o repositório .dotfiles ou atualizar se já existir
if [ ! -d "$DOTFILES_DIR" ]; then
  printf "📂 Clonando o repositório .dotfiles (canal: %s, ref: %s)...\n" "$DOTFILES_CHANNEL" "$TARGET_REF"
  # Sem --single-branch: o dotupdate precisa alternar entre canais/branches.
  if ! git clone --branch "$TARGET_REF" "$REPO_URL" "$DOTFILES_DIR" >/dev/null 2>&1; then
    error "Falha ao clonar o repositório .dotfiles (canal: $DOTFILES_CHANNEL, ref: $TARGET_REF)."
  fi
  # Persiste o nome do canal (não a tag resolvida) no config local do clone
  git -C "$DOTFILES_DIR" config --local dotfiles.channel "$DOTFILES_CHANNEL"
  printf "✅ Repositório .dotfiles clonado com sucesso."; br
else
  printf "📂 Atualizando o repositório .dotfiles..."; br
  # Pular atualização se estiver em container (evita conflitos com arquivos copiados)
  if [ -z "$DOCKER_CONTAINER" ]; then
    if ! bash "$UPDATE_SCRIPT" apply "$DOTFILES_CHANNEL"; then
      error "Falha ao atualizar o repositório .dotfiles."
    fi
    printf "✅ Repositório .dotfiles atualizado com sucesso."; br
  else
    printf "⚠️ Pulando atualização do repositório (ambiente container)."; br
  fi
fi

# Definir permissões de execução para todos os scripts
chmod +x "$DOTFILES_DIR/scripts/"*.sh

# Seleciona o tema do Powerlevel10k apenas se ainda não houver tema aplicado.
# DOTFILES_THEME (número do menu ou slug) é encaminhado como argumento, valendo também no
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
    printf "⚙️ Para ajustar memória/CPU do WSL2, copie o arquivo para o seu perfil do Windows:\n"
    printf "   cp ~/.dotfiles/os/linux/.wslconfig_desktop \"%s/.wslconfig\"\n" "$_wsl_profile"
  fi
fi

# Verifica se o arquivo .p10k.zsh foi criado corretamente
if [ ! -f "$DOTFILES_DIR/zsh/.p10k.zsh" ]; then
    printf "⚠️ Arquivo .p10k.zsh não encontrado, restaurando arquivo padrão."; br
    cp "$DOTFILES_DIR/zsh/themes/.p10k-clean.zsh" "$DOTFILES_DIR/zsh/.p10k.zsh"
fi
