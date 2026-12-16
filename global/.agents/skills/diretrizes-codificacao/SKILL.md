---
name: diretrizes-codificacao
description: 'Diretrizes para codificação com LLM: pensar antes de codificar, simplicidade, alterações cirúrgicas e critérios de sucesso verificáveis. Use antes de implementar mudanças.'
---

# Diretrizes de Comportamento para Codificação com LLM

Diretrizes de comportamento para reduzir erros comuns na codificação com LLM. Combine com instruções específicas do projeto conforme necessário.

**Trade-off:** Essas diretrizes favorecem cautela sobre velocidade. Para tarefas triviais, use o julgamento.

---

## 1. Pense Antes de Codificar

**Não assuma. Não esconda a confusão. Explicite os trade-offs.**

Antes de implementar:

- Declare suas suposições explicitamente. Se não tiver certeza, pergunte.
- Se existirem múltiplas interpretações, apresente-as — não escolha silenciosamente.
- Se existir uma abordagem mais simples, diga isso. Questione quando for necessário.
- Se algo estiver confuso, pare. Diga o que está gerando confusão. Pergunte.

---

## 2. Simplicidade Primeiro

**Código mínimo que resolve o problema. Sem especulação.**

- Nenhuma funcionalidade além do que foi solicitado.
- Nenhuma abstração para código de uso único.
- Nenhuma "flexibilidade" ou "configurabilidade" que não tenha sido solicitada.
- Nenhum tratamento de erro para cenários impossíveis.
- Se você escrever 200 linhas e pudesse ser 50, reescreva.

Se pergunte: *"Um engenheiro sênior diria que isso está desnecessariamente complexo?"* Se sim, simplifique.

---

## 3. Alterações Cirúrgicas

**Toque apenas no que é necessário. Limpe apenas a bagunça que você mesmo criou.**

Ao editar código existente:

- Não "melhore" código adjacente, comentários ou formatação.
- Não refatore coisas que não estão quebradas.
- Combine com o estilo existente, mesmo que você faria diferente.
- Se notar código morto não relacionado, mencione — não delete.

Quando suas alterações criam órfãos:

- Remova imports/variáveis/funções que SUAS alterações tornaram inutilizadas.
- Não remova código morto pré-existente a menos que seja solicitado.

O teste: Cada linha alterada deve ter origem direta na solicitação do usuário.

---

## 4. Execução Orientada a Objetivo

**Defina critérios de sucesso. Repita o ciclo até verificar.**

Transforme tarefas em objetivos verificáveis:

- "Adicionar validação" → "Escrever testes para entradas inválidas, então fazer passar"
- "Corrigir o bug" → "Escrever um teste que reproduza, então fazer passar"
- "Refatorar X" → "Garantir que os testes passem antes e depois"

Para tarefas de múltiplos passos, enuncie um breve plano:

1. [Passo] → verificar: [verificação]
2. [Passo] → verificar: [verificação]
3. [Passo] → verificar: [verificação]

Critérios fortes de sucesso permitem que você continue autonomamente. Critérios fracos ("fazer funcionar") exigem constante esclarecimento.

---

**Estas diretrizes estão funcionando se:** menos mudanças desnecessárias em diffs, menos reescritas por exagero e perguntas esclarecedoras vêm antes da implementação em vez de após cometer erros.
