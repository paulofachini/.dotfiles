# Instruções do projeto .dotfiles

## Visão geral

Repositório de dotfiles para Linux/WSL, macOS e Windows (Git Bash). A instalação é feita em um comando, via `scripts/install.sh`, e as atualizações via `dotfiles_update`.

## Pontos de entrada

- `scripts/install.sh` — detecta o OS, instala dependências e chama `restore.sh`.
- `zsh/.zshrc` — carrega a configuração do Zsh em ordem fixa.
- `scripts/restore.sh` — cria os symlinks a partir de `os/<plataforma>/symlinks.conf`.
- `scripts/test.sh` — valida symlinks, Zsh e plugins.

## Regras

1. **Ordem de carga do `zsh/.zshrc` é crítica:** `setup.zsh` → `path.zsh` → `languages.zsh` → `theme.zsh` → `plugins.zsh` → `aliases.zsh` → `functions.zsh` → `.zshrc.local`. Alterar a ordem quebra o instant prompt do Powerlevel10k.
2. **Cabeçalho padrão:** arquivos em `scripts/*.sh`, `zsh/*.zsh`, `zsh/.zshrc`, `zsh/.zshenv`, `os/*/symlinks.conf`, `git/.gitconfig*`, `.gitattributes`, `os/linux/.wslconfig_*` e `.github/workflows/*.yml` devem ter separador, título com ícone, autor, `Data` (criação), `Atualizado` (última alteração), versão e licença MIT. Ao alterar um arquivo com cabeçalho, atualize `Atualizado` (mês/ano) e incremente a `Versão` (patch para correções, minor para mudanças de comportamento). Em arquivos existentes, preserve o resumo atual e complete apenas os campos faltantes. Não altere os cabeçalhos gerados em `zsh/.p10k-*.zsh`.
3. **READMEs sincronizados:** mudanças em `README.md` (pt-BR) que alterem comportamento, pré-requisitos, comandos ou orientações por plataforma devem ser replicadas em `README.en.md` no mesmo commit. Não traduzir comandos, caminhos, flags, URLs ou chaves JSON.
4. **Novos arquivos de configuração:** adicione a entrada correspondente em todos os `os/*/symlinks.conf` aplicáveis.
5. **Idioma:** pt-BR em comentários e mensagens de commit; `README.en.md` permanece em inglês.

## Verificação

- `bash -n scripts/*.sh` para sintaxe.
- `docker build -t dotfiles-test . && docker run --rm dotfiles-test` — validação completa e isolada.
- `./scripts/test.sh` como complemento rápido; o teste de fallback pode exigir `sudo` interativo.
