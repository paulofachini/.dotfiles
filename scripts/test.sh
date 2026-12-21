#!/bin/bash
# =====================================================================================
# 🧪 test.sh - Script de validação automatizada dos .dotfiles
#
# Executa testes completos para validar a instalação dos .dotfiles:
# - Verificação de symlinks criados corretamente
# - Teste de carregamento do Zsh sem erros
# - Validação da presença dos plugins do Oh My Zsh
# - Relatórios detalhados de sucesso/falha
# - Aceita temas customizados do Powerlevel10k (arquivos válidos)
#
# Uso: ./test.sh (executado automaticamente pelo Docker)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 2.6.0
# Licença: MIT
# Dependências: zsh, git, scripts/utils.sh
# =====================================================================================

# Carrega funções utilitárias compartilhadas
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/utils.sh
source "$SCRIPT_DIR/utils.sh"

# DOTFILES_DIR usa o mesmo padrão do install.sh: $HOME/.dotfiles (ou override via env)
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

set -e

# Usa o manifesto comum (idêntico para Linux, macOS e Windows)
CONFIG_FILE="$DOTFILES_DIR/os/common/symlinks.conf"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
P10K_FILE="$DOTFILES_DIR/zsh/.p10k.zsh"
ZSH_THEMES_DIR="$DOTFILES_DIR/zsh/themes"
THEMES_MANIFEST="$ZSH_THEMES_DIR/themes.conf"

# Preserva o tema atual: os testes de tema alteram o arquivo temporariamente.
_P10K_BACKUP="$(mktemp)"
_HAD_P10K=0
if [ -f "$P10K_FILE" ]; then
    cp "$P10K_FILE" "$_P10K_BACKUP"
    _HAD_P10K=1
fi
# shellcheck disable=SC2329  # chamado via trap EXIT
cleanup() {
    if [ "$_HAD_P10K" = "1" ]; then
        cp "$_P10K_BACKUP" "$P10K_FILE"
    else
        rm -f "$P10K_FILE"
    fi
    rm -f "$_P10K_BACKUP"
}
trap cleanup EXIT

printf "🧪 Iniciando testes dos .dotfiles..."; br

# Função para verificar symlinks
check_symlinks() {
    printf "🔗 Verificando symlinks..."; br
    while read -r source_path target_path || [[ -n "$source_path" ]]; do
        source_path="${source_path%$'\r'}"
        target_path="${target_path%$'\r'}"
        [[ -z "$source_path" || "$source_path" == \#* ]] && continue
        target_full="$HOME/$target_path"
        source_full="$DOTFILES_DIR/$source_path"
        if [ ! -L "$target_full" ]; then
            printf "❌ Symlink não encontrado: %s\n" "$target_full"
            exit 1
        fi
        # -ef compara inode/dispositivo (portátil em Linux e macOS)
        if [ ! "$target_full" -ef "$source_full" ]; then
            printf "❌ Symlink incorreto: %s -> %s (esperado: %s)\n" "$target_full" "$(readlink "$target_full")" "$source_full"
            exit 1
        fi
        printf "✅ Symlink OK: %s\n" "$target_full"
    done < "$CONFIG_FILE"
}

# Função para testar carregamento do Zsh
check_zsh() {
    printf "🐚 Testando carregamento do Zsh..."; br
    if ! zsh -c 'source ~/.zshrc && printf "Zsh carregado com sucesso"' >/dev/null 2>&1; then
        printf "❌ Falha ao carregar Zsh"; br
        exit 1
    fi
    printf "✅ Zsh OK"; br
}

# Função para verificar plugins do Oh My Zsh
check_plugins() {
    printf "🧩 Verificando plugins..."; br
    plugins=("zsh-autosuggestions" "zsh-syntax-highlighting")
    for plugin in "${plugins[@]}"; do
        if [ ! -d "$HOME/.oh-my-zsh/plugins/$plugin" ]; then
            printf "❌ Plugin não encontrado no Oh My Zsh: %s\n" "$plugin"
            exit 1
        fi
        if [ -d "$ZSH_CUSTOM/plugins/$plugin" ]; then
            printf "⚠️ Clone legado em custom/plugins sombreia o plugin do Oh My Zsh: %s\n" "$plugin"
            exit 1
        fi
        printf "✅ Plugin OK: %s\n" "$plugin"
    done
}

# Teste de existência e integridade do arquivo .p10k.zsh
check_p10k_file() {
    printf "🎨 Verificando arquivo .p10k.zsh..."; br
    local p10k_file="$DOTFILES_DIR/zsh/.p10k.zsh"
    if [ ! -f "$p10k_file" ]; then
        printf "❌ Arquivo .p10k.zsh não encontrado!\n"
        exit 1
    fi
    # Verifica se o conteúdo corresponde a algum dos temas conhecidos.
    # Temas customizados (gerados com `p10k configure`) são aceitos desde que
    # sejam um arquivo de configuração válido do Powerlevel10k.
    local valid=0 slug _name _desc theme
    while IFS='|' read -r slug _name _desc theme || [[ -n "$slug" ]]; do
        [[ -z "$slug" || "$slug" == \#* ]] && continue
        if cmp -s "$ZSH_THEMES_DIR/$theme" "$p10k_file"; then
            valid=1
            printf "✅ .p10k.zsh corresponde ao tema: %s\n" "$theme"
            break
        fi
    done < "$THEMES_MANIFEST"
    if [ $valid -eq 0 ]; then
        if [ -s "$p10k_file" ] && zsh -n "$p10k_file" 2>/dev/null; then
            printf "✅ .p10k.zsh é um tema customizado válido (não corresponde aos pré-definidos)\n"
        else
            printf "❌ .p10k.zsh não corresponde a nenhum tema conhecido e é inválido (vazio ou com erro de sintaxe)!\n"
            exit 1
        fi
    fi
}

# Teste de fallback automático (sem executar install.sh para evitar efeitos colaterais)
test_p10k_fallback() {
    printf "🧪 Testando fallback automático do Powerlevel10k..."; br
    rm -f "$P10K_FILE"
    "$DOTFILES_DIR/scripts/select-theme.sh" < /dev/null
    if [ ! -f "$P10K_FILE" ]; then
        printf "❌ Fallback do Powerlevel10k falhou: .p10k.zsh não criado!"; br
        exit 1
    fi
    if ! cmp -s "$ZSH_THEMES_DIR/.p10k-clean.zsh" "$P10K_FILE"; then
        printf "❌ Fallback do Powerlevel10k não aplicou o tema padrão!"; br
        exit 1
    fi
    printf "✅ Fallback automático OK"; br
}

# Teste de seleção de tema (por número e por slug, conforme manifesto)
test_theme_selection() {
    printf "🧪 Testando seleção de tema..."; br
    local -a slugs=()
    local -a files=()
    local slug _name _desc file i number choice

    while IFS='|' read -r slug _name _desc file || [[ -n "$slug" ]]; do
        [[ -z "$slug" || "$slug" == \#* ]] && continue
        slugs+=("$slug")
        files+=("$file")
    done < "$THEMES_MANIFEST"

    if [ "${#slugs[@]}" -eq 0 ]; then
        printf "❌ Nenhum tema encontrado no manifesto: %s\n" "$THEMES_MANIFEST"
        exit 1
    fi

    for i in "${!slugs[@]}"; do
        number=$((i + 1))
        for choice in "$number" "${slugs[$i]}"; do
            "$DOTFILES_DIR/scripts/select-theme.sh" "$choice"
            if cmp -s "$ZSH_THEMES_DIR/${files[$i]}" "$P10K_FILE"; then
                printf "✅ Seleção de tema OK: %s (%s)\n" "$choice" "${slugs[$i]}"
            else
                printf "❌ Seleção de tema falhou para: %s!\n" "$choice"
                exit 1
            fi
        done
    done
}

# Teste de bloqueio da personalização fora do menu interativo
test_theme_custom_noninteractive() {
    printf "🧪 Testando bloqueio da personalização sem terminal interativo..."; br
    if "$DOTFILES_DIR/scripts/select-theme.sh" 0 < /dev/null >/dev/null 2>&1; then
        printf "❌ Opção 0 deveria falhar sem terminal interativo!\n"
        exit 1
    fi
    if DOTFILES_THEME=0 "$DOTFILES_DIR/scripts/select-theme.sh" < /dev/null >/dev/null 2>&1; then
        printf "❌ DOTFILES_THEME=0 deveria falhar sem terminal interativo!\n"
        exit 1
    fi
    printf "✅ Personalização bloqueada fora do menu interativo"; br
}

# Função para verificar o Fastfetch
check_fastfetch() {
    printf "🎨 Verificando Fastfetch..."; br
    if command_exists fastfetch; then
        printf "✅ Fastfetch OK\n"
        return 0
    fi
    if [ "$(detect_os)" = "macos" ] || apt-cache show fastfetch >/dev/null 2>&1; then
        printf "❌ Fastfetch não encontrado!\n"
        exit 1
    fi
    printf "⚠️ Fastfetch indisponível nesta versão do Ubuntu/Debian — pulando verificação"; br
}

# Executar verificações
check_fastfetch
check_symlinks
check_zsh
check_plugins
check_p10k_file
test_theme_selection
test_theme_custom_noninteractive
test_p10k_fallback

printf "🎉 Todos os testes passaram!"; br
exit 0
