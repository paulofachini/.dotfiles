# =====================================================================================
# 🔨 Makefile - Targets de automação para desenvolvimento dos .dotfiles
#
# Atalhos para lint, testes e simulação de CI local.
# Usuário final usa os comandos dotfiles_* (install, update, doctor, uninstall, etc.).
# Este Makefile é para desenvolvimento ativo do repositório.
#
# Uso: make <target>
# Exemplos:
#   make lint      # Roda shellcheck em todos os scripts
#   make test      # Roda a suíte de testes no container
#   make install   # Instalação fresh no container
#   make ci        # Pipeline completo: lint + build + install + test
#   make clean     # Remove imagem Docker de teste e Brewfile.lock.json
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Dezembro 2026 | Atualizado: Dezembro 2026
# Versão: 1.0.0
# Licença: MIT
# =====================================================================================

SHELL := /bin/bash
DOTFILES_DIR := $(CURDIR)

.PHONY: help lint test install ci clean

# Target padrão: mostra ajuda
help:
	@echo "Targets de desenvolvimento (para mantenedores):"
	@echo "  lint      - Roda shellcheck em todos os scripts .sh"
	@echo "  test      - Executa a suíte de testes (./scripts/test.sh) no container"
	@echo "  install   - Instalação fresh no container Docker"
	@echo "  ci        - Pipeline completo: lint + docker build + install + test"
	@echo "  clean     - Remove imagem Docker de teste e Brewfile.lock.json"
	@echo ""
	@echo "Para uso diário, use os comandos dotfiles_* (dotfiles_update, dotfiles_help, etc.)"

# Lint com shellcheck (via Docker)
lint:
	@docker run --rm -v "$(DOTFILES_DIR):/mnt" -w /mnt koalaman/shellcheck:stable scripts/*.sh

# Testes completos (install + test no mesmo container, igual ao CI)
test:
	@docker build -q -t dotfiles-test $(DOTFILES_DIR)
	@docker run --rm dotfiles-test bash -c "chmod +x .dotfiles/scripts/*.sh && .dotfiles/scripts/install.sh && .dotfiles/scripts/test.sh"

# Instalação fresh no container (sem testes)
install:
	@docker build -q -t dotfiles-test $(DOTFILES_DIR)
	@docker run --rm dotfiles-test bash -c "chmod +x .dotfiles/scripts/*.sh && .dotfiles/scripts/install.sh"

# CI completo local: lint + build + install + test
ci: lint test

# Limpeza
clean:
	@docker rmi dotfiles-test 2>/dev/null || true
	@rm -f $(DOTFILES_DIR)/Brewfile.lock.json 2>/dev/null || true