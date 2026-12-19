#!/bin/bash
# =====================================================================================
# 🩺 dotdoctor.sh - Diagnóstico do ambiente dos .dotfiles
#
# Verifica a MÁQUINA (não o repositório, papel do test.sh):
# - Plataforma (Linux/macOS/Windows, WSL, Docker)
# - Ferramentas essenciais e GitHub CLI autenticado
# - Oh My Zsh, Powerlevel10k e tema do Powerlevel10k
# - Symlinks do $HOME conferindo com os/common/symlinks.conf
# - Shell padrão, locale pt_BR, configuração do Git e permissões locais
#
# Não altera nada no sistema: é somente leitura.
#
# Uso: bash scripts/dotdoctor.sh
# Dependências: bash, scripts/utils.sh (zsh e gh são verificados, não exigidos)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.0.1
# Licença: MIT
# =====================================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/utils.sh
source "$SCRIPT_DIR/utils.sh"

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
OS=$(detect_os)
# Usa o manifesto comum (idêntico para Linux, macOS e Windows)
CONFIG_FILE="$DOTFILES_DIR/os/common/symlinks.conf"

TOTAL_OK=0
TOTAL_WARN=0
TOTAL_FAIL=0

section() { printf "\n%s\n" "$1"; }
ok()   { printf "  ✅ %s\n" "$1"; TOTAL_OK=$((TOTAL_OK + 1)); }
warn() { printf "  ⚠️ %s\n" "$1"; TOTAL_WARN=$((TOTAL_WARN + 1)); }
fail() { printf "  ❌ %s\n" "$1"; TOTAL_FAIL=$((TOTAL_FAIL + 1)); }
info() { printf "  ℹ️ %s\n" "$1"; }

printf "🩺 Diagnóstico dos .dotfiles\n"
printf "   Repositório: %s\n" "$DOTFILES_DIR"

# ─────────────────────────────────────────────────────────────────────────────
section "🖥️ Plataforma"
# ─────────────────────────────────────────────────────────────────────────────
ok "Sistema detectado: $OS ($(uname -srm 2>/dev/null || echo 'uname indisponível'))"
if is_wsl; then
    info "Executando dentro do WSL"
fi
if is_docker; then
    info "Executando dentro de um container Docker"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🧰 Ferramentas"
# ─────────────────────────────────────────────────────────────────────────────
for tool in git zsh curl tar; do
    if command_exists "$tool"; then
        ok "$tool instalado ($(command -v "$tool"))"
    else
        fail "$tool não encontrado — reinstale com scripts/install.sh"
    fi
done

if command_exists gh; then
    ok "GitHub CLI instalado ($(command -v gh))"
else
    warn "GitHub CLI (gh) ausente — sem ele, 'gh pr/issue' não funcionam"
fi

if command_exists fastfetch || command_exists neofetch || command_exists screenfetch; then
    ok "Utilitário de info presente"
else
    warn "Nenhum utilitário de info (fastfetch/neofetch/screenfetch)"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🎨 Oh My Zsh e Powerlevel10k"
# ─────────────────────────────────────────────────────────────────────────────
if [ -d "$HOME/.oh-my-zsh" ]; then
    ok "Oh My Zsh instalado em ~/.oh-my-zsh"
else
    fail "Oh My Zsh ausente — reinstale com scripts/install.sh"
fi

ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ -d "$HOME/.oh-my-zsh/plugins/zsh-autosuggestions" ]; then
    ok "Plugin zsh-autosuggestions (OMZ)"
else
    fail "Plugin zsh-autosuggestions ausente no Oh My Zsh"
fi
if [ -d "$HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting" ]; then
    ok "Plugin zsh-syntax-highlighting (OMZ)"
else
    fail "Plugin zsh-syntax-highlighting ausente no Oh My Zsh"
fi
if [ -d "$ZSH_CUSTOM_DIR/themes/powerlevel10k" ]; then
    ok "Tema Powerlevel10k"
else
    fail "Tema Powerlevel10k ausente"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🎨 Tema do Powerlevel10k (~/.p10k.zsh)"
# ─────────────────────────────────────────────────────────────────────────────
P10K_FILE="$DOTFILES_DIR/zsh/.p10k.zsh"
if [ ! -f "$P10K_FILE" ]; then
    warn ".p10k.zsh não existe — o select-theme.sh cria na primeira instalação"
elif [ ! -s "$P10K_FILE" ]; then
    fail ".p10k.zsh está vazio — rode: bash $DOTFILES_DIR/scripts/select-theme.sh"
elif command_exists zsh && ! zsh -n "$P10K_FILE" 2>/dev/null; then
    fail ".p10k.zsh tem erro de sintaxe — rode: bash $DOTFILES_DIR/scripts/select-theme.sh"
else
    ok ".p10k.zsh presente e válido"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🔗 Symlinks do \$HOME"
# ─────────────────────────────────────────────────────────────────────────────
if [ ! -f "$CONFIG_FILE" ]; then
    fail "Manifesto não encontrado: $CONFIG_FILE"
else
    LINKS_OK=0
    LINKS_BAD=0
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            ''|'#'*) continue ;;
        esac
        read -r source_path target_path <<< "$line"
        if [ -z "$target_path" ]; then
            continue
        fi
        target_full="$HOME/$target_path"
        source_full="$DOTFILES_DIR/$source_path"
        if [ ! -L "$target_full" ]; then
            warn "Symlink ausente: $target_full"
            LINKS_BAD=$((LINKS_BAD + 1))
        elif [ ! "$target_full" -ef "$source_full" ]; then
            warn "Symlink divergente: $target_full -> $(readlink "$target_full")"
            LINKS_BAD=$((LINKS_BAD + 1))
        else
            LINKS_OK=$((LINKS_OK + 1))
        fi
    done < "$CONFIG_FILE"
    if [ "$LINKS_BAD" -eq 0 ]; then
        ok "$LINKS_OK symlinks corretos"
    else
        info "Corrija com: bash $DOTFILES_DIR/scripts/restore.sh"
    fi
fi

# ─────────────────────────────────────────────────────────────────────────────
section "⚙️ Configurações do sistema"
# ─────────────────────────────────────────────────────────────────────────────
case "$SHELL" in
    *zsh) ok "Shell padrão: $SHELL" ;;
    *)    warn "Shell padrão é '$SHELL' (o install.sh define zsh com chsh)" ;;
esac

if [ "$OS" = "linux" ]; then
    if locale 2>/dev/null | grep -q 'LANG=pt_BR'; then
        ok "Locale pt_BR ativo"
    else
        warn "Locale pt_BR não ativo (locale-gen pt_BR.UTF-8 && update-locale LANG=pt_BR.UTF-8)"
    fi
fi

if command_exists git; then
    if [ -n "$(git config --global user.name 2>/dev/null)" ] && [ -n "$(git config --global user.email 2>/dev/null)" ]; then
        ok "Git: $(git config --global user.name) <$(git config --global user.email)>"
    else
        warn "Git sem user.name/user.email — configure em ~/.gitconfig"
    fi
fi

if [ -f "$HOME/.zshenv.local" ]; then
    perms="$(stat -c '%a' "$HOME/.zshenv.local" 2>/dev/null || stat -f '%Lp' "$HOME/.zshenv.local" 2>/dev/null || echo '')"
    if [ "$perms" = "600" ]; then
        ok "$HOME/.zshenv.local com permissão 600"
    else
        warn "$HOME/.zshenv.local com permissão '$perms' — recomenda-se 600 (chmod 600)"
    fi
else
    info "$HOME/.zshenv.local não existe (opcional; use .zshenv.local.example como modelo)"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🐙 GitHub CLI"
# ─────────────────────────────────────────────────────────────────────────────
if command_exists gh; then
    if command_exists timeout; then
        GH_STATUS="$(timeout 15 gh auth status 2>&1)" || GH_STATUS=""
    else
        GH_STATUS="$(gh auth status 2>&1)" || GH_STATUS=""
    fi
    if printf '%s' "$GH_STATUS" | grep -q "Logged in"; then
        ok "Autenticado: $(printf '%s' "$GH_STATUS" | grep -m1 -o 'account .*' || echo 'gh auth status')"
    elif [ -n "$GH_STATUS" ]; then
        warn "Não autenticado — rode: gh auth login (ou dotfiles_ghtoken)"
    else
        warn "Não foi possível verificar a autenticação (rede/offline?)"
    fi
else
    info "gh não instalado, verificação pulada"
fi

# ─────────────────────────────────────────────────────────────────────────────
section "🧩 Dependências opcionais do Zsh"
# ─────────────────────────────────────────────────────────────────────────────
if [ -d "$HOME/.nvm" ] || [ -d "${NVM_DIR:-}" ]; then
    ok "nvm presente"
else
    info "nvm não instalado (languages.zsh ignora se ausente)"
fi
if command_exists pyenv; then
    ok "pyenv presente"
else
    info "pyenv não instalado (languages.zsh ignora se ausente)"
fi
if command_exists go; then
    ok "Go presente"
else
    info "Go não instalado (languages.zsh ignora se ausente)"
fi

# ─────────────────────────────────────────────────────────────────────────────
printf "\n%s\n" "──────────────────────────────────────"
printf "✅ %d  ⚠️ %d  ❌ %d\n" "$TOTAL_OK" "$TOTAL_WARN" "$TOTAL_FAIL"
if [ "$TOTAL_FAIL" -gt 0 ]; then
    printf "🔴 Há problemas que impedem o ambiente de funcionar.\n"
    exit 1
fi
if [ "$TOTAL_WARN" -gt 0 ]; then
    printf "🟡 Ambiente funcional, com avisos.\n"
    exit 0
fi
printf "🟢 Ambiente saudável.\n"
exit 0
