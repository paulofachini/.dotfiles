#!/bin/bash
# =====================================================================================
# 🧪 test-update.sh - Testes dos canais e da sincronização de update.sh
#
# Valida, em um remoto Git temporário:
# - resolução de canais (stable, branch e tag)
# - troca de canal e persistência em dotfiles.channel
# - atualização seguindo o canal gravado
# - checkout de tag, incluindo tag reescrita (force)
# - erro para canal inexistente sem alterar o canal gravado
#
# Uso: ./test-update.sh (executado pelo CI)
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.0.0
# Licença: MIT
# Dependências: bash, git, curl
# =====================================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPDATE_SCRIPT="$SCRIPT_DIR/update.sh"

fail() {
    printf "❌ %s\n" "$1"
    exit 1
}

ok() {
    printf "✅ %s\n" "$1"
}

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

export DOTFILES_SKIP_DEPS=1

# --- Remoto temporário -------------------------------------------------------
git init --bare -q "$WORK/remote.git"
# Define main como default para o clone inicial e o clone de trabalho
git -C "$WORK/remote.git" symbolic-ref HEAD refs/heads/main
git clone -q "$WORK/remote.git" "$WORK/seed"
git -C "$WORK/seed" config user.name "Teste"
git -C "$WORK/seed" config user.email "teste@example.com"
mkdir -p "$WORK/seed/scripts"
cp "$UPDATE_SCRIPT" "$WORK/seed/scripts/update.sh"
chmod +x "$WORK/seed/scripts/update.sh"
printf '#!/bin/bash\n' > "$WORK/seed/scripts/placeholder.sh"
chmod +x "$WORK/seed/scripts/placeholder.sh"
mkdir -p "$WORK/seed/os/linux"
printf 'base\n' > "$WORK/seed/os/linux/Aptfile"
cat > "$WORK/seed/scripts/sync-deps.sh" <<'EOF'
#!/bin/bash
if [[ -n "${DEPS_MARKER:-}" ]]; then
    printf 'deps-sync\n' >> "$DEPS_MARKER"
fi
EOF
chmod +x "$WORK/seed/scripts/sync-deps.sh"
git -C "$WORK/seed" add -A
git -C "$WORK/seed" commit -q -m "commit inicial"
git -C "$WORK/seed" push -q -u origin main

# Branch develop com um commit adicional
git -C "$WORK/seed" switch -q -c develop
printf 'develop\n' > "$WORK/seed/develop.txt"
git -C "$WORK/seed" add develop.txt
git -C "$WORK/seed" commit -q -m "commit develop"
git -C "$WORK/seed" push -q -u origin develop

# Tag 1.0.0 na main
git -C "$WORK/seed" tag 1.0.0 main
git -C "$WORK/seed" push -q origin 1.0.0

# Clone de trabalho
git clone -q "$WORK/remote.git" "$WORK/work"
git -C "$WORK/work" config user.name "Teste"
git -C "$WORK/work" config user.email "teste@example.com"
export DOTFILES_DIR="$WORK/work"

# --- Testes ------------------------------------------------------------------
bash "$UPDATE_SCRIPT" apply develop >/dev/null
[[ "$(git -C "$WORK/work" branch --show-current)" == "develop" ]] || fail "apply develop não ativou a branch develop"
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "develop" ]] || fail "canal develop não foi persistido"
ok "apply develop ativa e grava o canal"

# Novo commit no develop: update sem argumento segue o canal gravado
git -C "$WORK/seed" switch -q develop
printf 'develop 2\n' >> "$WORK/seed/develop.txt"
git -C "$WORK/seed" commit -q -am "commit develop 2"
git -C "$WORK/seed" push -q origin develop
bash "$UPDATE_SCRIPT" apply >/dev/null
[[ "$(git -C "$WORK/work" rev-parse HEAD)" == "$(git -C "$WORK/seed" rev-parse develop)" ]] || fail "update sem argumento não seguiu o canal develop gravado"
ok "update sem argumento segue o canal gravado"

# Volta para main
bash "$UPDATE_SCRIPT" apply main >/dev/null
[[ "$(git -C "$WORK/work" branch --show-current)" == "main" ]] || fail "apply main não ativou a branch main"
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "main" ]] || fail "canal main não foi persistido"
ok "apply main ativa e grava o canal"

# Tag 1.0.0: detached HEAD no commit da tag
bash "$UPDATE_SCRIPT" apply 1.0.0 >/dev/null
if git -C "$WORK/work" symbolic-ref -q HEAD >/dev/null; then
    fail "apply 1.0.0 deveria ficar em detached HEAD"
fi
[[ "$(git -C "$WORK/work" rev-parse HEAD)" == "$(git -C "$WORK/work" rev-parse refs/tags/1.0.0)" ]] || fail "apply 1.0.0 não apontou para a tag"
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "1.0.0" ]] || fail "canal 1.0.0 não foi persistido"
ok "apply de tag fica em detached HEAD e grava o canal"

# Tag reescrita: mesmo nome, novo commit → update deve buscar com force
git -C "$WORK/seed" switch -q main
printf 'main 2\n' > "$WORK/seed/main2.txt"
git -C "$WORK/seed" add main2.txt
git -C "$WORK/seed" commit -q -m "commit main 2"
git -C "$WORK/seed" tag -f 1.0.0 main >/dev/null
git -C "$WORK/seed" push -q --force origin 1.0.0
NEW_TAG_COMMIT="$(git -C "$WORK/seed" rev-parse 1.0.0)"
bash "$UPDATE_SCRIPT" apply 1.0.0 >/dev/null
[[ "$(git -C "$WORK/work" rev-parse HEAD)" == "$NEW_TAG_COMMIT" ]] || fail "tag reescrita não foi atualizada (fetch --tags --force)"
ok "tag reescrita é atualizada no update"

# Canal inexistente falha e preserva o canal gravado
if bash "$UPDATE_SCRIPT" apply nao-existe >/dev/null 2>&1; then
    fail "apply de canal inexistente deveria falhar"
fi
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "1.0.0" ]] || fail "canal gravado foi alterado após falha"
ok "canal inexistente falha sem alterar o canal gravado"

# --- Sincronização de dependências --------------------------------------------
# Altera um manifesto no remoto e aplica com DOTFILES_SKIP_DEPS desligado:
# o sync-deps.sh stub deve ser executado.
git -C "$WORK/seed" switch -q main
printf 'extra\n' >> "$WORK/seed/os/linux/Aptfile"
git -C "$WORK/seed" commit -q -am "altera Aptfile"
git -C "$WORK/seed" push -q origin main
DEPS_MARKER="$WORK/deps-ran"
rm -f "$DEPS_MARKER"
DOTFILES_SKIP_DEPS=0 DEPS_MARKER="$DEPS_MARKER" bash "$UPDATE_SCRIPT" apply main >/dev/null
[[ -f "$DEPS_MARKER" ]] || fail "sync-deps.sh não foi executado após alteração de Aptfile"
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "main" ]] || fail "canal main não foi persistido no update com dependências"
ok "alteração de manifesto executa sync-deps.sh"

# --- Canal stable com release mockada (sem rede) -----------------------------
mkdir -p "$WORK/mock/releases/tag"
: > "$WORK/mock/releases/tag/1.0.0"
MOCK_RELEASES_URL="file://$WORK/mock/releases/tag/1.0.0"
[[ "$(DOTFILES_RELEASES_LATEST_URL="$MOCK_RELEASES_URL" bash "$UPDATE_SCRIPT" resolve stable)" == "tag 1.0.0" ]] || fail "resolve stable mockado deveria retornar 'tag 1.0.0'"
DOTFILES_RELEASES_LATEST_URL="$MOCK_RELEASES_URL" bash "$UPDATE_SCRIPT" apply stable >/dev/null
if git -C "$WORK/work" symbolic-ref -q HEAD >/dev/null; then
    fail "apply stable deveria ficar em detached HEAD"
fi
[[ "$(git -C "$WORK/work" rev-parse HEAD)" == "$(git -C "$WORK/work" rev-parse refs/tags/1.0.0)" ]] || fail "apply stable não apontou para a tag da release"
[[ "$(git -C "$WORK/work" config --local --get dotfiles.channel)" == "stable" ]] || fail "canal stable não foi persistido"
ok "resolve/apply stable com release mockada"

# --- Resolução de canais (depende de rede) -----------------------------------
if [[ "${SKIP_NETWORK_TESTS:-0}" == "1" ]]; then
    ok "testes de rede ignorados (SKIP_NETWORK_TESTS=1)"
else
    [[ "$(bash "$UPDATE_SCRIPT" resolve main)" == "branch main" ]] || fail "resolve main deveria retornar 'branch main'"
    ok "resolve main → branch"
    [[ "$(bash "$UPDATE_SCRIPT" resolve 1.0.0)" == "tag 1.0.0" ]] || fail "resolve 1.0.0 deveria retornar 'tag 1.0.0' (tag sem scripts/sync-deps.sh)"
    ok "resolve 1.0.0 → tag"
    [[ "$(bash "$UPDATE_SCRIPT" resolve 2.0.0)" == "tag 2.0.0" ]] || fail "resolve 2.0.0 deveria retornar 'tag 2.0.0'"
    ok "resolve 2.0.0 → tag"
    STABLE="$(bash "$UPDATE_SCRIPT" resolve stable)" || fail "resolve stable falhou"
    if [[ ! "$STABLE" =~ ^tag\ v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        fail "resolve stable retornou valor inesperado: $STABLE"
    fi
    ok "resolve stable → $STABLE"
fi

printf "🎉 Testes de canais e update concluídos com sucesso!\n"
