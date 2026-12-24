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
# Versão: 1.1.1
# Licença: MIT
# Dependências: bash, git, curl
# =====================================================================================

set -e

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
REPO_SLUG="${DOTFILES_REPO_SLUG:-paulofachini/.dotfiles}"
ARCHIVE_BASE="${DOTFILES_ARCHIVE_BASE:-https://github.com/$REPO_SLUG/archive}"
RELEASES_LATEST_URL="${DOTFILES_RELEASES_LATEST_URL:-https://github.com/$REPO_SLUG/releases/latest}"
MIN_TAG_VERSION="3.0.0"

err() {
    printf "❌ %s\n" "$1" >&2
}

info() {
    printf "%s\n" "$1"
}

# Resolve o canal "stable" para a tag da última GitHub Release publicada.
# Usa o redirect de /releases/latest: não depende de git (pode rodar antes do
# sync-deps em uma máquina limpa) e ignora drafts/pré-releases automaticamente.
# Retorna 1 se não houver release válida e 2 em falha de rede/servidor.
resolve_stable_tag() {
    local response code url tag
    response="$(curl -sSL -o /dev/null -w '%{http_code} %{url_effective}' "$RELEASES_LATEST_URL" 2>/dev/null)" || return 2
    code="${response%% *}"
    url="${response#* }"
    case "$code" in
        200|000) ;;
        404) return 1 ;;
        *) return 2 ;;
    esac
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

# Tags de versão semântica anteriores à 3.0.0 não têm suporte a canais e são
# bloqueadas. Tags fora do formato semver continuam liberadas (sujeitas ao
# layout atual do instalador).
tag_version_supported() {
    local tag="$1"
    if [[ ! "$tag" =~ ^v?([0-9]+)\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
        return 0
    fi
    local major="${BASH_REMATCH[1]}"
    (( 10#$major >= 3 ))
}

# Codifica os caracteres que quebram o path/URL de uma ref Git
urlencode_ref() {
    local ref="$1"
    ref="${ref//%/%25}"
    ref="${ref//#/%23}"
    ref="${ref//\?/%3F}"
    printf '%s' "$ref"
}

# Verifica se a ref existe no GitHub sem depender do layout de arquivos da ref
# (archive retorna 200 quando heads/tags/<ref> existe e 404 caso contrário).
# Retorna 1 quando não existe e 2 em falha de rede/servidor.
ref_exists() {
    local kind="$1" ref="$2" encoded code
    encoded="$(urlencode_ref "$ref")"
    if ! code="$(curl -sIL -o /dev/null -w '%{http_code}' "$ARCHIVE_BASE/refs/${kind}/${encoded}.tar.gz" 2>/dev/null)"; then
        return 2
    fi
    case "$code" in
        200) return 0 ;;
        404) return 1 ;;
        *) return 2 ;;
    esac
}

# Imprime "tag <ref>" ou "branch <ref>" para o canal informado.
# "stable" → última release; demais valores → branch (ou tag, se não houver branch).
resolve_channel() {
    local channel="${1:-}"
    local ref_status
    if [[ -z "$channel" ]]; then
        err "Canal não informado."
        return 1
    fi

    if [[ "$channel" == "stable" ]]; then
        local tag status=0
        tag="$(resolve_stable_tag)" || status=$?
        if [[ "$status" -eq 0 ]]; then
            if ! tag_version_supported "$tag"; then
                err "Canal 'stable' aponta para a tag '$tag', mas canais por tag exigem versão >= $MIN_TAG_VERSION."
                return 1
            fi
            printf 'tag %s\n' "$tag"
            return 0
        fi
        if [[ "$status" -eq 2 ]]; then
            err "Falha ao consultar a última release em $RELEASES_LATEST_URL (verifique a conexão)."
        else
            err "Não foi possível resolver a última release 'stable' publicada em $RELEASES_LATEST_URL."
        fi
        return 1
    fi

    if ref_exists heads "$channel"; then
        printf 'branch %s\n' "$channel"
        return 0
    else
        ref_status=$?
        if [[ "$ref_status" -eq 2 ]]; then
            err "Falha ao consultar o GitHub ao verificar o canal '$channel' (verifique a conexão)."
            return 1
        fi
    fi
    if ref_exists tags "$channel"; then
        if ! tag_version_supported "$channel"; then
            err "Canal '$channel' aponta para uma tag semver anterior à $MIN_TAG_VERSION; canais por tag exigem versão >= $MIN_TAG_VERSION."
            return 1
        fi
        printf 'tag %s\n' "$channel"
        return 0
    else
        ref_status=$?
        if [[ "$ref_status" -eq 2 ]]; then
            err "Falha ao consultar o GitHub ao verificar o canal '$channel' (verifique a conexão)."
            return 1
        fi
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
        local stable_status=0
        target_kind="tag"
        target_ref="$(resolve_stable_tag)" || stable_status=$?
        if [[ "$stable_status" -eq 2 ]]; then
            err "Falha ao consultar a última release em $RELEASES_LATEST_URL (verifique a conexão)."
            return 1
        elif [[ "$stable_status" -ne 0 ]]; then
            err "Não foi possível resolver a última release 'stable' publicada em $RELEASES_LATEST_URL."
            return 1
        fi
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

    if [[ "$target_kind" == "tag" ]] && ! tag_version_supported "$target_ref"; then
        err "Canal '$channel' aponta para a tag '$target_ref', mas canais por tag exigem versão >= $MIN_TAG_VERSION."
        return 1
    fi

    # A atualização é destrutiva por definição: descarta alterações locais
    # rastreadas e arquivos não rastreados (preserva ignorados, como .p10k.zsh)
    # antes de trocar de ref, evitando conflitos no switch.
    if ! git reset --hard --quiet HEAD; then
        err "Falha ao descartar alterações locais antes de atualizar."
        return 1
    fi
    if ! git clean -fdq; then
        err "Falha ao limpar arquivos não rastreados antes de atualizar."
        return 1
    fi

    if [[ "$target_kind" == "branch" ]]; then
        if git show-ref --verify --quiet "refs/heads/$target_ref"; then
            git switch "$target_ref" || { err "Falha ao trocar para a branch $target_ref."; return 1; }
        else
            if git show-ref --verify --quiet "refs/tags/$target_ref"; then
                err "Não foi possível criar a branch local '$target_ref': já existe uma tag com esse nome no clone. Remova a tag local (git tag -d $target_ref) e tente novamente."
                return 1
            fi
            git switch -c "$target_ref" --track "refs/remotes/origin/$target_ref" || { err "Falha ao criar branch $target_ref rastreando origin/$target_ref."; return 1; }
        fi
        target_commit="$(git rev-parse "origin/$target_ref")"
    else
        if ! git rev-parse --verify --quiet "refs/tags/$target_ref^{commit}" >/dev/null; then
            if ! git fetch --quiet --force origin "refs/tags/$target_ref:refs/tags/$target_ref"; then
                err "Tag '$target_ref' não encontrada no remoto."
                return 1
            fi
        fi
        git switch --detach "refs/tags/$target_ref" || { err "Falha ao trocar para a tag $target_ref."; return 1; }
        target_commit="$(git rev-parse "refs/tags/$target_ref^{commit}")"
    fi

    git reset --hard --quiet "$target_commit" || { err "Falha ao sincronizar com $target_ref."; return 1; }

    # Garante permissões de execução nos scripts (novos scripts podem vir sem +x)
    if compgen -G "$DOTFILES_DIR/scripts/*.sh" >/dev/null; then
        chmod +x "$DOTFILES_DIR/scripts/"*.sh
    fi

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
