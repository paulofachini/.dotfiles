#!/bin/bash
# =====================================================================================
# 🔄 restore.sh - Script de restauração dos symlinks dos .dotfiles
#
# Cria e restaura os links simbólicos das configurações personalizadas:
# - Backup automático das configurações existentes
# - Criação de symlinks baseada no symlinks.conf
# - Restauração do Zsh com novas configurações
# - Relatório detalhado das operações realizadas
#
# Uso: ./restore.sh (chamado automaticamente pelo install.sh e dotupdate)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 2.2.0
# Licença: MIT
# Dependências: zsh, scripts/utils.sh
# =====================================================================================

BACKUP_DIR="$HOME/.backup_dotfiles_$(date +%Y%m%d_%H%M%S)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=scripts/utils.sh
source "$SCRIPT_DIR/utils.sh"

# Usa o manifesto comum (idêntico para Linux, macOS e Windows)
CONFIG_FILE="$DOTFILES_DIR/os/common/symlinks.conf"

# Função para criar symlinks e fazer backup de arquivos existentes
create_symlink() {
    local source_file=$1
    local target_file=$2

    # Não cria links quebrados se o arquivo de origem não existir
    if [ ! -e "$source_file" ]; then
        printf "⚠️ Origem não encontrada, symlink ignorado: %s\n" "$source_file"
        return 0
    fi

    # Se o alvo existe, não é um symlink e é um arquivo regular, faça backup
    if [ -f "$target_file" ] && [ ! -L "$target_file" ]; then
        if cmp -s "$target_file" "$source_file"; then
            printf "♻️ Arquivo idêntico em %s. Substituindo sem backup...\n" "$target_file"
        else
            printf "🔹 Encontrado arquivo existente em %s. Fazendo backup...\n" "$target_file"
            mkdir -p "$BACKUP_DIR"
            mv "$target_file" "$BACKUP_DIR/"
            printf "✅ Backup criado em %s\n" "$BACKUP_DIR"
        fi
    fi

    # Cria ou substitui o symlink
    mkdir -p "$(dirname "$target_file")"
    ln -sf "$source_file" "$target_file"
    printf "🔗 Symlink criado: %s -> %s\n" "$target_file" "$source_file"
}

printf "🚀 Executando o script de restauração restore.sh...\n"
printf "📦 Instalando os .dotfiles no %s...\n" "$HOME"

if [ ! -f "$CONFIG_FILE" ]; then
    printf "❌ Arquivo de configuração de symlinks não encontrado em %s\n" "$CONFIG_FILE"
    exit 1
fi

# Ler o arquivo de configuração e criar os links
while read -r source_path target_path || [[ -n "$source_path" ]]; do
    # Normaliza CRLF quando o arquivo foi salvo com final de linha Windows.
    source_path="${source_path%$'\r'}"
    target_path="${target_path%$'\r'}"

    # Ignorar linhas em branco ou comentários
    [[ -z "$source_path" || "$source_path" == \#* ]] && continue

    create_symlink "$DOTFILES_DIR/$source_path" "$HOME/$target_path"
done < "$CONFIG_FILE"

# Criar cache do Powerlevel10k
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}"

printf "✅ .dotfiles instalado com sucesso!"; br
