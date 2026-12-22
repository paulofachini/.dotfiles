#!/bin/bash
# =====================================================================================
# 🔄 update.sh - Resolução de canais e sincronização do repositório .dotfiles
#
# Fonte única da lógica de atualização usada por install.sh e dotupdate():
# - Resolve o canal escolhido: "stable" (última GitHub Release) ou branch/tag
# - Sincroniza o repositório (fetch, checkout, reset, clean)
# - Persiste o canal em git config --local dotfiles.channel
# - Sincroniza dependências quando manifestos/scripts de dependência mudam
#
# Uso:
#   ./update.sh resolve [canal]  → imprime "tag <ref>" ou "branch <ref>"
#   ./update.sh apply [canal]    → atualiza o repositório para o canal
#
# Canal padrão: valor gravado em dotfiles.channel; se ausente, "stable".
# Use DOTFILES_SKIP_DEPS=1 para pular a sincronização de dependências.
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.0.1
# Licença: MIT
# Dependências: bash, git, curl
# =====================================================================================

set -e

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
REPO_SLUG="${DOTFILES_REPO_SLUG:-paulofachini/.dotfiles}"
RAW_BASE="https://raw.githubusercontent.com/$REPO_SLUG"
RELEASES_LATEST_URL="https://github.com/$REPO_SLUG/releases/latest"

err() {
    printf "❌ %s\n" "$1" >&2
}

info() {
    printf "%s\n" "$1"
}

# Resolve o canal "stable" para a tag da última GitHub Release publicada.
# Usa o redirect de /releases/latest: não depende de git (pode rodar antes do
# sync-deps em uma máquina limpa) e ignora drafts/pré-releases automaticamente.
resolve_stable_tag() {
    local url tag
    url="$(curl -fsSL -o /dev/null -w '%{url_effective}' "$RELEASES_LATEST_URL" 2>/dev/null)" || return 1
    case "$url" in
        */releases/tag/*) ;;
        *) return 1 ;;
    esac
    tag="${url##*/}"
    if [[ ! "$tag" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        return 1
    fi
    printf '%s\n' "$tag"
}

# Imprime "tag <ref>" ou "branch <ref>" para o canal informado.
# "stable" → última release; demais valores → branch (ou tag, se não houver branch).
resolve_channel() {
    local channel="${1:-}"
    if [[ -z "$channel" ]]; then
        err "Canal não informado."
        return 1
    fi

    if [[ "$channel" == "stable" ]]; then
        local tag
        tag="$(resolve_stable_tag)" || {
            err "Não foi possível resolver a última release 'stable' publicada em $RELEASES_LATEST_URL."
            return 1
        }
        printf 'tag %s\n' "$tag"
        return 0
    fi

    if curl -fsSL -o /dev/null --head "${RAW_BASE}/refs/heads/${channel}/scripts/sync-deps.sh" 2>/dev/null; then
        printf 'branch %s\n' "$channel"
        return 0
    fi
    if curl -fsSL -o /dev/null --head "${RAW_BASE}/refs/tags/${channel}/scripts/sync-deps.sh" 2>/dev/null; then
        printf 'tag %s\n' "$channel"
        return 0
    fi

    err "Canal '$channel' não encontrado como branch nem como tag no repositório."
    return 1
}

# Aplica o canal no repositório já clonado.
apply_channel() {
    local channel="${1:-}"
    local prev_head target_kind target_ref target_commit trigger

    if [[ -z "$channel" ]]; then
        channel="$(git -C "$DOTFILES_DIR" config --local --get dotfiles.channel 2>/dev/null || true)"
    fi
    channel="${channel:-stable}"

    if [[ ! -d "$DOTFILES_DIR/.git" && ! -f "$DOTFILES_DIR/.git" ]]; then
        err "Diretório $DOTFILES_DIR não encontrado ou não é um repositório Git."
        return 1
    fi
    cd "$DOTFILES_DIR" || return 1

    info "📦 Atualizando o repositório dos .dotfiles..."
    info "🌿 Canal alvo: $channel"

    prev_head="$(git rev-parse HEAD 2>/dev/null || true)"

    if ! git fetch --quiet --tags --force origin; then
        err "Falha ao buscar alterações do remoto."
        return 1
    fi

    if [[ "$channel" == "stable" ]]; then
        target_kind="tag"
        target_ref="$(resolve_stable_tag)" || {
            err "Não foi possível resolver a última release 'stable' publicada em $RELEASES_LATEST_URL."
            return 1
        }
    elif git show-ref --verify --quiet "refs/remotes/origin/$channel"; then
        target_kind="branch"
        target_ref="$channel"
    elif git show-ref --verify --quiet "refs/tags/$channel"; then
        target_kind="tag"
        target_ref="$channel"
    else
        err "Canal '$channel' não encontrado como branch nem como tag no remoto."
        return 1
    fi

    # A atualização é destrutiva por definição: descarta alterações locais
    # rastreadas e arquivos não rastreados (preserva ignorados, como .p10k.zsh)
    # antes de trocar de ref, evitando conflitos no switch.
    git reset --hard --quiet HEAD
    git clean -fdq

    if [[ "$target_kind" == "branch" ]]; then
        if git show-ref --verify --quiet "refs/heads/$target_ref"; then
            git switch "$target_ref" || { err "Falha ao trocar para a branch $target_ref."; return 1; }
        else
            git switch -c "$target_ref" --track "origin/$target_ref" || { err "Falha ao criar branch $target_ref rastreando origin/$target_ref."; return 1; }
        fi
        target_commit="$(git rev-parse "origin/$target_ref")"
    else
        if ! git rev-parse --verify --quiet "refs/tags/$target_ref^{commit}" >/dev/null; then
            if ! git fetch --quiet --force origin "refs/tags/$target_ref:refs/tags/$target_ref"; then
                err "Tag '$target_ref' não encontrada no remoto."
                return 1
            fi
        fi
        git switch --detach "$target_ref" || { err "Falha ao trocar para a tag $target_ref."; return 1; }
        target_commit="$(git rev-parse "refs/tags/$target_ref^{commit}")"
    fi

    git reset --hard --quiet "$target_commit" || { err "Falha ao sincronizar com $target_ref."; return 1; }

    # Garante permissões de execução nos scripts (novos scripts podem vir sem +x)
    chmod +x "$DOTFILES_DIR/scripts/"*.sh

    # Persiste o nome do canal (não a tag resolvida) no config local do clone
    git config --local dotfiles.channel "$channel"

    if [[ "$target_kind" == "tag" ]]; then
        info "🏷️ Tag alvo: $target_ref (commit ${target_commit:0:7})"
    else
        info "🌿 Branch alvo: $target_ref (commit ${target_commit:0:7})"
    fi
    if [[ -n "$prev_head" && "$prev_head" != "$target_commit" ]]; then
        info "🔄 Commit: ${prev_head:0:7} → ${target_commit:0:7}"
    else
        info "✅ Já estava na versão mais recente do canal."
    fi

    # Sincroniza dependências apenas se manifestos de dependência ou o próprio
    # sync-deps.sh mudaram — evita rodar desnecessariamente por mudanças em
    # banner.sh, restore.sh, select-theme.sh, etc.
    if [[ -n "$prev_head" && "$prev_head" != "$target_commit" ]]; then
        local deps_changed=0
        for trigger in \
            "os/linux/Aptfile" \
            "os/macos/Brewfile" \
            "scripts/sync-deps.sh" \
            "scripts/utils.sh"
        do
            if ! git diff --quiet "$prev_head" "$target_commit" -- "$trigger" 2>/dev/null; then
                deps_changed=1
                break
            fi
        done

        if [[ "$deps_changed" -eq 1 ]]; then
            if [[ "${DOTFILES_SKIP_DEPS:-0}" == "1" ]]; then
                info "⏭️ Manifestos de dependência alterados, mas DOTFILES_SKIP_DEPS=1 — pulando sincronização."
            else
                info "📦 Manifestos de dependência alterados — sincronizando dependências..."
                if ! bash "$DOTFILES_DIR/scripts/sync-deps.sh"; then
                    info "⚠️ Não foi possível sincronizar as dependências automaticamente."
                    info "   Execute manualmente: bash ~/.dotfiles/scripts/sync-deps.sh"
                fi
            fi
        fi
    fi
}

main() {
    local command="${1:-}"
    shift || true

    case "$command" in
        resolve)
            resolve_channel "${1:-stable}"
            ;;
        apply)
            apply_channel "${1:-}"
            ;;
        *)
            printf "Uso: %s resolve [canal] | apply [canal]\n" "$0" >&2
            return 2
            ;;
    esac
}

main "$@"
