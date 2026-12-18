> [PT-BR] Versão em português: [README.md](./README.md)

![dotfiles](images/dotfiles-banner.png)

# 🧰 `.dotfiles` Repository

**This repository contains my configuration files (dotfiles) for the development environment, using `zsh`, `Oh My Zsh`, and `Powerlevel10k`.**

The goal is to have a productive, beautiful, and easily replicable environment with a single command.

| Platform                | Status       | Shell             |
| ----------------------- | ------------ | ----------------- |
| 🐧 Linux / WSL (Ubuntu) | ✅ Supported | `zsh` + Oh My Zsh |
| 🪟 Windows (Git Bash)   | ✅ Supported | `zsh` + Oh My Zsh |
| 🍎 macOS                | ✅ Supported | `zsh` + Oh My Zsh |

## ✨ Features

- **Automated Installation**: One command to set up the entire environment.
- **Powerlevel10k Theme**: Highly customizable, with interactive theme selection and excellent performance.
- **Essential Plugins**: `zsh-autosuggestions` and `zsh-syntax-highlighting` installed automatically.
- **Modular Structure**: Separate configurations for `aliases`, `functions`, `path`, and `languages`.
- **Easy Updates**: `dotfiles_update` command to sync your settings with the repository.
- **Local Configurations**: Support for `.zshrc.local` (private settings for interactive shells) and `.zshenv.local` (environment variables available in every zsh invocation), both unversioned.
- **Main Commands**: Functions like `dotfiles_help`, `dotfiles_update`, `dotfiles_theme`, `dotfiles_ghtoken`, and `dotfiles_reload` to make maintenance and customization easier.
- **GitHub CLI Integration**: Interactive `dotfiles_ghtoken` function to configure and validate GitHub tokens.
- **Automated Testing via Docker**: Environment validation in a container to ensure everything works in a clean setup.
- **Full Compatibility**: Optimized for WSL/Ubuntu, Windows (Git Bash), and macOS (with native zsh).

---

## 🚀 Installation

### 📌 Prerequisites

Before you start, make sure you have:

- **Nerd Font**: Install **[MesloLGS NF](https://github.com/romkatv/powerlevel10k?tab=readme-ov-file#meslo-nerd-font-patched-for-powerlevel10k)** and **set it as the default font** in your terminal.
- **Linux / WSL (Ubuntu/Debian)**: run the installer in a Bash terminal. On other distros the script aborts with a message stating that support is limited.
- **Windows**:
  manually install Git for Windows with `winget install --id Git.Git -e --source winget`.
- **Windows**:
  run the installer in Git Bash started as Administrator, not in PowerShell.
- **macOS**: run the installer in Terminal.app or iTerm2.

### ⚡️ One-Command Installation

To set up a new environment, paste the command below into the correct terminal for your platform (Bash on Linux/WSL or Git Bash on Windows). On Windows, start Git Bash as Administrator before running it.

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

The installation script will:

- **Linux / WSL (Ubuntu)**:
  installs dependencies from the `os/linux/Aptfile` manifest using `apt` (including `fastfetch`), configures `pt_BR.UTF-8` locale, installs GitHub CLI, and sets `zsh` as default shell. On other distros, the script aborts with a message stating that support is limited to Ubuntu/Debian.
- **Windows (Git Bash)**:
  installs `zsh` automatically (requires running as Administrator) and installs GitHub CLI.
- **macOS**:
  installs and configures Homebrew (if needed), installs dependencies from the `os/macos/Brewfile` manifest via `brew bundle` (including GitHub CLI), uses native macOS `zsh`, and sets as default shell.
- **All Platforms**:
  installs Oh My Zsh, plugins, Powerlevel10k theme, clones/updates `~/.dotfiles`, and creates configuration symlinks.

At the end, **restart your terminal** so all changes take effect.

In non-interactive runs (no TTY), the default Clean theme is applied automatically. To pre-select the theme on the very first install (also honored in an interactive terminal), pass `DOTFILES_THEME=1|2|3` in the one-command installation:

```bash
DOTFILES_THEME=2 bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/main/scripts/install.sh)"
```

### 🪟 Setting Up the ZSH with Git Bash Profile in Windows Terminal

After the one-command installation is complete, add the new profile manually in Windows Terminal:

- Open Windows Terminal.
- Click the dropdown arrow on the top bar and open Settings, or press `Ctrl + ,`.
- In the left sidebar, click add a new profile.
- Create an empty profile.
- Fill in the fields below and save.

```json
{
  "commandline": "C:\\Program Files\\Git\\usr\\bin\\zsh.exe -l",
  "elevate": true,
  "icon": "C:\\Program Files\\Git\\mingw64\\share\\git\\git-for-windows.ico",
  "name": "ZSH with Git Bash",
  "startingDirectory": "%USERPROFILE%"
}
```

---

## 🖥️ Main Commands

After installation, you can use handy commands to manage and customize your environment:

| Command            | What it does                                                                           |
| ------------------ | -------------------------------------------------------------------------------------- |
| `dotfiles_help`    | Shows a list of useful commands and help for the `.dotfiles`.                          |
| `dotfiles_update`  | Updates the `.dotfiles` repository, applies the latest configs, and restores symlinks. |
| `dotfiles_uninstall` | Uninstalls the `.dotfiles`, removing the symlinks while preserving your local files. |
| `dotfiles_theme`   | Opens the interactive Powerlevel10k theme selector to customize your terminal's look.  |
| `dotfiles_ghtoken` | Configures the GitHub CLI token interactively and securely in the `.zshenv.local` file. |
| `dotfiles_reload`  | Reloads Zsh, applying changes made to config files immediately.                        |
| `dotfiles_diagnostic` | Diagnoses the environment (tools, symlinks, theme, Git and GitHub CLI) without changing anything. |

These commands are available automatically after installation and make it easy to maintain and personalize your environment.

---

## 🔄 Updating Configurations

To keep your settings up to date with the latest changes from the repository, just run:

```shell
dotfiles_update
```

This command (an alias for the `dotupdate()` function) will automatically pull updates, recreate symlinks, and apply the configuration. If the update changes files under `scripts/`, `install.sh` runs afterwards to install any new dependencies — use `DOTFILES_SKIP_DEPS=1 dotfiles_update` to skip that step.

The `zsh/.p10k.zsh` file is preserved during updates, so custom themes (including those created with `p10k configure`) are not overwritten.

---

## 🗑️ Uninstalling the .dotfiles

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

This command (an alias for the `dotdoctor()` function) runs `scripts/dotdoctor.sh`, which checks the tools (`git`, `zsh`, `curl`, `tar`, `gh`), Oh My Zsh with its plugins, the `.p10k.zsh` theme, the `$HOME` symlinks, the default shell, the `pt_BR` locale, the Git configuration, and GitHub CLI authentication. Everything is **read-only**, changing nothing on your system.

The final summary shows `✅`/`⚠️`/`❌` and the script exits with code 1 only when there is a `❌`; warnings never stop execution. The same diagnostic can be run directly with `bash ~/.dotfiles/scripts/dotdoctor.sh`.

---

## 🎨 Theme Customization

### 🖌️ Selecting a Predefined Theme

To choose one of the predefined `.dotfiles` themes, run:

```shell
dotfiles_theme
```

This command will open an interactive selector where you can choose from the available themes:

- **🧼 Clean**: Clean and minimal look.
- **🌑 Darkest**: Dark theme.
- **🌈 Rainbow**: Colorful theme.

After selecting a theme, the script will generate the required `.p10k.zsh` file with the corresponding settings.

### ✏️ Creating Your Own Powerlevel10k Theme

If you don't want any of the available themes, you can create your own.
To do this, use the Powerlevel10k command by running in the terminal:

```shell
p10k configure
```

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

### 🔗 Managing Symlinks with `os/<platform>/symlinks.conf`

**File format:**

Each platform has its own symlinks file inside the `os/` folder: `os/linux/symlinks.conf`, `os/windows/symlinks.conf`, `os/macos/symlinks.conf`. The `restore.sh` script automatically detects the OS and uses the correct file.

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
2. **Add the entry** in `os/linux/symlinks.conf`:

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

The files `os/linux/.wslconfig_desktop` and `os/linux/.wslconfig_note` control WSL2 memory, CPUs and swap. They live **outside** the WSL `$HOME` — `.wslconfig` belongs to the Windows user profile —, so they cannot be created as symlinks by `restore.sh` and must be copied manually:

```shell
# Pick the variant that fits your machine
cp ~/.dotfiles/os/linux/.wslconfig_desktop "/mnt/c/Users/$USER/.wslconfig"
# or
cp ~/.dotfiles/os/linux/.wslconfig_note "/mnt/c/Users/$USER/.wslconfig"
```

Then restart WSL (`wsl --shutdown` in PowerShell) to apply the changes. `install.sh` shows this hint automatically when it detects WSL and no `.wslconfig` exists in the Windows profile.

### 🤖 Instructions for AI agents (OpenCode)

Instructions are loaded in layers and **combined** by OpenCode:

- `~/.config/opencode/AGENTS.md`: machine-wide instructions (usually provided by the company). **This project does not change them.**
- `~/AGENTS.md`: your personal preferences, from `global/AGENTS.md`.
- `AGENTS.md`: rules specific to this repository.

The `diretrizes-codificacao` skill lives in `~/.agents/skills/diretrizes-codificacao/` and is discovered automatically by OpenCode.

The links are created by `install.sh` and `dotupdate` from `os/<platform>/symlinks.conf`. For workspaces outside your home directory, OpenCode does not read `~/AGENTS.md`: only the machine-wide and project instructions apply. The `~/.config/opencode/opencode.jsonc` file is not modified.

---

## 🧪 Testing with Docker

To ensure the installation scripts work correctly in a clean, isolated environment, you can use the included `Dockerfile`. The system automatically runs the full installation and validates that everything works.

**What is validated:**

- ✅ **Symlinks**: Checks if all dotfiles are correctly linked to the `$HOME` directory
- ✅ **Zsh loading**: Tests if the Zsh shell can load all configs without errors
- ✅ **Plugins installed**: Confirms that the `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins are present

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

For branch testing (before merging into `main`), use the same branch in both the URL and the `DOTFILES_REF` variable:

```bash
DOTFILES_REF=feature/your-branch bash -c "$(curl -fsSL https://raw.githubusercontent.com/paulofachini/.dotfiles/feature/your-branch/scripts/install.sh)"
```

This avoids ambiguity and ensures the installer fetches helper scripts from the same branch.

---

## 📂 Project Structure

```text
.dotfiles/
├── AGENTS.md                    → Repository-specific rules for AI agents.
├── global/
│   ├── AGENTS.md                → Personal preferences (linked to `~/AGENTS.md`).
│   └── .agents/skills/          → Global skills (linked to `~/.agents/skills/`).
├── git/
│   ├── .gitconfig               → Git settings (e.g., username, email, aliases).
│   └── .gitconfig.local.example → Template for local Git settings (not versioned).
├── os/
│   ├── linux/                   → Linux/WSL-specific configurations.
│   │   ├── .wslconfig_desktop   → WSL Desktop settings.
│   │   ├── .wslconfig_note      → WSL Notebook settings.
│   │   ├── Aptfile              → apt package manifest for Ubuntu/Debian.
│   │   └── symlinks.conf        → Symlinks for Linux/WSL.
│   ├── windows/                 → Windows-specific configurations (Git Bash).
│   │   └── symlinks.conf        → Symlinks for Windows.
│   └── macos/                   → macOS-specific configurations.
│       ├── Brewfile             → Homebrew package manifest, used by install.sh.
│       └── symlinks.conf        → Symlinks for macOS.
├── scripts/
│   ├── banner.sh                → Shows a custom welcome message.
│   ├── dotdoctor.sh             → Environment diagnostic (read-only).
│   ├── install.sh               → Main installation script (auto-detects OS).
│   ├── install-zsh-gitbash.sh   → Installs zsh via MSYS2 packages in Git Bash (Windows).
│   ├── messages.sh              → Helper messages displayed at the end of installation.
│   ├── restore.sh               → Script to restore and create symlinks in `$HOME`.
│   ├── select-theme.sh          → Script to select the Powerlevel10k theme.
│   ├── test.sh                  → Automated tests to validate installation.
│   ├── uninstall.sh             → Safe uninstall (removes symlinks, keeps local files).
│   └── utils.sh                 → Shared utility functions (detect_os, is_wsl, etc.).
├── zsh/
│   ├── .zshenv                  → Environment variables for every zsh invocation.
│   ├── .zshenv.local.example    → Template for local settings (not versioned).
│   ├── .zshrc.local.example     → Template for local interactive-shell settings.
│   ├── .p10k-clean.zsh          → Powerlevel10k theme (clean look).
│   ├── .p10k-darkest.zsh        → Powerlevel10k theme (dark look).
│   ├── .p10k-rainbow.zsh        → Powerlevel10k theme (colorful look).
│   ├── .zshrc                   → Entry point that loads all other modules.
│   ├── aliases.zsh              → Aliases for Git, Docker, Node/NPM.
│   ├── functions.zsh            → Custom functions (like `dotupdate`).
│   ├── languages.zsh            → Node/NVM, Python/pyenv, Go.
│   ├── path.zsh                 → Environment variables and PATH.
│   ├── plugins.zsh              → Oh My Zsh + external plugins.
│   ├── setup.zsh                → Powerlevel10k, history, and autocompletion settings.
│   └── theme.zsh                → Defines and loads the Powerlevel10k theme.
├── .dockerignore                → Files excluded from the Docker build context.
├── .gitattributes               → EOL/encoding rules applied to repository files.
├── .gitignore                   → Local files that are not versioned.
├── .editorconfig                → Code style config (2-space indent, LF, UTF-8).
├── .github/
│   └── workflows/ci.yml         → CI: lint (shellcheck), Bash/Zsh syntax, and installation in Linux/macOS/Windows matrix.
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

The pipeline (`.github/workflows/ci.yml`) runs on three platforms:
- **Linux** (`ubuntu-latest`): syntax + shellcheck + full Docker installation + tests
- **macOS** (`macos-latest`): syntax + shellcheck + native installation (Homebrew)
- **Windows** (`windows-latest`): Zsh installation via MSYS2 in Git Bash

---

## ©️ License

This repository is for personal use, but feel free to take inspiration from it.
It is licensed under the MIT license. See the [LICENSE](./LICENSE) file for more details.
