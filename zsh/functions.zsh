# =====================================================================================
# ⚡ functions.zsh - Funções avançadas para automação
#
# Coleção de funções poderosas para tarefas comuns:
# - Gerenciamento de projetos e desenvolvimento
# - Utilitários de rede e conectividade
# - Ferramentas de produtividade e automação
# - Funções interativas com validação de entrada
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.13.0
# Licença: MIT
# =====================================================================================

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

# =====================================================================================
# 🧰 .dotfiles aliases para as funções
# =====================================================================================
alias dotfiles_help="dothelp"
alias dotfiles_update="dotupdate"
alias dotfiles_uninstall="dotuninstall"
alias dotfiles_theme="themeupdate"
alias dotfiles_reload='source ~/.zshrc'
alias dotfiles_ghtoken="ghtoken"
alias dotfiles_diagnostic="dotdoctor"
alias dotfiles_gitconfig="gitconfig"

# =====================================================================================
# 💡 Função para exibir ajuda dos .dotfiles
# Uso: dothelp
# Alias: dotfiles_help
# Exemplo: dotfiles_help (exibe a ajuda dos .dotfiles)
# Descrição: Mostra uma lista de comandos disponíveis para gerenciar os .dotfiles.
# Dependências: N/A
# =====================================================================================
dothelp() {
    local VERDE=$'\033[38;2;0;255;0m'
    local AMARELO=$'\033[38;2;255;255;0m'
    local BOLD=$'\033[1m'
    local RESET=$'\033[0m'

    printf "\n"
    printf "%s💡 Ajuda .dotfiles%s\n\n" "$BOLD" "$RESET"
    printf "%sComandos disponíveis:%s\n" "$BOLD" "$RESET"
    printf "  • 💡 %sdotfiles_help%s: Mostra esta ajuda e a lista de comandos úteis dos .dotfiles.\n" "$VERDE" "$RESET"
    printf "  • 🔄 %sdotfiles_update%s: Atualiza os dotfiles buscando as novidades da branch main e restaura os symlinks.\n" "$VERDE" "$RESET"
    printf "  • 🚮 %sdotfiles_uninstall%s: Desinstala os .dotfiles, removendo os symlinks e preservando os arquivos locais.\n" "$VERDE" "$RESET"
    printf "  • 🎨 %sdotfiles_theme%s: Altera o tema do terminal com o seletor interativo do Powerlevel10k.\n" "$VERDE" "$RESET"
    printf "  • 👤 %sdotfiles_gitconfig%s: Configura a identidade Git (nome/e-mail) em ~/.gitconfig.local, sem versionar dados pessoais.\n" "$VERDE" "$RESET"
    printf "  • 🔑 %sdotfiles_ghtoken%s: Configura o token do GitHub CLI de forma segura em ~/.zshenv.local.\n" "$VERDE" "$RESET"
    printf "  • 🔁 %sdotfiles_reload%s: Recarrega o ZSH (%ssource ~/.zshrc%s), aplicando as alterações de configuração.\n" "$VERDE" "$RESET" "$AMARELO" "$RESET"
    printf "  • 🩺 %sdotfiles_diagnostic%s: Gera um diagnóstico do ambiente e dos .dotfiles (ferramentas, symlinks, tema, Git), sem alterar nada.\n\n" "$VERDE" "$RESET"
}

# =====================================================================================
# 🔄 Função para atualizar os .dotfiles
# Uso: dotupdate [branch]
# Alias: dotfiles_update
# Exemplo: dotupdate (atualiza usando a branch main)
# Exemplo: dotupdate develop (atualiza usando a branch develop)
# Descrição: Atualiza o repositório dos .dotfiles, aplica as alterações
# e restaura as configurações personalizadas.
# Se a atualização alterar manifestos de dependência (Aptfile, Brewfile)
# ou sync-deps.sh/utils.sh, o sync-deps.sh é executado para manter as
# dependências sincronizadas (desative com DOTFILES_SKIP_DEPS=1).
# Esta função também atualiza o tema do Powerlevel10k e executa o script de
# restauração restore.sh.
# Ela é útil para manter o ambiente de desenvolvimento sempre atualizado com as últimas
# configurações e temas.
# Dependências: sync-deps.sh, select-theme.sh, restore.sh, banner.sh
# =====================================================================================
dotupdate() {
    local target_branch="${1:-main}"
    local prev_head=""

    echo "📦 Atualizando o repositório dos .dotfiles..."
    echo "🌿 Branch alvo: $target_branch"
    
    # Entrar no diretório do .dotfiles
    cd "$DOTFILES_DIR" || { echo "❌ Diretório $DOTFILES_DIR não encontrado"; return 1; }

    # Guarda o HEAD atual para detectar depois se a atualização mudou
    # os scripts de instalação (e, portanto, as dependências necessárias).
    prev_head="$(git rev-parse HEAD 2>/dev/null || true)"

    # Buscar alterações do remoto
    git fetch origin || { echo "❌ Falha ao buscar alterações do remoto"; cd "$HOME"; return 1; }

    # Validar que a branch existe no remoto
    if ! git show-ref --verify --quiet "refs/remotes/origin/$target_branch"; then
        echo "❌ Branch origin/$target_branch não encontrada no remoto"
        cd "$HOME"
        return 1
    fi

    # Garantir que a branch local alvo exista e esteja ativa
    if git show-ref --verify --quiet "refs/heads/$target_branch"; then
        git switch "$target_branch" || { echo "❌ Falha ao trocar para a branch $target_branch"; cd "$HOME"; return 1; }
    else
        git switch -c "$target_branch" --track "origin/$target_branch" || { echo "❌ Falha ao criar branch $target_branch rastreando origin/$target_branch"; cd "$HOME"; return 1; }
    fi

    # Sincronizar branch local com a branch remota
    git reset --hard "origin/$target_branch" || { echo "❌ Falha ao sincronizar $target_branch com origin/$target_branch"; cd "$HOME"; return 1; }
    # -fd (sem -x): preserva arquivos ignorados gerados localmente, como zsh/.p10k.zsh
    git clean -fd || { echo "❌ Falha ao limpar arquivos não rastreados"; cd "$HOME"; return 1; }

    # Garante permissões de execução nos scripts (novos scripts podem vir sem +x)
    chmod +x "$DOTFILES_DIR/scripts/"*.sh

    # Sincroniza dependências apenas se manifestos de dependência ou o próprio
    # sync-deps.sh mudaram — evita rodar desnecessariamente por mudanças em
    # banner.sh, restore.sh, select-theme.sh, etc.
    # Desative com DOTFILES_SKIP_DEPS=1 se preferir atualizar só os arquivos.
    if [ -n "$prev_head" ]; then
        deps_changed=0
        for trigger in \
            "os/linux/Aptfile" \
            "os/macos/Brewfile" \
            "scripts/sync-deps.sh" \
            "scripts/utils.sh"
        do
            if ! git diff --quiet "$prev_head" HEAD -- "$trigger" 2>/dev/null; then
                deps_changed=1
                break
            fi
        done

        if [ "$deps_changed" -eq 1 ]; then
            if [ "${DOTFILES_SKIP_DEPS:-0}" = "1" ]; then
                echo "⏭️ Manifestos de dependência alterados, mas DOTFILES_SKIP_DEPS=1 — pulando sincronização."
            else
                echo "📦 Manifestos de dependência alterados — sincronizando dependências..."
                if ! bash "$DOTFILES_DIR/scripts/sync-deps.sh"; then
                    echo "⚠️ Não foi possível sincronizar as dependências automaticamente."
                    echo "   Execute manualmente: bash ~/.dotfiles/scripts/sync-deps.sh"
                fi
            fi
        fi
    fi

    cd "$HOME"

    # Só recria o tema padrão se ainda não existir; preserva temas customizados
    if [ ! -f "$DOTFILES_DIR/zsh/.p10k.zsh" ]; then
        if ! themeupdate; then
            echo "❌ Falha ao aplicar o tema padrão."
            return 1
        fi
    fi

    # Restaurar symlinks e configurações
    echo "🔄 Aplicando as configurações com script de restauração restore.sh..."
    if ! "$DOTFILES_DIR/scripts/restore.sh"; then
        echo "❌ Falha ao restaurar os symlinks."
        return 1
    fi
    echo "🎉 .dotfiles atualizados com sucesso!"

    # Banner de boas-vindas
    "$DOTFILES_DIR/scripts/banner.sh"
}

# =====================================================================================
# 🎨 Função para alterar o tema do Powerlevel10k
# Uso: themeupdate
# Alias: dotfiles_theme
# Exemplo: themeupdate (atualiza o tema do Powerlevel10k)
# Descrição: Permite ao usuário escolher um novo tema para o Powerlevel10k
# e aplica as alterações.
# Dependências: select-theme.sh
# =====================================================================================
themeupdate() {
    echo "🎨 Atualizando o tema do Powerlevel10k..."
    
    # Entrar no diretório do .dotfiles
    cd "$DOTFILES_DIR" || { echo "❌ Diretório $DOTFILES_DIR não encontrado"; return 1; }

    # Seleciona o tema do Powerlevel10k
    if ! "$DOTFILES_DIR/scripts/select-theme.sh"; then
        echo "❌ Falha ao atualizar o tema do Powerlevel10k."
        cd "$HOME" || true
        return 1
    fi

    cd "$HOME" || return 1
    echo "🎨 Tema do Powerlevel10k atualizado com sucesso!"
}

# =====================================================================================
# 📁 Função para criar e navegar para diretório
# Uso: mkcd <nome-do-diretorio>
# Exemplo: mkcd projetos/meu-app
# =====================================================================================
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# =====================================================================================
# 🧹 Função para limpar branches Git mescladas
# Uso: gclean
# Exemplo: gclean (remove todas as branches locais já mescladas)
# =====================================================================================
gclean() {
    local current branch
    current=$(git branch --show-current)
    while read -r branch; do
        [[ -z "$branch" || "$branch" == "$current" ]] && continue
        [[ "$branch" == "main" || "$branch" == "master" ]] && continue
        git branch -d "$branch"
    done < <(git branch --format='%(refname:short)' --merged)
}

# =====================================================================================
# 🔧 Função para backup de arquivos
# Uso: backup <arquivo>
# Exemplo: backup config.txt (cria config.txt.backup.20251010_143022)
# =====================================================================================
backup() {
    cp "$1" "$1.backup.$(date +%Y%m%d_%H%M%S)"
}

# =====================================================================================
# 📦 Função para extrair qualquer arquivo
# Uso: extract <arquivo>
# Exemplos:
#   extract arquivo.tar.gz
#   extract projeto.zip
#   extract backup.7z
#   extract dados.tar.bz2
# Formatos suportados: tar.gz, tar.bz2, zip, rar, 7z, gz, bz2, tar, Z
# =====================================================================================
extract() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.bz2) tar xjf "$1" ;;
            *.tar.gz) tar xzf "$1" ;;
            *.bz2) bunzip2 "$1" ;;
            *.rar) unrar x "$1" ;;
            *.gz) gunzip "$1" ;;
            *.tar) tar xf "$1" ;;
            *.tbz2) tar xjf "$1" ;;
            *.tgz) tar xzf "$1" ;;
            *.zip) unzip "$1" ;;
            *.Z) uncompress "$1" ;;
            *.7z) 7z x "$1" ;;
            *) echo "'$1' cannot be extracted" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# =====================================================================================
# 🐙 Função para configurar GitHub CLI token
# Uso: ghtoken
# Alias: dotfiles_ghtoken
# Descrição: Configura o GH_TOKEN no arquivo ~/.zshenv.local de forma interativa.
# O token é salvo de forma segura com permissões restritas (600).
# O arquivo .zshenv.local persiste mesmo quando atualiza os dotfiles.
# Dependências: gh (GitHub CLI)
# =====================================================================================
ghtoken() {
    if ! command -v gh >/dev/null 2>&1; then
        echo "❌ GitHub CLI (gh) não encontrado. Instale-o antes de configurar o token."
        echo ""
        return 1
    fi

    echo ""
    echo "🐙 Configuração do GitHub CLI"
    echo ""
    echo "Para usar comandos como 'gh pr create', você precisa de um token GitHub."
    echo ""
    echo "📚 Como gerar um token:"
    echo "   1. Acesse: https://github.com/settings/personal-access-tokens"
    echo "   2. Clique em 'Generate new token'"
    echo "   3. Selecione as permissões: repo, read:org"
    echo "   4. Copie o token (aparece só uma vez!)"
    echo ""

    # Pergunta se tem o token
    local resposta
    read "?👉 Você já tem um token GitHub? (s/n): " resposta
    echo ""
    echo ""

    if [[ ! "$resposta" =~ ^[Ss]$ ]]; then
        echo "ℹ️ Tudo bem! Você pode gerar um token depois e executar esta função novamente."
        echo ""
        return 0
    fi

    local token
    read -s "?🔑 Cole seu token GitHub (será ocultado): " token
    echo ""
    echo ""

    if [[ -z "$token" ]]; then
        echo "❌ Token vazio. Operação cancelada."
        echo ""
        return 1
    fi

    local zshenv_local="$HOME/.zshenv.local"

    # Criar .zshenv.local se não existir
    if [[ ! -f "$zshenv_local" ]]; then
        cat > "$zshenv_local" << 'EOF'
# =====================================================================================
# 🔐 .zshenv.local - Variáveis de ambiente locais do Zsh
#
# Carregado por ~/.zshenv em TODA invocação do zsh (interativa ou não).
# Use-o para configurações específicas da máquina que NÃO devem ir para o repositório.
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# =====================================================================================

EOF
    fi
    chmod 600 "$zshenv_local"

    # Validar que o arquivo existe
    if [[ ! -f "$zshenv_local" ]]; then
        echo "❌ Não foi possível criar $zshenv_local"
        echo ""
        return 1
    fi

    # Atualizar ou adicionar o token
    if grep -q "export GH_TOKEN=" "$zshenv_local"; then
        # Token já existe, atualizar (escapa caracteres especiais do sed)
        local escaped_token="${token//\\/\\\\}"
        escaped_token="${escaped_token//&/\\&}"
        escaped_token="${escaped_token//|/\\|}"
        sed -i.bak "s|export GH_TOKEN=.*|export GH_TOKEN=\"$escaped_token\"|g" "$zshenv_local"
        rm -f "$zshenv_local.bak"
    else
        # Token não existe, adicionar
        echo "" >> "$zshenv_local"
        echo "# GitHub CLI Token" >> "$zshenv_local"
        echo "export GH_TOKEN=\"$token\"" >> "$zshenv_local"
    fi

    # Migrar token antigo do .zshrc.local (que só é lido em shells interativos)
    if [[ -f "$HOME/.zshrc.local" ]] && grep -q "export GH_TOKEN=" "$HOME/.zshrc.local"; then
        sed -i.bak '/^export GH_TOKEN=/d' "$HOME/.zshrc.local"
        rm -f "$HOME/.zshrc.local.bak"
    fi

    # Validar token
    echo "🔍 Validando token GitHub..."
    if GH_TOKEN="$token" gh auth status >/dev/null 2>&1; then
        echo "✅ Token validado com sucesso!"
        echo ""

        # Carregar na sessão atual
        export GH_TOKEN="$token"

        echo "🐙 GitHub CLI configurado!"
        echo "   Arquivo: $zshenv_local"
        echo "   Você já pode usar: gh pr create, gh issue list, etc."
        echo ""
        return 0
    else
        echo "❌ Token inválido ou expirado"
        echo ""
        echo "Verifique se o token:"
        echo "  • Está correto (copie novamente da página de tokens)"
        echo "  • Não expirou"
        echo "  • Tem as permissões corretas (repo, read:org)"
        echo ""
        return 1
    fi
}

# =====================================================================================
# 🐙 Função para configurar a identidade do Git
# Uso: gitconfig
# Alias: dotfiles_gitconfig
# Exemplo: gitconfig
# Descrição: Configura user.name e user.email de forma interativa no arquivo
# ~/.gitconfig.local (não versionado), incluído automaticamente pelo ~/.gitconfig.
# Se os dados já existirem, pergunta se deseja substituir e preserva todo o
# restante do arquivo (credenciais, proxy, certificados etc.).
# Dependências: git
# =====================================================================================
gitconfig() {
    local file="$HOME/.gitconfig.local"
    local current_name="" current_email=""
    local novo_nome="" novo_email=""
    local escrever_nome=0 escrever_email=0
    local resposta

    echo ""
    echo "🐙 Configuração de identidade Git"
    echo ""
    echo "📄 Arquivo: $file (não versionado; incluído pelo ~/.gitconfig)"
    echo ""

    # Lê os valores já configurados no arquivo local (se existir)
    if [[ -f "$file" ]]; then
        current_name="$(git config -f "$file" user.name 2>/dev/null)"
        current_email="$(git config -f "$file" user.email 2>/dev/null)"
    fi

    # --- user.name ---
    if [[ -n "$current_name" && ! "$current_name" == '<'*'>' ]]; then
        read "?👉 user.name atual: $current_name — substituir? (s/n): " resposta
        echo ""
        if [[ "$resposta" == [Ss] ]]; then
            read "?👤 Novo user.name (Enter mantém o atual): " novo_nome
            if [[ -n "$novo_nome" ]]; then
                escrever_nome=1
            else
                echo "   ↩️ Mantendo: $current_name"
            fi
        fi
    else
        read "?👤 user.name: " novo_nome
        if [[ -z "$novo_nome" ]]; then
            echo "❌ Nome vazio. Operação cancelada."
            echo ""
            return 1
        fi
        escrever_nome=1
    fi

    # --- user.email ---
    if [[ -n "$current_email" && ! "$current_email" == '<'*'>' ]]; then
        read "?👉 user.email atual: $current_email — substituir? (s/n): " resposta
        echo ""
        if [[ "$resposta" == [Ss] ]]; then
            read "?📧 Novo user.email (Enter mantém o atual): " novo_email
            while [[ -n "$novo_email" ]] && ! [[ "$novo_email" == *@*.* ]]; do
                echo "❌ E-mail inválido: $novo_email"
                read "?📧 Novo user.email (Enter mantém o atual): " novo_email
            done
            if [[ -n "$novo_email" ]]; then
                escrever_email=1
            else
                echo "   ↩️ Mantendo: $current_email"
            fi
        fi
    else
        read "?📧 user.email: " novo_email
        while true; do
            if [[ -z "$novo_email" ]]; then
                echo "❌ E-mail vazio. Operação cancelada."
                echo ""
                return 1
            fi
            if [[ "$novo_email" == *@*.* ]]; then
                break
            fi
            echo "❌ E-mail inválido: $novo_email"
            read "?📧 user.email: " novo_email
        done
        escrever_email=1
    fi

    # --- Nenhuma alteração solicitada ---
    if [[ "$escrever_nome" -eq 0 && "$escrever_email" -eq 0 ]]; then
        echo ""
        echo "ℹ️ Identidade atual mantida: ${current_name:-<vazio>} <${current_email:-<vazio>}>"
        echo ""
        return 0
    fi

    # --- Cria o arquivo com cabeçalho se ainda não existir ---
    if [[ ! -f "$file" ]]; then
        cat > "$file" << 'EOF'
# =====================================================================================
# 🔐 .gitconfig.local - Configurações locais e pessoais do Git
#
# NÃO é versionado. Incluído automaticamente pelo ~/.gitconfig.
# Use-o para identidade Git (user.name/user.email), credenciais, proxy,
# certificados e outras configurações específicas da sua máquina.
# Modelo com mais opções: ~/.dotfiles/git/.gitconfig.local.example
# =====================================================================================

EOF
    fi

    # --- Grava apenas as chaves informadas (preserva o restante do arquivo) ---
    if [[ "$escrever_nome" -eq 1 ]]; then
        git config -f "$file" user.name "$novo_nome"
    fi
    if [[ "$escrever_email" -eq 1 ]]; then
        git config -f "$file" user.email "$novo_email"
    fi
    chmod 600 "$file"

    echo ""
    echo "✅ Identidade Git salva em $file"
    echo "   $(git config -f "$file" user.name) <$(git config -f "$file" user.email)>"
    echo ""
    echo "💡 Outras configurações pessoais (assinatura de commits, credenciais,"
    echo "   proxy corporativo etc.): edite $file — modelo em"
    echo "   ~/.dotfiles/git/.gitconfig.local.example"
    echo ""
    return 0
}

# =====================================================================================
# 🚮 Função para desinstalar os .dotfiles
# Uso: dotuninstall [opções]
# Alias: dotfiles_uninstall
# Exemplo: dotfiles_uninstall --yes
# Descrição: Executa scripts/uninstall.sh, que remove os symlinks do $HOME que
# apontam para o repositório, preservando os arquivos locais (.zshrc.local etc.).
# Opções: --yes/-y (sem confirmação), --dotfiles, --zsh, --all (ver README).
# Dependências: scripts/uninstall.sh
# =====================================================================================
dotuninstall() {
    if [ ! -f "$DOTFILES_DIR/scripts/uninstall.sh" ]; then
        echo "❌ scripts/uninstall.sh não encontrado em $DOTFILES_DIR"
        return 1
    fi
    bash "$DOTFILES_DIR/scripts/uninstall.sh" "$@"
}

# =====================================================================================
# 🩺 Função para diagnosticar o ambiente dos .dotfiles
# Uso: dotdoctor
# Alias: dotfiles_diagnostic
# Exemplo: dotfiles_diagnostic (verifica o ambiente sem alterar nada)
# Descrição: Executa scripts/dotdoctor.sh, que confere ferramentas, Oh My Zsh,
# plugins, tema, symlinks, locale, Git e autenticação do GitHub CLI.
# Dependências: scripts/dotdoctor.sh
# =====================================================================================
dotdoctor() {
    if [ ! -f "$DOTFILES_DIR/scripts/dotdoctor.sh" ]; then
        echo "❌ scripts/dotdoctor.sh não encontrado em $DOTFILES_DIR"
        return 1
    fi
    bash "$DOTFILES_DIR/scripts/dotdoctor.sh"
}
