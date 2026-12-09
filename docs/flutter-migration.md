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


## Especificação OCR nativa — conferida na implementação oficial HTML

A rotina de referência está em `parseTemplateReport` e usa coordenadas normalizadas sobre o relatório orientado em paisagem. A leitura não seleciona o primeiro nome nem o MVP: primeiro escolhe a linha visualmente destacada por amostragem de cor/luminosidade, depois lê as colunas dessa linha.

### Seleção da linha destacada

- Considerar cinco linhas de jogador.
- Início vertical relativo de cada linha: `0.337 + i * 0.102`, com `i = 0..4`.
- Altura de amostragem: `0.064 * H`.
- Para mapas comuns, amostrar a faixa horizontal entre `0.18 * W` e `0.48 * W`.
- Para Arsenal, amostrar entre `0.48 * W` e `0.49 * W` para evitar interferência do selo MVP/avatar.
- Calcular a luminosidade média de cada faixa; comparar o maior valor com a mediana e com o segundo maior.
- Rejeitar a seleção se contraste contra a mediana for menor que 8 ou diferença para a segunda linha for menor que 4. Não inventar jogador quando a seleção for ambígua.

### Regiões de leitura (relativas a W/H)

| Campo | x | y | largura | altura |
|---|---:|---:|---:|---:|
| Placar | 0.006W | 0.075H | 0.27W | 0.105H |
| Mapa | 0.008W | 0.175H | 0.36W | 0.075H |
| Nome | 0.095W | linha selecionada | 0.105W | 0.092H |
| Pontuação | 0.218W | linha selecionada | 0.075W | 0.092H |
| B/M/A | 0.293W | linha selecionada | 0.067W | 0.092H |
| Tempo/OBJ | 0.36W | linha selecionada | 0.058W | 0.092H |
| Impacto | 0.418W | linha selecionada | 0.055W | 0.092H |
| Precisão | 0.825W | 0.145H | 0.075W | 0.055H |

A referência lê B/M/A e Impacto da linha selecionada; Precisão é lida do indicador superior do relatório, não da linha do jogador. Pontuação e Tempo/OBJ são regiões identificadas, mas não devem ser preenchidas na ficha automaticamente. O nome serve para diagnóstico/identificação da linha, não para escolher MVP.

### Regras de leitura e segurança

- Fazer primeira leitura ampliada sem binarização; repetir com limiar apenas quando vazia/fraca.
- B/M/A deve ser uma tripla explícita separada por `/` ou `|`; aceitar somente valores até 200. Se ilegível, interromper a leitura em vez de preencher valores presumidos.
- Impacto deve ser lido isoladamente da coluna da linha destacada. Se ilegível, retornar vazio e sinalizar revisão, sem bloquear os demais campos.
- Precisão aceita de 0 a 100; tratar vírgula como ponto, reconhecer percentual e recuperar decimal perdido pelo OCR somente na regra documentada para três dígitos.
- Placar deve ser lido em região própria. Não inferir algarismos ausentes; releituras específicas de mapas/casos só podem substituir a leitura quando o par completo aparecer explicitamente.
- Resultado deve ser derivado da comparação dos dois números do placar quando possível, ou de etiqueta textual inequívoca de Vitória/Derrota.
- Normalizar `INCURSÃO` para `RAID` e `ESTANDE DE TIRO` para `FIRING RANGE`.
- Todos os campos preenchidos por OCR devem ficar sujeitos à revisão humana; marcar os ausentes/ambíguos. Nunca transformar falta de leitura em zero.

### Implementação Flutter atual versus referência

O serviço Flutter atual usa ML Kit e detecta mapa/resultado em texto, mas ainda não implementa a orientação do relatório, seleção visual da linha, regiões geométricas, extração de B/M/A, Precisão e Impacto, nem as regras de confiança/releitura acima. Portanto, o OCR nativo ainda não está equivalente ao HTML. Esta seção é a especificação de portabilidade, não uma declaração de implementação concluída.


## Regra obrigatória de seleção de equipe no OCR

- O jogador destacado sempre pertence ao **time azul**.
- O leitor deve restringir a busca de linhas e a extração de estatísticas exclusivamente à área/time azul.
- Nunca analisar, selecionar ou combinar estatísticas do time vermelho.
- Dentro do time azul, identificar a linha visualmente destacada do jogador; não assumir que é o MVP nem a primeira linha.
- Se não for possível distinguir com segurança a área azul ou a linha destacada dentro dela, não preencher estatísticas automaticamente e solicitar revisão manual.
- Esta regra tem prioridade sobre heurísticas genéricas de seleção de jogador e deve ser aplicada tanto na leitura individual quanto na leitura em lote.
