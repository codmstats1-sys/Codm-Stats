# CODM STATS — Regras de Continuidade para Assistentes

Estas regras acompanham o Documento Mestre (`docs/PROJECT_MASTER.md`) e devem ser consultadas em toda nova conversa de desenvolvimento.

## Fonte de verdade
- Código, assets e workflows: branch `flutter-migration` do repositório GitHub.
- Decisões e sequência do projeto: `docs/PROJECT_MASTER.md`, atualizado por commits.
- Referências visuais: imagens originais aprovadas e capturas fornecidas pelo usuário; não gerar substitutos sem autorização.

## Antes de começar qualquer etapa
1. Ler `docs/PROJECT_MASTER.md`.
2. Consultar a branch atual e os commits recentes.
3. Conferir os arquivos que serão alterados e os assets existentes.
4. Identificar a próxima pendência não concluída.
5. Não repetir trabalho já feito nem declarar conclusão sem evidência.

## Durante a execução
- Respeitar o comando GO como autorização para avançar à próxima etapa.
- Não pedir novamente dados já registrados no documento ou disponíveis nos arquivos.
- Não alterar regras, cálculos, nomenclaturas, idiomas ou identidade visual sem aprovação.
- Não fazer afirmações de que o APK foi gerado sem verificar a execução do GitHub Actions e seu artefato.
- Não confundir compilação com validação no aparelho.

## Ao concluir cada etapa
1. Rodar verificações adequadas.
2. Fazer commit das mudanças e atualizar o Documento Mestre.
3. Informar o link da execução e do APK, se houver.
4. Registrar o que falta e o próximo passo.
5. Manter um relatório claro e objetivo para o usuário.

## Continuidade entre conversas
Ao notar que a conversa está próxima do limite, atualizar o Documento Mestre com:
- estado confirmado;
- commits e IDs de workflows;
- arquivos e assets de referência;
- decisões novas;
- tarefas concluídas e pendentes;
- próximo passo exato.
Nunca depender apenas do histórico da conversa.


## GO 381 — Ajuste fino dos indicadores do Perfil
- Escopo: gap dos anéis 20 px; anéis do Perfil 3,5 px; anel da meta 3,0 px; preservar ícone orbital/pulsante ao lado de “ENTENDA CADA INDICADOR”.
- Avatares e OCR permanecem protegidos e não devem ser modificados.
- Exigir Analyze, testes, Build Release e Upload APK com sucesso na mesma execução; registrar validação visual separadamente.
