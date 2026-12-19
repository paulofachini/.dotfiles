# =====================================================================================
# 🎨 theme.zsh - Configuração de tema e aparência do terminal
#
# Tema Powerlevel10k para uma experiência visual rica:
# - Tema: powerlevel10k/powerlevel10k
# - Configuração personalizada em ~/.p10k.zsh
# - Suporte a ícones e cores avançadas
# - Prompt informativo e customizável
#
# Para personalizar: execute `p10k configure`
#
# Dependências: Powerlevel10k instalado
#
# Autor: Paulo Luiz Fachini <paulofachini@gmail.com>
# Data: Outubro 2025 | Atualizado: Dezembro 2026
# Versão: 1.2.0
# Licença: MIT
# =====================================================================================
ZSH_THEME="powerlevel10k/powerlevel10k"

# =====================================================================================
# 🌈 Powerlevel10k Configuration
# Para manter a personalização utilize o `p10k configure`
# =====================================================================================
if [[ -f "$HOME/.p10k.zsh" ]]; then
  source "$HOME/.p10k.zsh"
fi
