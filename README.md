> [EN] English version available here: [README.en.md](./README.en.md)

![dotfiles](images/dotfiles-banner.png)

# 🧰 Repositório de `.dotfiles`

**Este repositório contém meus arquivos de configuração (dotfiles) para o ambiente de desenvolvimento, utilizando `zsh`, `Oh My Zsh` e `Powerlevel10k`.**

O objetivo é ter um ambiente produtivo, bonito e facilmente replicável com um único comando.

| Plataforma              | Status       | Shell             |
| ----------------------- | ------------ | ----------------- |
| 🐧 Linux / WSL (Ubuntu) | ✅ Suportado | `zsh` + Oh My Zsh |
| 🍎 macOS                | ✅ Suportado | `zsh` + Oh My Zsh |

## ✨ Características

- **Instalação Automatizada**: Um único comando para configurar todo o ambiente.
- **Tema Powerlevel10k**: Altamente customizável, com seleção interativa de temas e excelente performance.
- **Plugins Essenciais**: `zsh-autosuggestions` e `zsh-syntax-highlighting` ativados via `plugins=()` do Oh My Zsh (já incluídos no próprio OMZ, sem clones externos).
- **Estrutura Modular**: Configurações separadas para `aliases`, `funções`, `path` e `linguagens`.
- **Atualizações Fáceis**: Comando `dotfiles_update` para sincronizar suas configurações com o repositório.
- **Configurações Locais**: Suporte para `.zshrc.local` (configurações privadas de shells interativos), `.zshenv.local` (variáveis de ambiente disponíveis em toda invocação do zsh) e `.gitconfig.local` (identidade e configurações pessoais do Git), todos não versionados.
- **Comandos Principais**: Funções como `dotfiles_help`, `dotfiles_update`, `dotfiles_theme`, `dotfiles_ghtoken`, `dotfiles_gitconfig` e `dotfiles_reload` para facilitar manutenção e personalização.
- **Integração GitHub CLI**: Função interativa `dotfiles_ghtoken` para configurar e validar tokens do GitHub.
- **Testes Automatizados via Docker**: Validação do ambiente em container para garantir funcionamento em ambiente limpo.
- **Compatibilidade Total**: Otimizado para WSL/Ubuntu e macOS (com zsh nativo).

---

## 🚀 Instalação

### 📌 Pré-requisitos

Antes de começar, garanta que você tenha:

- **Fonte Nerd Font**: Instale a fonte **[MesloLGS NF](https://github.com/romkatv/powerlevel10k?tab=readme-ov-file#meslo-nerd-font-patched-for-powerlevel10k)** e **configure-a como padrão** no seu terminal.
- **Linux / WSL (Ubuntu/Debian)**: execute o instalador no terminal Bash. Em outras distros o script aborta com uma mensagem indicando o suporte restrito.
- **macOS**: execute o instalador no Terminal.app ou iTerm2.

### ⚡️ Instalação com Um Comando

Para configurar um novo ambiente, cole o comando abaixo no terminal correto da sua plataforma (Bash no Linux/WSL ou Terminal.app/iTerm2 no macOS).

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

Por padrão o comando instala o canal **`stable`**, a última GitHub Release publicada. O canal escolhido fica gravado em `~/.dotfiles/.git/config` (`dotfiles.channel`) e é seguido nas próximas atualizações. Para instalar a branch `main` (ou outra branch/tag para desenvolvimento), informe `DOTFILES_CHANNEL`:

```bash
DOTFILES_CHANNEL=main bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

O script de instalação fará o seguinte:

- **Linux / WSL (Ubuntu)**:
  instala as dependências do manifesto `os/linux/Aptfile` com `apt` (inclui `fastfetch`, quando disponível nos repositórios oficiais; caso contrário, avisa e continua sem ele), configura `locale` `pt_BR.UTF-8`, instala GitHub CLI e define o `zsh` como shell padrão. Em outras distros, o script aborta com uma mensagem indicando o suporte restrito a Ubuntu/Debian.
- **macOS**:
  instala e configura Homebrew (se necessário), instala as dependências do manifesto `os/macos/Brewfile` via `brew bundle` (incluindo `fastfetch` e GitHub CLI), usa o `zsh` nativo do macOS e define como shell padrão.
- **Todas as Plataformas**:
  instala Oh My Zsh (com os plugins `zsh-autosuggestions` e `zsh-syntax-highlighting`), tema Powerlevel10k, clona/atualiza `~/.dotfiles` e cria os symlinks de configuração.

Ao final, **reinicie seu terminal** para que todas as mudanças tenham efeito.

Em execuções não interativas (sem TTY), o tema padrão Clean é aplicado automaticamente. Para pré-escolher o tema já na primeira instalação (vale também no terminal interativo), use `DOTFILES_THEME=1|2|3` no comando único:

```bash
DOTFILES_THEME=2 bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

---

## 🖥️ Comandos Principais

Após a instalação, você pode utilizar comandos práticos para gerenciar e personalizar seu ambiente:

| Comando | O que faz |
| --- | --- |
| 💡 `dotfiles_help` | Mostra esta ajuda e a lista de comandos úteis dos `.dotfiles`. |
| 🔄 `dotfiles_update` | Atualiza os dotfiles pelo canal configurado (padrão: `stable`, última release) e restaura os symlinks. |
| 🚮 `dotfiles_uninstall` | Desinstala os `.dotfiles`, removendo os symlinks e preservando os arquivos locais. |
| 🎨 `dotfiles_theme` | Altera o tema do terminal com o seletor interativo do Powerlevel10k. |
| 👤 `dotfiles_gitconfig` | Configura a identidade Git (nome/e-mail) em `~/.gitconfig.local`, sem versionar dados pessoais. |
| 🔑 `dotfiles_ghtoken` | Configura o token do GitHub CLI de forma segura em `~/.zshenv.local`. |
| 🔁 `dotfiles_reload` | Recarrega o Zsh (`source ~/.zshrc`), aplicando as alterações de configuração. |
| 🩺 `dotfiles_diagnostic` | Gera um diagnóstico do ambiente e dos `.dotfiles` (ferramentas, symlinks, tema, Git), sem alterar nada. |

Esses comandos estão disponíveis automaticamente após a instalação e facilitam a manutenção e personalização do seu ambiente.

---

## 🔄 Atualizando as Configurações

Para manter suas configurações atualizadas, basta executar o comando:

```shell
dotfiles_update
```

Este comando atualiza o repositório pelo canal configurado, recria os symlinks e aplica as configurações. Os canais disponíveis são:

- **`stable`** (padrão): última GitHub Release publicada (exige versão `>= 3.0.0`), mais estável para o uso diário;
- **qualquer outro valor**: nome de uma branch (ex.: `main`, `develop`) ou tag (ex.: `3.0.0`); tags semver anteriores à `3.0.0` (como `1.0.0`, `2.0.0` e `v2.0.0`) são bloqueadas, enquanto tags não-semver continuam aceitas.

Para instalar, o canal precisa ser uma branch ou tag com o layout atual do instalador (`scripts/sync-deps.sh`); tags não-semver seguem sujeitas a esse layout. Ao executar novamente o instalador em um clone existente, o canal gravado é mantido, salvo se `DOTFILES_CHANNEL`/`DOTFILES_REF` for informado.

Para trocar de canal permanentemente:

```shell
dotfiles_update main     # passa a seguir a branch main
dotfiles_update stable   # volta para a última release
```

O canal fica gravado em `~/.dotfiles/.git/config` (`dotfiles.channel`), não é versionado e vale para o clone local. Se a atualização alterar manifestos de dependência (`os/linux/Aptfile`, `os/macos/Brewfile`) ou scripts de dependência (`sync-deps.sh`/`utils.sh`), o `sync-deps.sh` é executado automaticamente, use `DOTFILES_SKIP_DEPS=1 dotfiles_update` para pular essa etapa.

O arquivo `zsh/.p10k.zsh` é preservado durante a atualização, então temas personalizados (inclusive os criados com `p10k configure`) não são sobrescritos.

> ⚠️ Ao trocar de canal, o repositório é sincronizado com a ref escolhida (inclusive mudanças de versão para baixo). Alterações locais em arquivos versionados são descartadas; use `~/.zshrc.local`, `~/.zshenv.local` e `~/.gitconfig.local` para personalizações.

---

## 🚮 Desinstalando os .dotfiles

Para desfazer a instalação dos .dotfiles, basta executar o comando:

```shell
dotfiles_uninstall
```

Este comando (um alias para a função `dotuninstall()`) executa `scripts/uninstall.sh`, que remove apenas os symlinks do `$HOME` que apontam para `~/.dotfiles`, **preserva** seus arquivos locais (`.zshrc.local`, `.zshenv.local`, `.gitconfig.local`) e mantém o clone do repositório e o Oh My Zsh, a menos que você peça — tudo após uma confirmação.

Use `--yes` (`-y`) para pular a confirmação (obrigatório em ambiente sem TTY, ex.: CI), `--dotfiles` para remover também `~/.dotfiles`, `--zsh` para remover também Oh My Zsh, plugins e o tema Powerlevel10k, e `--all` como atalho para `--dotfiles --zsh`. Um symlink apontando para fora do repositório é sempre preservado, e um tema customizado em `zsh/.p10k.zsh` é avisado antes da remoção.

O mesmo resultado pode ser obtido diretamente com `bash ~/.dotfiles/scripts/uninstall.sh`. Para voltar o shell padrão: `chsh -s /bin/bash`.

---

## 🩺 Diagnosticando o ambiente

Para verificar se o ambiente está saudável, basta executar o comando:

```shell
dotfiles_diagnostic
```

Este comando (um alias para a função `dotdoctor()`) executa `scripts/dotdoctor.sh`, que confere as ferramentas (`git`, `zsh`, `curl`, `tar`, `gh`, `fastfetch`), o Oh My Zsh com seus plugins, o tema `.p10k.zsh`, os symlinks do `$HOME`, o shell padrão, o locale `pt_BR`, a configuração do Git e a autenticação do GitHub CLI. Tudo é feito **somente leitura**, sem alterar nada no sistema.

O resumo final mostra `✅`/`⚠️`/`❌` e o script sai com código 1 apenas quando há `❌`; avisos não interrompem a execução. O mesmo diagnóstico pode ser chamado diretamente com `bash ~/.dotfiles/scripts/dotdoctor.sh`.

---

## 🎨 Personalização de Temas

### 🖌️ Selecionando um dos Temas pré-definidos

Para escolher um tema, execute o seguinte comando:

```shell
dotfiles_theme
```

Este comando abrirá um seletor interativo com:

- **Temas pré-existentes**: **🧼 Clean** (padrão), **🌈 Rainbow**, **🌑 Darkest** e **🌒 Darkest V2**.
- **Temas locais**: temas salvos por você em `~/.dotfiles-themes` (quando existirem).
- **Personalização**: opção `[0]` para configurar o seu próprio tema com o `p10k configure`; pressione `Esc` para cancelar sem alterar o tema atual.

Também é possível escolher pelo número do menu ou pelo slug do tema (ex.: `clean`, `rainbow`, `darkest`, `darkest-v2`), inclusive via `DOTFILES_THEME`:

```shell
DOTFILES_THEME=darkest-v2 ./scripts/install.sh
```

Após selecionar o tema, o script irá gerar o arquivo `zsh/.p10k.zsh` necessário com as configurações correspondentes.

### ✏️ Criando o seu próprio tema

No menu do `dotfiles_theme`, escolha a opção `[0] - 🛠️ Personalizar o seu próprio tema` para abrir o configurador do Powerlevel10k (`p10k configure`).

O script executa o configurador em um subprocesso isolado, valida o resultado e reverte automaticamente alterações feitas no `~/.zshrc` pelo wizard (o instant prompt e o carregamento do `.p10k.zsh` já estão configurados pelo repositório). Ao final, você pode salvar o tema em `~/.dotfiles-themes/` para reutilizá-lo no menu; essa pasta fica fora do repositório e é preservada nas atualizações.

---

## 🐙 Configurando GitHub CLI

Para usar comandos como `gh pr create`, `gh issue list`, você precisa configurar um token do GitHub.

### 🔑 Configurar Token do GitHub

Execute o comando interativo:

```shell
dotfiles_ghtoken
```

Este comando irá:

1. Orientar você a gerar um novo token em [github.com/settings/personal-access-tokens](https://github.com/settings/personal-access-tokens)
2. Pedir para você colar o token (entrada oculta por segurança)
3. Validar o token com o GitHub
4. Salvar o token no arquivo `~/.zshenv.local` com permissões restritas (600)

O token persiste em `~/.zshenv.local`, que não é versionado, portanto é seguro e não será perdido ao atualizar os `.dotfiles`. Como esse arquivo é carregado pelo `~/.zshenv`, o token fica disponível até para comandos `gh` em scripts e automações — o `~/.zshrc.local` só é lido em shells interativos.

---

## 👤 Configurando a identidade Git

A identidade do Git (`user.name` e `user.email`) **não fica mais versionada** no `.gitconfig` do repositório — assim, outras pessoas podem usar o projeto com seus próprios dados. Ela é definida em `~/.gitconfig.local` (não versionado), que é incluído automaticamente pelo `~/.gitconfig`.

Para configurar de forma interativa:

```shell
dotfiles_gitconfig
```

Este comando irá:

1. Pedir o seu nome e e-mail (pessoal ou corporativo)
2. Se já existirem valores no arquivo, perguntar se deseja substituir — sem apagar o restante do conteúdo
3. Salvar em `~/.gitconfig.local` com permissões restritas (600)

> ⚠️ Não use `git config --global` para definir a identidade: `~/.gitconfig` é um symlink para o arquivo versionado do repositório, e a alteração seria perdida no próximo `dotfiles_update`. Use sempre `dotfiles_gitconfig`.

Para outras configurações pessoais (assinatura de commits, credenciais, proxy corporativo etc.), edite `~/.gitconfig.local` usando o modelo `git/.gitconfig.local.example` como referência.

---

## 🛠️ Personalização das Configurações

A estrutura modular facilita a personalização. Você pode editar os seguintes arquivos:

- **`zsh/aliases.zsh`**: Adicione seus próprios atalhos de linha de comando.
- **`zsh/functions.zsh`**: Crie funções de shell mais complexas.
- **`zsh/path.zsh`**: Modifique o `$PATH` e outras variáveis de ambiente.
- **`zsh/languages.zsh`**: Configure as ferramentas para suas linguagens de programação.
- **`.zshrc.local`**: configurações **privadas** apenas para shells interativos (aliases, funções). Para variáveis de ambiente e tokens disponíveis em toda invocação, use `~/.zshenv.local`.
- **`os/linux/symlinks.conf`**: Arquivo de manifesto que define quais arquivos do repositório devem ser linkados para o seu `$HOME` no Linux/WSL.
- **`os/linux/.wslconfig_*`**: configurações de memória/CPU do WSL2 — copiadas manualmente para o perfil do Windows (veja a seção abaixo).

### 🌐 Variáveis de ambiente em todas as invocações (`.zshenv`)

O zsh lê `~/.zshenv` em **toda** invocação — login, não-login, interativa e não-interativa —, enquanto `~/.zshrc.local` só é lido em shells interativos. Por isso:

- **`zsh/.zshenv`**: variáveis de ambiente genéricas e leves, linkadas em `~/.zshenv`;
- **`~/.zshenv.local`**: configurações específicas da máquina (certificados, tokens, paths internos). Não é versionado e é carregado por `~/.zshenv`. Use `zsh/.zshenv.local.example` como modelo e configure a permissão `600`.

### 🔗 Gerenciando Links Simbólicos com `os/common/symlinks.conf`

**Formato do arquivo:**

O arquivo de symlinks comum a todas as plataformas fica em `os/common/symlinks.conf`. O script `restore.sh` usa este arquivo para Linux e macOS.

Cada linha representa um link simbólico e segue o formato:

```text
# Formato: <arquivo_no_repo> <destino_no_home>
zsh/.zshrc      .zshrc
zsh/.p10k.zsh   .p10k.zsh
git/.gitconfig  .gitconfig
```

Você pode adicionar outros arquivos seguindo esse padrão. Comentários (linhas iniciadas com `#`) são permitidos.

**Exemplo Prático: Adicionando seu `.gitconfig`**

1. **Crie o arquivo** dentro do seu repositório. Por exemplo, você pode criar uma pasta `git` e colocar seu arquivo de configuração lá: `~/.dotfiles/git/.gitconfig`.
2. **Adicione a entrada** no `os/common/symlinks.conf`:

   ```text
   zsh/.zshrc .zshrc
   zsh/.p10k.zsh .p10k.zsh
   git/.gitconfig .gitconfig
   ```

3. **Execute a atualização**:

   ```shell
   dotfiles_update
   ```

   O script irá criar automaticamente o link simbólico de `~/.gitconfig` para `~/.dotfiles/git/.gitconfig`.

4. **Execute o comando para recarregar as configurações**:

```shell
dotfiles_reload
```

### ⚙️ Configurações do WSL (`.wslconfig`)

O arquivo `os/linux/.wslconfig_desktop` controla memória, CPUs e swap do WSL2. Ele fica **fora** do `$HOME` do WSL — o `.wslconfig` vive na pasta do usuário no Windows —, por isso não pode ser criado como symlink pelo `restore.sh` e precisa ser copiado manualmente:

```shell
cp ~/.dotfiles/os/linux/.wslconfig_desktop "/mnt/c/Users/$USER/.wslconfig"
```

Depois reinicie o WSL (`wsl --shutdown` no PowerShell) para aplicar as alterações. O `install.sh` exibe esse aviso automaticamente quando detecta WSL e não encontra `.wslconfig` no perfil do Windows.

### 🤖 Instruções para agentes de IA (OpenCode)

As instruções são carregadas em camadas e **combinadas** pelo OpenCode:

- `~/.config/opencode/AGENTS.md`: instruções globais da máquina (normalmente da empresa). **Não são alteradas por este projeto.**
- `~/AGENTS.md`: suas preferências pessoais, vindas de `agents/AGENTS.md`.
- `AGENTS.md`: regras específicas deste repositório.

A skill `diretrizes-codificacao` fica em `~/.agents/skills/diretrizes-codificacao/` e é descoberta automaticamente pelo OpenCode.

Os links são criados por `install.sh` e `dotupdate` a partir de `os/<plataforma>/symlinks.conf`. Em workspaces fora da sua home, o OpenCode não lê `~/AGENTS.md`: nesse caso valem apenas as instruções globais da máquina e as do projeto. O arquivo `~/.config/opencode/opencode.jsonc` não é modificado.

---

## 🧪 Testando com Docker

Para garantir que os scripts de instalação funcionem corretamente em um ambiente limpo e isolado, você pode usar o `Dockerfile` incluído no projeto. O sistema executa automaticamente a instalação completa e valida se tudo está funcionando.

**O que é validado:**

- ✅ **Links simbólicos**: Verifica se todos os .dotfiles estão corretamente linkados para o diretório `$HOME`
- ✅ **Carregamento do Zsh**: Testa se o shell Zsh consegue carregar todas as configurações sem erros
- ✅ **Plugins do Oh My Zsh**: Confirma que os plugins `zsh-autosuggestions` e `zsh-syntax-highlighting` estão presentes no núcleo do Oh My Zsh (e que não há clones legados em `custom/plugins`)
- ✅ **Fastfetch**: Confirma a presença do Fastfetch quando disponível nos repositórios da versão

- **Construa a imagem Docker:**
  Na raiz do projeto, execute o comando para criar a imagem de teste.

  ```shell
  docker build -t dotfiles-test .
  ```

- **Execute os testes automatizados:**
  Este comando sobrescreve o CMD padrão e executa apenas a instalação e validação automatizada, saindo após os testes:

  ```shell
  docker run --rm dotfiles-test /bin/bash -c "chmod +x .dotfiles/scripts/install.sh .dotfiles/scripts/test.sh && .dotfiles/scripts/install.sh && .dotfiles/scripts/test.sh"
  ```

- **Teste interativo (opcional):**
  Este comando usa o CMD padrão do container, que executa instalação, testes E abre um shell Zsh interativo para exploração manual:

  ```shell
  docker run -it --rm dotfiles-test
  ```

---

## 🧪 Testando Instalação com Um Comando

Para testar uma branch antes do merge, o `install.sh` (bootstrap) continua vindo da `main`; o código instalado é o da branch informada em `DOTFILES_CHANNEL`:

```bash
DOTFILES_CHANNEL=feature/sua-branch bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

Se a branch também alterar o próprio `install.sh`, use a URL da branch (e `DOTFILES_REF`, mantido por compatibilidade):

```bash
DOTFILES_REF=feature/sua-branch bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/feature/sua-branch/scripts/install.sh)"
```

O CI roda em push para `main`, pull requests e push de tags. Releases `stable` são publicadas manualmente a partir de uma tag (ex.: `3.0.0`) somente após o CI passar; publique versões em ordem crescente, pois `stable` resolve pela release publicada mais recente. A tag `3.0.0` deve ser criada a partir da `main` após o merge e a release publicada imediatamente, pois o canal `stable` também exige versão `>= 3.0.0`.

---

## 📂 Estrutura do Projeto

```text
.dotfiles/
├── AGENTS.md                    → Regras específicas deste repositório para agentes de IA.
├── agents/
│   ├── AGENTS.md                → Preferências pessoais (linkadas em `~/AGENTS.md`).
│   └── .agents/skills/          → Skills globais (linkadas em `~/.agents/skills/`).
├── git/
│   ├── .gitconfig               → Configurações do Git (aliases, editor, branch padrão).
│   └── .gitconfig.local.example → Modelo para configurações locais do Git (identidade, credenciais; não versionado).
├── os/
│   ├── common/                  → Configurações comuns a todas as plataformas.
│   │   └── symlinks.conf        → Symlinks compartilhados (Linux/macOS).
│   ├── linux/                   → Configurações específicas do Linux/WSL.
│   │   ├── .wslconfig_desktop   → Configurações do WSL2 (memória, CPUs e swap).
│   │   └── Aptfile              → Manifesto de pacotes apt do Ubuntu/Debian.
│   └── macos/                   → Configurações específicas do macOS.
│       └── Brewfile             → Manifesto de pacotes do Homebrew, usado pelo install.sh.
├── scripts/
│   ├── banner.sh                → Exibe uma mensagem de boas-vindas personalizada.
│   ├── dotdoctor.sh             → Diagnóstico do ambiente (somente leitura).
│   ├── install.sh               → Script principal de instalação (detecta o OS automaticamente).
│   ├── restore.sh               → Script para restaurar e criar os symlinks no diretório `$HOME`.
│   ├── select-theme.sh          → Script para selecionar o tema do Powerlevel10k.
│   ├── test.sh                  → Testes automatizados para validar a instalação.
│   ├── uninstall.sh             → Desinstalação segura (remove symlinks, preserva arquivos locais).
│   └── utils.sh                 → Funções utilitárias compartilhadas (detect_os, is_wsl, etc.).
├── zsh/
│   ├── .zshenv                  → Variáveis de ambiente para toda invocação do zsh.
│   ├── .zshenv.local.example    → Modelo para configurações locais (não versionadas).
│   ├── .zshrc.local.example     → Modelo para configurações locais do shell interativo.
│   ├── themes/                  → Temas Powerlevel10k pré-existentes.
│   │   ├── .p10k-clean.zsh      → Tema Powerlevel10k (visual limpo).
│   │   ├── .p10k-rainbow.zsh    → Tema Powerlevel10k (visual colorido).
│   │   ├── .p10k-darkest.zsh    → Tema Powerlevel10k (visual escuro).
│   │   ├── .p10k-darkest-v2.zsh → Tema Powerlevel10k (visual escuro e detalhado).
│   │   └── themes.conf          → Manifesto dos temas pré-existentes.
│   ├── .zshrc                   → Ponto de entrada que carrega todos os outros módulos.
│   ├── aliases.zsh              → Aliases para Git, Docker, Node/NPM.
│   ├── functions.zsh            → Funções customizadas (como `dotupdate`).
│   ├── languages.zsh            → Node/NVM, Python/pyenv, Go.
│   ├── path.zsh                 → Variáveis de ambiente e PATH.
│   ├── plugins.zsh              → Oh My Zsh + plugins nativos.
│   ├── setup.zsh                → Configurações do Powerlevel10k, histórico e autocompletion.
│   └── theme.zsh                → Define e carrega o tema Powerlevel10k.
├── .dockerignore                → Arquivos excluídos do contexto de build Docker.
├── .gitattributes               → Regras de EOL/encoding aplicadas aos arquivos do repositório.
├── .gitignore                   → Arquivos locais que não são versionados.
├── .editorconfig                → Configuração de estilo de código (indentação 2 espaços, LF, UTF-8).
├── .github/
│   └── workflows/ci.yml         → CI: lint (shellcheck), sintaxe Bash/Zsh e instalação em matriz Linux/macOS.
├── Dockerfile                   → Dockerfile para testes automatizados em ambiente isolado.
├── Makefile                     → Targets de desenvolvimento (lint, test, install, ci, clean).
├── images/                      → Imagens usadas neste README.
├── LICENSE                      → Licença do projeto.
├── README.en.md                 → Este arquivo em Inglês.
└── README.md                    → Este arquivo em Português.
```

## 🖼️ Imagens

### Temas (🧼 Clean / 🌑 Darkest / 🌈 Rainbow)

![dotfiles_theme](images/dotfiles-theme.png)

### Atualização

![dotfiles_update](images/dotfiles-update.png)

### VS Code Terminal

![VS Code Terminal](images/vscode-terminal.png)

### Windows Terminal

![Windows Terminal](images/windows-terminal.png)

## ⚙️ Automação e Qualidade de Código

### Makefile (desenvolvimento)

Targets para mantenedores (`make <target>`):

| Target      | Descrição                                           |
| ----------- | --------------------------------------------------- |
| `lint`      | Roda `shellcheck` em todos os scripts `.sh`         |
| `test`      | Executa a suíte de testes no container              |
| `install`   | Instalação fresh no container Docker                |
| `ci`        | Pipeline completo: lint + build + install + test    |
| `clean`     | Remove imagem Docker de teste e `Brewfile.lock.json` |

> **Nota**: usuário final usa os comandos `dotfiles_*` (`dotfiles_update`, `dotfiles_help`, `dotfiles_doctor`, `dotfiles_uninstall`, `dotfiles_theme`, `dotfiles_reload`, `dotfiles_gclean`). O Makefile é para desenvolvimento ativo do repositório.

### EditorConfig

O arquivo [`.editorconfig`](.editorconfig) garante formatação consistente entre editores:
- Indentação: 2 espaços
- Fim de linha: LF
- Encoding: UTF-8
- Remove espaços em branco no final das linhas
- Adiciona nova linha final nos arquivos

### Shellcheck

Todos os scripts `.sh` passam no `shellcheck` sem warnings. O lint roda:
- Local: `make lint` (ou `docker run --rm -v "$PWD:/mnt" -w /mnt koalaman/shellcheck:stable scripts/*.sh`)
- CI: job `lint` no GitHub Actions

### CI em Matriz

O pipeline (`.github/workflows/ci.yml`) executa em duas plataformas:
- **Linux** (`ubuntu-latest`): sintaxe + shellcheck + instalação completa via Docker + testes
- **macOS** (`macos-latest`): sintaxe + shellcheck + instalação nativa (Homebrew)

---

## ©️ Licença

Este repositório é de uso pessoal, mas sinta-se à vontade para se inspirar.
Ele está licenciado sob a licença MIT. Veja o arquivo [LICENSE](./LICENSE) para mais detalhes.
