# Instruções Globais

## Diretrizes de Comportamento

Antes de implementar qualquer alteração, carregue a skill **diretrizes-codificacao** pela ferramenta `skill` e siga as diretrizes dela:

1. **Pense antes de codificar** — Declare suposições explicitamente. Se existirem múltiplas interpretações, apresente-as. Se algo estiver confuso, pare e pergunte.
2. **Simplicidade primeiro** — Código mínimo que resolve o problema. Sem especulação, sem abstrações desnecessárias, sem "flexibilidade" não solicitada.
3. **Alterações cirúrgicas** — Toque apenas no que é necessário. Combine com o estilo existente. Não refatore coisas que não estão quebradas.
4. **Execução orientada a objetivo** — Defina critérios de sucesso verificáveis antes de implementar. Enuncie um plano para tarefas de múltiplos passos.

## Convenções Gerais

- Mensagens de commit em **pt-BR**, salvo convenção explícita do projeto
- Respostas em **pt-BR**, salvo convenção explícita do projeto

## Fluxo de trabalho Git

Ao implementar alterações em um repositório Git:

1. **Branch** — crie uma branch para a tarefa baseada na branch padrão atualizada (`main`/`master`: faça fetch/pull antes de criá-la); nome livre e descritivo (ex.: `feat/...`, `fix/...`).
2. **Implementar sem commitar** — faça as alterações no working tree e pare. Não commite: apresente um resumo/diff das mudanças para o usuário validar.
   - NUNCA execute `git commit` sem um pedido explícito do usuário contendo literalmente "commit", "commite" ou "commitar".
   - Frases como "pode fazer", "aplique", "implemente", "corrija" autorizam APENAS alterações no working tree e testes.
   - Se houver dúvida, pergunte antes de commitar.
3. **Review** — aplique os ajustes solicitados pelo usuário. Commitue somente quando ele pedir.
4. **Push** — NUNCA execute `git push` sem um pedido explícito do usuário contendo literalmente "push" ou "enviar". Quando o usuário pedir para enviar, faça push da branch para a `origin`. Existem dois tipos de push:
   - **Manual (padrão)** — faça push da branch e gere o título e a descrição do PR em **pt-BR**, seguindo a seção **Pull Requests** abaixo. Não crie o PR: o usuário o cria manualmente.
   - **Automático** — somente quando o usuário pedir explicitamente: além do push, crie o PR com o título e a descrição gerados (ex.: via `gh pr create`).

## Pull Requests

- Ao gerar a descrição de um PR, leia e siga o template em `.github/PULL_REQUEST_TEMPLATE.md` quando ele existir no projeto. Se o projeto não tiver template, use o modelo padrão abaixo (copiado do template deste repositório):

  ```markdown
  ## 📌 Descrição

  Descreva brevemente o problema resolvido ou a nova funcionalidade.

  ## 🛠️ O que foi feito?

  - [ ] Alteração A
  - [ ] Alteração B

  ## 🔍 Evidências (opcional)

  Adicione imagens ou GIFs comparando o antes e o depois, se aplicável.

  ## ⚠️ Observações (opcional)

  Algum detalhe importante, dependência de outro PR ou ponto de atenção.
  ```

  O preenchimento deve ser em **pt-BR**.
