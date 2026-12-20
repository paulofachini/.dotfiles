#!/bin/bash
# =====================================================================================
# 🗑️ uninstall.sh - Desinstalação dos .dotfiles
#
# Desfaz o que foi feito pelo install.sh/restore.sh:
# - Remove os symlinks do $HOME que apontam para este repositório
# - Opcionalmente remove o clone em ~/.dotfiles e o ambiente do Oh My Zsh
#
# Arquivos LOCAIS nunca são tocados: .zshrc.local, .zshenv.local, .gitconfig.local
# e o tema customizado zsh/.p10k.zsh (é avisado antes de qualquer remoção).
#
# Uso: bash scripts/uninstall.sh [--yes] [--dotfiles] [--zsh] [--all]
#   --yes, -y      não pede confirmação (obrigatório sem TTY)
#   --dotfiles     remove também o clone em ~/.dotfiles
#   --zsh          remove também Oh My Zsh, plugins e tema Powerlevel10k
#   --all          equivalente a --dotfiles --zsh
# Dependências: bash, scripts/utils.sh
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.1.1
# Licença: MIT
# =====================================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/utils.sh
source "$SCRIPT_DIR/utils.sh"

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
# Usa o manifesto comum (idêntico para Linux e macOS)
CONFIG_FILE="$DOTFILES_DIR/os/common/symlinks.conf"

ASSUME_YES=0
REMOVE_DOTFILES=0
REMOVE_ZSH=0

usage() {
    printf "Uso: uninstall.sh [--yes] [--dotfiles] [--zsh] [--all]\n"
    printf "  --yes, -y    não pede confirmação\n"
    printf "  --dotfiles   remove também %s\n" "$DOTFILES_DIR"
    printf "  --zsh        remove também Oh My Zsh, plugins e Powerlevel10k\n"
    printf "  --all        equivale a --dotfiles --zsh\n"
}

while [ $# -gt 0 ]; do
    case "$1" in
        -y|--yes)     ASSUME_YES=1 ;;
        --dotfiles)   REMOVE_DOTFILES=1 ;;
        --zsh)        REMOVE_ZSH=1 ;;
        --all)        REMOVE_DOTFILES=1; REMOVE_ZSH=1 ;;
        -h|--help)    usage; exit 0 ;;
        *)            printf "❌ Opção desconhecida: %s\n" "$1"; usage; exit 1 ;;
    esac
    shift
done

if [ ! -f "$CONFIG_FILE" ]; then
    error "Manifesto de symlinks não encontrado: $CONFIG_FILE"
fi

# Coleta os symlinks que serão removidos: apenas os que apontam para este repo.
# Formato do manifesto: <arquivo_no_repo> <destino_no_home>
LINKS=()
while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in
        ''|'#'*) continue ;;
    esac
    read -r _source_path target_path <<< "$line"
    if [ -z "$target_path" ]; then
        continue
    fi
    target_full="$HOME/$target_path"
    if [ ! -L "$target_full" ]; then
        printf "⏭️ Não é symlink, ignorado: %s\n" "$target_full"
        continue
    fi
    resolved="$(readlink "$target_full")"
    case "$resolved" in
        "$DOTFILES_DIR"/*)
            LINKS+=("$target_full")
            ;;
        *)
            printf "⚠️ Aponta para fora do repositório, preservado: %s -> %s\n" "$target_full" "$resolved"
            ;;
    esac
done < "$CONFIG_FILE"

printf "🗑️ Desinstalação dos .dotfiles\n"
printf "   Repositório: %s\n" "$DOTFILES_DIR"
printf "   Symlinks a remover: %d\n" "${#LINKS[@]}"
if [ "$REMOVE_DOTFILES" = "1" ]; then
    printf "   Também: clone em %s\n" "$DOTFILES_DIR"
fi
if [ "$REMOVE_ZSH" = "1" ]; then
    printf "   Também: Oh My Zsh, plugins e Powerlevel10k\n"
fi
printf "   Preservados: .zshrc.local, .zshenv.local, .gitconfig.local e afins.\n"
br

# Confirmação antes de tocar em qualquer coisa
if [ "$ASSUME_YES" != "1" ]; then
    ANSWER=""
    if [ -t 0 ]; then
        printf "⚠️ Confirma a remoção? [y/N] "
        read -r ANSWER || ANSWER=""
    elif [ -r /dev/tty ]; then
        printf "⚠️ Confirma a remoção? [y/N] "
        read -r ANSWER < /dev/tty || ANSWER=""
    else
        error "Sem TTY para confirmação. Repita com --yes para prosseguir."
    fi
    case "$ANSWER" in
        y|Y|s|S|sim|SIM) ;;
        *) printf "✅ Cancelado. Nada foi removido.\n"; exit 0 ;;
    esac
    br
fi

# 1. Symlinks
for target_full in "${LINKS[@]}"; do
    rm -f "$target_full"
    printf "🗑️ Symlink removido: %s\n" "$target_full"
done

# 2. Tema customizado: avisa antes (vive dentro do repositório)
P10K_CUSTOM="$DOTFILES_DIR/zsh/.p10k.zsh"
if [ "$REMOVE_DOTFILES" = "1" ] && [ -f "$P10K_CUSTOM" ] \
    && ! cmp -s "$P10K_CUSTOM" "$DOTFILES_DIR/zsh/themes/.p10k-clean.zsh"; then
    printf "⚠️ Há um tema customizado em %s que será perdido com --dotfiles.\n" "$P10K_CUSTOM"
    printf "   Faça backup antes, ex.: cp %s ~/.p10k.zsh.custom.bak\n" "$P10K_CUSTOM"
fi

# 3. Clone dos dotfiles
if [ "$REMOVE_DOTFILES" = "1" ]; then
    if [ -d "$DOTFILES_DIR" ]; then
        rm -rf "$DOTFILES_DIR"
        printf "🗑️ Repositório removido: %s\n" "$DOTFILES_DIR"
    else
        printf "⏭️ Repositório já ausente: %s\n" "$DOTFILES_DIR"
    fi
fi

# 4. Ambiente do Zsh (Oh My Zsh inclui plugins e o tema Powerlevel10k)
if [ "$REMOVE_ZSH" = "1" ]; then
    if [ -d "$HOME/.oh-my-zsh" ]; then
        rm -rf "$HOME/.oh-my-zsh"
        printf "🗑️ Oh My Zsh removido: %s\n" "$HOME/.oh-my-zsh"
    else
        printf "⏭️ Oh My Zsh já ausente.\n"
    fi
fi

br
printf "✅ Desinstalação concluída.\n"
printf "💡 Opcional: para voltar o shell padrão, execute:\n"
printf "   chsh -s /bin/bash\n"
printf "💡 Para reinstalar:\n"
printf "   bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)\"\n"
