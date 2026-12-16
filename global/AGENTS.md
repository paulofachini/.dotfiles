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
