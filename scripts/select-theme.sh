#!/bin/bash
# =====================================================================================
# 🎨 select-theme.sh - Seleção interativa de tema Powerlevel10k
#
# Permite ao usuário escolher um dos temas visuais para o prompt do Zsh:
# - Temas pré-existentes definidos em zsh/themes/themes.conf
# - Temas locais salvos em ~/.dotfiles-themes
# - Personalização própria com o `p10k configure`
#
# O tema selecionado é copiado para zsh/.p10k.zsh, sobrescrevendo o anterior.
# Uso: ./select-theme.sh [número|slug] (chamado pelo install.sh ou manualmente)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 3.0.3
# Licença: MIT
# Dependências: bash, zsh, Powerlevel10k
# =====================================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ZSH_DIR="$DOTFILES_DIR/zsh"
THEMES_DIR="$ZSH_DIR/themes"
THEMES_MANIFEST="$THEMES_DIR/themes.conf"
LOCAL_THEMES_DIR="$HOME/.dotfiles-themes"

BOLD=$'\033[1m'
RESET=$'\033[0m'
BLUE=$'\033[38;2;29;85;166m'

theme_slugs=()
theme_names=()
theme_descs=()
theme_files=()
local_slugs=()

# Carrega os temas pré-existentes do manifesto e os temas locais salvos
load_themes() {
  local slug name desc file path base

  if [[ ! -f "$THEMES_MANIFEST" ]]; then
    printf "❌ Manifesto de temas não encontrado: %s\n" "$THEMES_MANIFEST" >&2
    return 1
  fi

  while IFS='|' read -r slug name desc file || [[ -n "$slug" ]]; do
    [[ -z "$slug" || "$slug" == \#* ]] && continue
    theme_slugs+=("$slug")
    theme_names+=("$name")
    theme_descs+=("$desc")
    theme_files+=("$file")
  done < "$THEMES_MANIFEST"

  if [[ -d "$LOCAL_THEMES_DIR" ]]; then
    for path in "$LOCAL_THEMES_DIR"/*.zsh; do
      [[ -f "$path" ]] || continue
      base="$(basename "$path" .zsh)"
      local_slugs+=("$base")
    done
  fi
}

# Método que realiza a troca dos temas (aceita número do menu ou slug)
set_theme() {
  local choice="${1:-}"
  local slug="" name="" source_path=""
  local total_builtin=${#theme_slugs[@]}
  local total_local=${#local_slugs[@]}
  local i number

  if [[ "$choice" =~ ^[0-9]+$ ]]; then
    number=$((10#$choice))
    if (( number >= 1 && number <= total_builtin )); then
      i=$((number - 1))
      slug="${theme_slugs[$i]}"
      name="${theme_names[$i]}"
      source_path="$THEMES_DIR/${theme_files[$i]}"
    elif (( number > total_builtin && number <= total_builtin + total_local )); then
      i=$((number - total_builtin - 1))
      slug="${local_slugs[$i]}"
      name="🎨 $slug"
      source_path="$LOCAL_THEMES_DIR/$slug.zsh"
    fi
  elif [[ -n "$choice" ]]; then
    for (( i=0; i<total_builtin; i++ )); do
      if [[ "${theme_slugs[$i]}" == "$choice" ]]; then
        slug="${theme_slugs[$i]}"
        name="${theme_names[$i]}"
        source_path="$THEMES_DIR/${theme_files[$i]}"
        break
      fi
    done
    if [[ -z "$source_path" ]]; then
      for (( i=0; i<total_local; i++ )); do
        if [[ "${local_slugs[$i]}" == "$choice" ]]; then
          slug="${local_slugs[$i]}"
          name="🎨 $slug"
          source_path="$LOCAL_THEMES_DIR/$slug.zsh"
          break
        fi
      done
    fi
  fi

  # Entrada vazia ou desconhecida: mantém o comportamento de aplicar o tema padrão
  if [[ -z "$source_path" ]]; then
    slug="${theme_slugs[0]}"
    name="${theme_names[0]}"
    source_path="$THEMES_DIR/${theme_files[0]}"
  fi

  if ! cp "$source_path" "$ZSH_DIR/.p10k.zsh"; then
    printf "❌ Não foi possível aplicar o tema: %s\n" "$source_path" >&2
    return 1
  fi
  br
  printf "%s%s🎨 Tema selecionado:%s %s%s%s\n" "$BOLD" "$BLUE" "$RESET" "$BOLD" "$name" "$RESET"
}

# Salva o tema atual em ~/.dotfiles-themes com um nome escolhido pelo usuário
save_local_theme() {
  local theme_name slug answer target

  printf "Nome do tema (use letras, números e hífen): "
  read -r theme_name || theme_name=""
  slug="$(printf '%s' "$theme_name" | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"

  if [[ -z "$slug" ]]; then
    printf "❌ Nome inválido; o tema não foi salvo.\n" >&2
    return 1
  fi

  target="$LOCAL_THEMES_DIR/$slug.zsh"
  if [[ -e "$target" ]]; then
    printf "⚠️ Tema local '%s' já existe. Sobrescrever? [s/N]: " "$slug"
    read -r answer || answer=""
    case "$answer" in
      s|S|y|Y|sim|SIM) ;;
      *)
        printf "⏭️ Tema local não foi sobrescrito.\n"
        return 0
        ;;
    esac
  fi

  if ! mkdir -p "$LOCAL_THEMES_DIR" || ! cp "$ZSH_DIR/.p10k.zsh" "$target"; then
    printf "❌ Não foi possível salvar o tema local em %s\n" "$target" >&2
    return 1
  fi
  printf "💾 Tema local salvo em %s\n" "$target"
  printf "   Ele estará disponível no menu do dotfiles_theme.\n"
}

# Restaura conteúdo e symlink de um arquivo gerenciado após o wizard
restore_symlink_if_needed() {
  local link="$1"
  local target="$2"
  local was_symlink="$3"

  if [[ "$was_symlink" -eq 1 ]]; then
    if [[ ! -L "$link" || ! "$link" -ef "$target" ]]; then
      rm -f "$link"
      ln -s "$target" "$link"
    fi
  fi
}

# Configura um tema próprio via p10k configure, protegendo .zshrc e backups
configure_custom_theme() {
  local p10k_theme="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme"
  local zshrc_src="$ZSH_DIR/.zshrc"
  local p10k_target="$ZSH_DIR/.p10k.zsh"
  local backup_dir zshrc_backup p10k_backup
  local had_p10k=0 zshrc_was_symlink=0 p10k_was_symlink=0 wizard_status
  local answer

  if [[ ! -r "$p10k_theme" ]]; then
    printf "❌ Powerlevel10k não encontrado em %s\n" "$p10k_theme" >&2
    return 1
  fi
  if [[ ! -t 0 || ! -t 1 ]]; then
    printf "❌ A personalização com p10k configure requer um terminal interativo.\n" >&2
    return 1
  fi

  backup_dir="$(mktemp -d)" || {
    printf "❌ Não foi possível criar diretório temporário de backup.\n" >&2
    return 1
  }
  zshrc_backup="$backup_dir/.zshrc"
  p10k_backup="$backup_dir/.p10k.zsh"

  if [[ -f "$zshrc_src" ]]; then
    cp "$zshrc_src" "$zshrc_backup"
  fi
  if [[ -f "$p10k_target" ]]; then
    cp "$p10k_target" "$p10k_backup"
    had_p10k=1
  fi
  if [[ -L "$HOME/.zshrc" && "$HOME/.zshrc" -ef "$zshrc_src" ]]; then
    zshrc_was_symlink=1
  fi
  if [[ -L "$HOME/.p10k.zsh" && "$HOME/.p10k.zsh" -ef "$p10k_target" ]]; then
    p10k_was_symlink=1
  fi

  br
  printf "%s🛠️ Abrindo o p10k configure...%s\n" "$BOLD" "$RESET"
  printf "Alterações feitas pelo wizard em ~/.zshrc serão revertidas automaticamente.\n"
  br

  if POWERLEVEL9K_CONFIG_FILE="$p10k_target" P10K_THEME_FILE="$p10k_theme" \
    zsh -df -i -c 'source "$P10K_THEME_FILE" && p10k configure'; then
    wizard_status=0
  else
    wizard_status=$?
  fi

  if [[ -f "$zshrc_backup" ]] && ! cmp -s "$zshrc_backup" "$zshrc_src"; then
    cp "$zshrc_backup" "$zshrc_src"
    printf "⚠️ Alterações do p10k configure em zsh/.zshrc foram revertidas (já configuradas em setup.zsh/theme.zsh).\n"
  fi
  restore_symlink_if_needed "$HOME/.zshrc" "$zshrc_src" "$zshrc_was_symlink"
  restore_symlink_if_needed "$HOME/.p10k.zsh" "$p10k_target" "$p10k_was_symlink"

  if [[ "$wizard_status" -ne 0 || ! -s "$p10k_target" ]] || ! zsh -n "$p10k_target" 2>/dev/null; then
    if [[ "$had_p10k" -eq 1 ]]; then
      cp "$p10k_backup" "$p10k_target"
    else
      rm -f "$p10k_target"
    fi
    rm -rf "$backup_dir"
    printf "❌ Não foi possível aplicar o tema personalizado. Tema anterior restaurado.\n" >&2
    return 1
  fi
  rm -rf "$backup_dir"

  br
  printf "%s%s🎨 Tema personalizado aplicado:%s zsh/.p10k.zsh\n" "$BOLD" "$BLUE" "$RESET"
  printf "Para recarregar agora: source ~/.zshrc (ou dotfiles_reload)\n"
  br

  printf "Salvar este tema como tema local em %s? [s/N]: " "$LOCAL_THEMES_DIR"
  read -r answer || answer=""
  case "$answer" in
    s|S|y|Y|sim|SIM) save_local_theme || true ;;
  esac
}

# Lê a escolha caractere a caractere para permitir cancelar com Esc
read_theme_choice() {
  local key input=""
  local saved_stty

  saved_stty="$(stty -g 2>/dev/null)" || saved_stty=""
  if [[ -z "$saved_stty" ]] || ! stty -echo -icanon min 1 time 0 2>/dev/null; then
    read -r THEME_CHOICE || THEME_CHOICE=""
    return 0
  fi
  trap 'stty "$saved_stty" 2>/dev/null; exit 130' INT TERM
  trap 'stty "$saved_stty" 2>/dev/null' EXIT

  while IFS= read -r -n1 key; do
    case "$key" in
      $'\e')
        stty "$saved_stty" 2>/dev/null
        trap - INT TERM EXIT
        printf "\n"
        return 1
        ;;
      $'\n'|$'\r'|'')
        printf "\n"
        break
        ;;
      $'\177'|$'\b')
        if [[ -n "$input" ]]; then
          input="${input%?}"
          printf '\b \b'
        fi
        ;;
      *)
        input+="$key"
        printf '%s' "$key"
        ;;
    esac
  done

  stty "$saved_stty" 2>/dev/null
  trap - INT TERM EXIT
  THEME_CHOICE="$input"
  return 0
}

# Método que exibe a mensagem para o usuário escolher o tema
show_theme_selection() {
  local i number total_builtin=${#theme_slugs[@]} total_local=${#local_slugs[@]}

  br
  printf "%sSelecione um dos temas de sua preferência:%s\n\n" "$BOLD" "$RESET"
  printf "%sTemas pré-existentes:%s\n" "$BOLD" "$RESET"
  for (( i=0; i<total_builtin; i++ )); do
    number=$((i + 1))
    printf "  [%d] - %s%s%s: %s\n" "$number" "$BOLD" "${theme_names[$i]}" "$RESET" "${theme_descs[$i]}"
  done
  br

  if (( total_local > 0 )); then
    printf "%sTemas locais (%s):%s\n" "$BOLD" "$LOCAL_THEMES_DIR" "$RESET"
    for (( i=0; i<total_local; i++ )); do
      number=$((total_builtin + i + 1))
      printf "  [%d] - %s🎨 %s%s\n" "$number" "$BOLD" "${local_slugs[$i]}" "$RESET"
    done
    br
  fi

  printf "%sPersonalização%s\n" "$BOLD" "$RESET"
  printf "  [0] - 🛠️ Personalizar o seu próprio tema\n"
  printf "  [Esc] - ❌ Cancelar (manter o tema atual)\n\n"
  printf "Digite o número ou o nome (slug) do tema [Enter = padrão, Esc = cancelar]:%s " "$RESET"
  if read_theme_choice; then
    case "${THEME_CHOICE:-}" in
      0) configure_custom_theme ;;
      *) set_theme "${THEME_CHOICE:-}" ;;
    esac
  else
    br
    printf "%s🎨 Tema atual mantido.%s\n" "$BOLD" "$RESET"
  fi
  br
}

# Quebra linha N vezes
br() {
  local count="${1:-1}"
  for (( i=0; i<count; i++ )); do
    printf "\n"
  done
}

load_themes

# Se recebeu argumento, aplica diretamente (modo não-interativo: CI, test.sh)
# Sem TTY (ex.: curl pipe / automação), aplica o tema padrão ou DOTFILES_THEME.
# Caso contrário, exibe o menu interativo (uso manual).
if [[ -n "${1:-}" ]]; then
  if [[ "$1" == "0" ]]; then
    printf "❌ A opção de personalização (0) só pode ser usada no menu interativo.\n" >&2
    exit 1
  fi
  set_theme "$1"
elif [[ ! -t 0 ]]; then
  if [[ "${DOTFILES_THEME:-1}" == "0" ]]; then
    printf "❌ A opção de personalização (0) só pode ser usada no menu interativo.\n" >&2
    exit 1
  fi
  set_theme "${DOTFILES_THEME:-1}"
else
  show_theme_selection
fi
