> [PT-BR] Versão em português: [README.md](./README.md)

![dotfiles](images/dotfiles-banner.png)

# 🧰 `.dotfiles` Repository

**This repository contains my configuration files (dotfiles) for the development environment, using `zsh`, `Oh My Zsh`, and `Powerlevel10k`.**

The goal is to have a productive, beautiful, and easily replicable environment with a single command.

| Platform                | Status       | Shell             |
| ----------------------- | ------------ | ----------------- |
| 🐧 Linux / WSL (Ubuntu) | ✅ Supported | `zsh` + Oh My Zsh |
| 🍎 macOS                | ✅ Supported | `zsh` + Oh My Zsh |

## ✨ Features

- **Automated Installation**: One command to set up the entire environment.
- **Powerlevel10k Theme**: Highly customizable, with interactive theme selection and excellent performance.
- **Essential Plugins**: `zsh-autosuggestions` and `zsh-syntax-highlighting` enabled via Oh My Zsh's `plugins=()` (bundled with OMZ, no external clones).
- **Modular Structure**: Separate configurations for `aliases`, `functions`, `path`, and `languages`.
- **Easy Updates**: `dotfiles_update` command to sync your settings with the repository.
- **Local Configurations**: Support for `.zshrc.local` (private settings for interactive shells), `.zshenv.local` (environment variables available in every zsh invocation), and `.gitconfig.local` (personal Git identity and settings), all unversioned.
- **Main Commands**: Functions like `dotfiles_help`, `dotfiles_update`, `dotfiles_theme`, `dotfiles_ghtoken`, `dotfiles_gitconfig`, and `dotfiles_reload` to make maintenance and customization easier.
- **GitHub CLI Integration**: Interactive `dotfiles_ghtoken` function to configure and validate GitHub tokens.
- **Automated Testing via Docker**: Environment validation in a container to ensure everything works in a clean setup.
- **Full Compatibility**: Optimized for WSL/Ubuntu and macOS (with native zsh).

---

## 🚀 Installation

### 📌 Prerequisites

Before you start, make sure you have:

- **Nerd Font**: Install **[MesloLGS NF](https://github.com/romkatv/powerlevel10k?tab=readme-ov-file#meslo-nerd-font-patched-for-powerlevel10k)** and **set it as the default font** in your terminal.
- **Linux / WSL (Ubuntu/Debian)**: run the installer in a Bash terminal. On other distros the script aborts with a message stating that support is limited.
- **macOS**: run the installer in Terminal.app or iTerm2.

### ⚡️ One-Command Installation

To set up a new environment, paste the command below into the correct terminal for your platform (Bash on Linux/WSL or Terminal.app/iTerm2 on macOS).

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

By default the command installs the **`stable`** channel, the latest published GitHub Release. The chosen channel is stored in `~/.dotfiles/.git/config` (`dotfiles.channel`) and is followed on future updates. To install the `main` branch (or another branch/tag for development), set `DOTFILES_CHANNEL`:

```bash
DOTFILES_CHANNEL=main bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

The installation script will:

- **Linux / WSL (Ubuntu)**:
  installs dependencies from the `os/linux/Aptfile` manifest using `apt` (including `fastfetch` when available in the official repositories; otherwise it warns and continues without it), configures `pt_BR.UTF-8` locale, installs GitHub CLI, and sets `zsh` as default shell. On other distros, the script aborts with a message stating that support is limited to Ubuntu/Debian.
- **macOS**:
  installs and configures Homebrew (if needed), installs dependencies from the `os/macos/Brewfile` manifest via `brew bundle` (including `fastfetch` and GitHub CLI), uses native macOS `zsh`, and sets as default shell.
- **All Platforms**:
  installs Oh My Zsh (with the `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins), Powerlevel10k theme, clones/updates `~/.dotfiles`, and creates configuration symlinks.

At the end, **restart your terminal** so all changes take effect.

In non-interactive runs (no TTY), the default Clean theme is applied automatically. To pre-select the theme on the very first install (also honored in an interactive terminal), pass `DOTFILES_THEME=1|2|3` in the one-command installation:

```bash
DOTFILES_THEME=2 bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

---

## 🖥️ Main Commands

After installation, you can use handy commands to manage and customize your environment:

| Command | What it does |
| --- | --- |
| 💡 `dotfiles_help` | Shows this help and the list of useful `.dotfiles` commands. |
| 🔄 `dotfiles_update` | Updates the dotfiles through the configured channel (default: `stable`, latest release) and restores symlinks. |
| 🚮 `dotfiles_uninstall` | Uninstalls the `.dotfiles`, removing symlinks while preserving local files. |
| 🎨 `dotfiles_theme` | Changes the terminal theme with the interactive Powerlevel10k selector. |
| 👤 `dotfiles_gitconfig` | Configures the Git identity (name/email) in `~/.gitconfig.local`, without versioning personal data. |
| 🔑 `dotfiles_ghtoken` | Configures the GitHub CLI token securely in `~/.zshenv.local`. |
| 🔁 `dotfiles_reload` | Reloads Zsh (`source ~/.zshrc`), applying configuration changes. |
| 🩺 `dotfiles_diagnostic` | Generates a diagnosis of the environment and `.dotfiles` (tools, symlinks, theme, Git), without changing anything. |

These commands are available automatically after installation and make it easy to maintain and personalize your environment.

---

## 🔄 Updating Configurations

To keep your settings up to date, just run:

```shell
dotfiles_update
```

This command updates the repository through the configured channel, recreates symlinks, and applies the configuration. The available channels are:

- **`stable`** (default): latest published GitHub Release (requires version `>= 3.0.0`), more stable for daily use;
- **any other value**: a branch name (e.g., `main`, `develop`) or tag (e.g., `3.0.0`); semantic version tags older than `3.0.0` (such as `1.0.0`, `2.0.0`, and `v2.0.0`) are blocked, while non-semver tags remain accepted.

For installation, the channel must be a branch or tag with the current installer layout (`scripts/sync-deps.sh`); non-semver tags remain subject to that layout. Re-running the installer on an existing clone keeps the stored channel unless `DOTFILES_CHANNEL`/`DOTFILES_REF` is provided.

To permanently switch channels:

```shell
dotfiles_update main     # starts following the main branch
dotfiles_update stable   # goes back to the latest release
```

The channel is stored in `~/.dotfiles/.git/config` (`dotfiles.channel`); it is not versioned and applies to the local clone. If the update changes dependency manifests (`os/linux/Aptfile`, `os/macos/Brewfile`) or dependency scripts (`sync-deps.sh`/`utils.sh`), `sync-deps.sh` runs automatically, use `DOTFILES_SKIP_DEPS=1 dotfiles_update` to skip that step.

The `zsh/.p10k.zsh` file is preserved during updates, so custom themes (including those created with `p10k configure`) are not overwritten.

> ⚠️ When switching channels, the repository is synced to the chosen ref (including downgrades). Local changes to tracked files are discarded; use `~/.zshrc.local`, `~/.zshenv.local`, and `~/.gitconfig.local` for customizations.

---

## 🚮 Uninstalling the .dotfiles

To undo the installation of the .dotfiles, just run the command:

```shell
dotfiles_uninstall
```

This command (an alias for the `dotuninstall()` function) runs `scripts/uninstall.sh`, which removes only the `$HOME` symlinks pointing to `~/.dotfiles`, **preserves** your local files (`.zshrc.local`, `.zshenv.local`, `.gitconfig.local`), and keeps the repository clone and Oh My Zsh unless you ask for them — all after a confirmation prompt.

Use `--yes` (`-y`) to skip the confirmation (required without a TTY, e.g. CI), `--dotfiles` to also remove `~/.dotfiles`, `--zsh` to also remove Oh My Zsh, plugins, and the Powerlevel10k theme, and `--all` as a shortcut for `--dotfiles --zsh`. A symlink pointing outside the repository is always preserved, and a custom theme in `zsh/.p10k.zsh` is warned about before removal.

The same result can be achieved directly with `bash ~/.dotfiles/scripts/uninstall.sh`. To restore the default shell: `chsh -s /bin/bash`.

---

## 🩺 Diagnosing the environment

To check whether the environment is healthy, just run the command:

```shell
dotfiles_diagnostic
```

This command (an alias for the `dotdoctor()` function) runs `scripts/dotdoctor.sh`, which checks the tools (`git`, `zsh`, `curl`, `tar`, `gh`, `fastfetch`), Oh My Zsh with its plugins, the `.p10k.zsh` theme, the `$HOME` symlinks, the default shell, the `pt_BR` locale, the Git configuration, and GitHub CLI authentication. Everything is **read-only**, changing nothing on your system.

The final summary shows `✅`/`⚠️`/`❌` and the script exits with code 1 only when there is a `❌`; warnings never stop execution. The same diagnostic can be run directly with `bash ~/.dotfiles/scripts/dotdoctor.sh`.

---

## 🎨 Theme Customization

### 🖌️ Selecting a Predefined Theme

To choose a theme, run:

```shell
dotfiles_theme
```

This command opens an interactive selector with:

- **Pre-existing themes**: **🧼 Clean** (default), **🌈 Rainbow**, **🌑 Darkest**, and **🌒 Darkest V2**.
- **Local themes**: themes saved by you in `~/.dotfiles-themes` (when present).
- **Customization**: option `[0]` to configure your own theme with `p10k configure`; press `Esc` to cancel without changing the current theme.

You can also choose by menu number or theme slug (e.g., `clean`, `rainbow`, `darkest`, `darkest-v2`), including via `DOTFILES_THEME`:

```shell
DOTFILES_THEME=darkest-v2 ./scripts/install.sh
```

After selecting a theme, the script generates the required `zsh/.p10k.zsh` file with the corresponding settings.

### ✏️ Creating Your Own Theme

In the `dotfiles_theme` menu, choose `[0] - 🛠️ Personalizar o seu próprio tema` to open the Powerlevel10k configurator (`p10k configure`).

The script runs the configurator in an isolated subprocess, validates the result, and automatically reverts any changes the wizard makes to `~/.zshrc` (the instant prompt and `.p10k.zsh` loading are already configured by the repository). At the end, you can save the theme to `~/.dotfiles-themes/` to reuse it from the menu; this directory lives outside the repository and is preserved across updates.

---

## 🐙 Configuring GitHub CLI

To use commands like `gh pr create`, `gh issue list`, you need to configure a GitHub token.

### 🔑 Setting Up Your GitHub Token

Run the interactive setup command:

```shell
dotfiles_ghtoken
```

This command will:

1. Guide you to generate a new token at [github.com/settings/personal-access-tokens](https://github.com/settings/personal-access-tokens)
2. Ask you to paste your token (input is hidden for security)
3. Validate the token with GitHub
4. Save the token in the `~/.zshenv.local` file with restricted permissions (600)

The token persists in `~/.zshenv.local`, which is unversioned, so it's safe and won't be lost when you update the `.dotfiles`. Since that file is loaded by `~/.zshenv`, the token is also available to `gh` in scripts and automations — `~/.zshrc.local` is only read in interactive shells.

---

## 👤 Configuring Your Git Identity

The Git identity (`user.name` and `user.email`) is **no longer versioned** in the repository's `.gitconfig` — so other people can use the project with their own data. It is defined in `~/.gitconfig.local` (unversioned), which is included automatically by `~/.gitconfig`.

To configure it interactively:

```shell
dotfiles_gitconfig
```

This command will:

1. Ask for your name and email (personal or corporate)
2. If values already exist in the file, ask whether to replace them — without deleting the rest of the content
3. Save to `~/.gitconfig.local` with restricted permissions (600)

> ⚠️ Do not use `git config --global` to set the identity: `~/.gitconfig` is a symlink to the repository's versioned file, and the change would be lost on the next `dotfiles_update`. Always use `dotfiles_gitconfig`.

For other personal settings (commit signing, credentials, corporate proxy, etc.), edit `~/.gitconfig.local` using the `git/.gitconfig.local.example` template as a reference.

---

## 🛠️ Customizing Configurations

The modular structure makes customization easy. You can edit the following files:

- **`zsh/aliases.zsh`**: Add your own command line shortcuts.
- **`zsh/functions.zsh`**: Create more complex shell functions.
- **`zsh/path.zsh`**: Modify `$PATH` and other environment variables.
- **`zsh/languages.zsh`**: Configure tools for your programming languages.
- **`.zshrc.local`**: **private** settings for interactive shells only (aliases, functions). For environment variables and tokens available in every invocation, use `~/.zshenv.local`.
- **`os/linux/symlinks.conf`**: Manifest file that defines which repository files should be linked to your `$HOME` on Linux/WSL.
- **`os/linux/.wslconfig_*`**: WSL2 memory/CPU settings — copied manually to the Windows profile (see the section below).

### 🌐 Environment variables in every invocation (`.zshenv`)

zsh reads `~/.zshenv` on **every** invocation — login, non-login, interactive and non-interactive — while `~/.zshrc.local` is only read in interactive shells. Therefore:

- **`zsh/.zshenv`**: generic, lightweight environment variables, linked to `~/.zshenv`;
- **`~/.zshenv.local`**: machine-specific settings (certificates, tokens, internal paths). It is not versioned and is loaded by `~/.zshenv`. Use `zsh/.zshenv.local.example` as a template and set permissions to `600`.

### 🔗 Managing Symlinks with `os/common/symlinks.conf`

**File format:**

The common symlinks file for all platforms is at `os/common/symlinks.conf`. The `restore.sh` script uses this file for Linux and macOS.

Each line represents a symlink and follows the format:

```text
# Format: <repo_file> <home_destination>
zsh/.zshrc      .zshrc
zsh/.p10k.zsh   .p10k.zsh
git/.gitconfig  .gitconfig
```

You can add other files following this pattern. Comments (lines starting with `#`) are allowed.

**Practical Example: Adding your `.gitconfig`**

1. **Create the file** inside your repository. For example, you can create a `git` folder and put your config file there: `~/.dotfiles/git/.gitconfig`.
2. **Add the entry** in `os/common/symlinks.conf`:

   ```text
   zsh/.zshrc .zshrc
   zsh/.p10k.zsh .p10k.zsh
   git/.gitconfig .gitconfig
   ```

3. **Run the update**:

   ```shell
   dotfiles_update
   ```

   The script will automatically create the symlink from `~/.gitconfig` to `~/.dotfiles/git/.gitconfig`.

4. **Reload the configurations**:

```shell
dotfiles_reload
```

### ⚙️ WSL settings (`.wslconfig`)

The file `os/linux/.wslconfig_desktop` controls WSL2 memory, CPUs and swap. It lives **outside** the WSL `$HOME` — `.wslconfig` belongs to the Windows user profile —, so it cannot be created as a symlink by `restore.sh` and must be copied manually:

```shell
cp ~/.dotfiles/os/linux/.wslconfig_desktop "/mnt/c/Users/$USER/.wslconfig"
```

Then restart WSL (`wsl --shutdown` in PowerShell) to apply the changes. `install.sh` shows this hint automatically when it detects WSL and no `.wslconfig` exists in the Windows profile.

### 🤖 Instructions for AI agents (OpenCode)

Instructions are loaded in layers and **combined** by OpenCode:

- `~/.config/opencode/AGENTS.md`: machine-wide instructions (usually provided by the company). **This project does not change them.**
- `~/AGENTS.md`: your personal preferences, from `agents/AGENTS.md`.
- `AGENTS.md`: rules specific to this repository.

The `diretrizes-codificacao` skill lives in `~/.agents/skills/diretrizes-codificacao/` and is discovered automatically by OpenCode.

The links are created by `install.sh` and `dotupdate` from `os/<platform>/symlinks.conf`. For workspaces outside your home directory, OpenCode does not read `~/AGENTS.md`: only the machine-wide and project instructions apply. The `~/.config/opencode/opencode.jsonc` file is not modified.

---

## 🧪 Testing with Docker

To ensure the installation scripts work correctly in a clean, isolated environment, you can use the included `Dockerfile`. The system automatically runs the full installation and validates that everything works.

**What is validated:**

- ✅ **Symlinks**: Checks if all dotfiles are correctly linked to the `$HOME` directory
- ✅ **Zsh loading**: Tests if the Zsh shell can load all configs without errors
- ✅ **Oh My Zsh plugins**: Confirms that the `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins are present in Oh My Zsh core (and that there are no legacy clones in `custom/plugins`)
- ✅ **Fastfetch**: Confirms Fastfetch is present when available in the repositories for that version

- **Build the Docker image:**
  In the project root, run the command to create the test image.

  ```shell
  docker build -t dotfiles-test .
  ```

- **Run automated tests:**
  This command overrides the default CMD and runs only the installation and automated validation, exiting after the tests:

  ```shell
  docker run --rm dotfiles-test /bin/bash -c "chmod +x .dotfiles/scripts/install.sh .dotfiles/scripts/test.sh && .dotfiles/scripts/install.sh && .dotfiles/scripts/test.sh"
  ```

- **Interactive test (optional):**
  This command uses the container's default CMD, which runs installation, tests, AND opens an interactive Zsh shell for manual exploration:

  ```shell
  docker run -it --rm dotfiles-test
  ```

---

## 🧪 Testing One-Command Installation

For branch testing (before merging into `main`), the `install.sh` bootstrap still comes from `main`; the installed code comes from the branch set in `DOTFILES_CHANNEL`:

```bash
DOTFILES_CHANNEL=feature/your-branch bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

If the branch also changes `install.sh` itself, use the branch URL (and `DOTFILES_REF`, kept for compatibility):

```bash
DOTFILES_REF=feature/your-branch bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/feature/your-branch/scripts/install.sh)"
```

CI runs on pushes to `main`, pull requests, and tag pushes. `stable` releases are published manually from a tag (e.g., `3.0.0`) only after CI passes; publish versions in ascending order, since `stable` resolves to the most recently published release. The `3.0.0` tag must be created from `main` after the merge, and the release published immediately, because the `stable` channel also requires version `>= 3.0.0`.

---

## 📂 Project Structure

```text
.dotfiles/
├── AGENTS.md                    → Repository-specific rules for AI agents.
├── agents/
│   ├── AGENTS.md                → Personal preferences (linked to `~/AGENTS.md`).
│   └── .agents/skills/          → Global skills (linked to `~/.agents/skills/`).
├── git/
│   ├── .gitconfig               → Git settings (aliases, editor, default branch).
│   └── .gitconfig.local.example → Template for local Git settings (identity, credentials; unversioned).
├── os/
│   ├── common/                  → Configurations common to all platforms.
│   │   └── symlinks.conf        → Shared symlinks (Linux/macOS).
│   ├── linux/                   → Linux/WSL-specific configurations.
│   │   ├── .wslconfig_desktop   → WSL2 settings (memory, CPUs and swap).
│   │   └── Aptfile              → apt package manifest for Ubuntu/Debian.
│   └── macos/                   → macOS-specific configurations.
│       └── Brewfile             → Homebrew package manifest, used by install.sh.
├── scripts/
│   ├── banner.sh                → Shows a custom welcome message.
│   ├── dotdoctor.sh             → Environment diagnostic (read-only).
│   ├── install.sh               → Main installation script (auto-detects OS).
│   ├── restore.sh               → Script to restore and create symlinks in `$HOME`.
│   ├── select-theme.sh          → Script to select the Powerlevel10k theme.
│   ├── test.sh                  → Automated tests to validate installation.
│   ├── uninstall.sh             → Safe uninstall (removes symlinks, keeps local files).
│   └── utils.sh                 → Shared utility functions (detect_os, is_wsl, etc.).
├── zsh/
│   ├── .zshenv                  → Environment variables for every zsh invocation.
│   ├── .zshenv.local.example    → Template for local settings (not versioned).
│   ├── .zshrc.local.example     → Template for local interactive-shell settings.
│   ├── themes/                  → Pre-existing Powerlevel10k themes.
│   │   ├── .p10k-clean.zsh      → Powerlevel10k theme (clean look).
│   │   ├── .p10k-rainbow.zsh    → Powerlevel10k theme (colorful look).
│   │   ├── .p10k-darkest.zsh    → Powerlevel10k theme (dark look).
│   │   ├── .p10k-darkest-v2.zsh → Powerlevel10k theme (dark detailed look).
│   │   └── themes.conf          → Pre-existing themes manifest.
│   ├── .zshrc                   → Entry point that loads all other modules.
│   ├── aliases.zsh              → Aliases for Git, Docker, Node/NPM.
│   ├── functions.zsh            → Custom functions (like `dotupdate`).
│   ├── languages.zsh            → Node/NVM, Python/pyenv, Go.
│   ├── path.zsh                 → Environment variables and PATH.
│   ├── plugins.zsh              → Oh My Zsh + native plugins.
│   ├── setup.zsh                → Powerlevel10k, history, and autocompletion settings.
│   └── theme.zsh                → Defines and loads the Powerlevel10k theme.
├── .dockerignore                → Files excluded from the Docker build context.
├── .gitattributes               → EOL/encoding rules applied to repository files.
├── .gitignore                   → Local files that are not versioned.
├── .editorconfig                → Code style config (2-space indent, LF, UTF-8).
├── .github/
│   └── workflows/ci.yml         → CI: lint (shellcheck), Bash/Zsh syntax, and installation in Linux/macOS matrix.
├── Dockerfile                   → Dockerfile for automated tests in isolated environment.
├── Makefile                     → Development targets (lint, test, install, ci, clean).
├── images/                      → Images used in this README.
├── LICENSE                      → Project license.
├── README.en.md                 → This file in English.
└── README.md                    → This file in Portuguese.
```

## 🖼️ Images

### Themes (🧼 Clean / 🌑 Darkest / 🌈 Rainbow)

![dotfiles_theme](images/dotfiles-theme.png)

### Update

![dotfiles_update](images/dotfiles-update.png)

### VS Code Terminal

![VS Code Terminal](images/vscode-terminal.png)

### Windows Terminal

![Windows Terminal](images/windows-terminal.png)

## ⚙️ Automation and Code Quality

### Makefile (development)

Targets for maintainers (`make <target>`):

| Target      | Description                                           |
| ----------- | --------------------------------------------------- |
| `lint`      | Runs `shellcheck` on all `.sh` scripts              |
| `test`      | Runs the test suite in the container                |
| `install`   | Fresh installation in Docker container              |
| `ci`        | Full pipeline: lint + build + install + test        |
| `clean`     | Removes Docker test image and `Brewfile.lock.json`  |

> **Note**: end users use `dotfiles_*` commands (`dotfiles_update`, `dotfiles_help`, `dotfiles_doctor`, `dotfiles_uninstall`, `dotfiles_theme`, `dotfiles_reload`, `dotfiles_gclean`). The Makefile is for active repository development.

### EditorConfig

The [`.editorconfig`](.editorconfig) ensures consistent formatting across editors:
- Indentation: 2 spaces
- Line endings: LF
- Encoding: UTF-8
- Trim trailing whitespace
- Insert final newline

### Shellcheck

All `.sh` scripts pass `shellcheck` with no warnings. The lint runs:
- Local: `make lint` (or `docker run --rm -v "$PWD:/mnt" -w /mnt koalaman/shellcheck:stable scripts/*.sh`)
- CI: `lint` job in GitHub Actions

### CI Matrix

The pipeline (`.github/workflows/ci.yml`) runs on two platforms:
- **Linux** (`ubuntu-latest`): syntax + shellcheck + full Docker installation + tests
- **macOS** (`macos-latest`): syntax + shellcheck + native installation (Homebrew)

---

## ©️ License

This repository is for personal use, but feel free to take inspiration from it.
It is licensed under the MIT license. See the [LICENSE](./LICENSE) file for more details.
