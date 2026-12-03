# CODM STATS — plano de migração Flutter

## Fonte oficial

- `index.html` é a referência visual e funcional oficial.
- Não alterar, substituir, mover ou excluir o HTML durante a migração.
- O aplicativo final será nativo em Flutter/Dart para Android, com possibilidade de iOS.
- Não considerar a estrutura inicial Flutter como produto pronto; cada módulo deve ser reconstruído e validado contra o HTML.

## Inventário confirmado no HTML

A navegação inferior contém cinco áreas, nesta ordem:

1. **Partidas** — leitura individual e em lote de capturas, formulário de dados da partida e histórico.
2. **Perfil** — identidade do jogador, indicadores circulares, KD, KD de Impacto, estatísticas resumidas e cartão competitivo/objetivo.
3. **Análise** — registros incompletos, índice de desempenho competitivo, participação no combate, destaques e alertas, desempenho por mapas e últimas partidas.
4. **Backups** — exportação, validação, importação e restauração de dados.
5. **Sobre** — informações e avisos expansíveis.

### Partidas e OCR

IDs de interface confirmados no HTML: `screenshot`, `shotPreview`, `analyzeButton`, `batchScreenshots`, `analyzeBatchButton`, `batchResults`, `saveBatchButton`, `map`, `score`, `kills`, `deaths`, `assists`, `accuracy`, `impact`, `outcome`, `matchDate`, `history`.

Requisitos funcionais já definidos para a migração:
- localizar o jogador destacado no placar, sem selecionar automaticamente MVP ou primeiro jogador;
- preencher os dados do jogador destacado;
- **preencher Mapa e Resultado automaticamente em todas as leituras**, sem exigir digitação manual quando a informação estiver visível no print;
- identificar Vitória/Derrota a partir do texto ou indicador de resultado do print; essas palavras não devem ser descartadas durante a leitura nem confundidas com valores numéricos;
- ler Impacto; não preencher Pontuação automaticamente;
- manter revisão manual antes de salvar;
- preservar registros individuais, lote e histórico.

### Perfil e análise

O HTML contém os indicadores de vitórias, KD normal e KD de Impacto, além dos cartões competitivos e do objetivo de KD. A análise contém os painéis de visão geral, participação, destaques/alertas, mapas e últimas partidas. A implementação Flutter deve reproduzir os cálculos e faixas já aprovados para o projeto, sem criar fórmulas substitutas.

### Dados e idioma

Chaves de armazenamento local identificadas no HTML incluem `matches`, `notas`, `idioma`, `perfilNome`, `perfilAvatar` e `premiumKdGoalTarget`, além de chaves de segurança/validação de backup. A migração deve planejar a importação dos dados existentes e a compatibilidade com backups antes de substituir qualquer armazenamento.

Os idiomas do produto são Português, Inglês e Espanhol.

## Identidade visual — valores globais finais

Valores extraídos da última camada global de tema do HTML (estilo `codm-tema-global-azul-referencia`):

| Token | Valor |
|---|---|
| Fundo | `#030A11` |
| Painel | `#071522` |
| Painel secundário | `#0B2030` |
| Borda | `#15506A` |
| Texto | `#EFFAFF` |
| Texto secundário | `#9BB8C8` |
| Destaque ciano | `#00DFFF` |
| Azul | `#00BCE9` |

Cores semânticas confirmadas nos cartões de desempenho por mapas:
- KD baixo: vermelho `#FF294F`;
- KD médio: amarelo `#FFD52A`;
- KD bom: verde `#00EF83`;
- sem dados: cinza-azulado `#64748B`.

As cores semânticas não substituem a paleta global. Não usar tema verde como cor geral, nem introduzir novas cores sem comprovação no HTML.

## Ordem de trabalho

1. Estrutura Flutter e tokens de tema.
2. Componentes compartilhados e navegação.
3. Perfil e cartões/indicadores.
4. Partidas, formulário e histórico.
5. OCR individual e em lote, com revisão.
6. Análise, cálculos e desempenho por mapas.
7. Backup, validação, importação e restauração.
8. Traduções PT/EN/ES, avatares e conteúdo Sobre.
9. Testes funcionais, visuais e de persistência.
10. Build Android; preparar compatibilidade iOS.

## Estado atual

- Estrutura Flutter inicial criada em `lib/`.
- Tema inicial centralizado em `lib/theme/codm_theme.dart`.
- Navegação inicial e teste de widget adicionados.
- Ainda não há equivalência funcional completa, OCR nativo, banco migrado ou APK validado.
