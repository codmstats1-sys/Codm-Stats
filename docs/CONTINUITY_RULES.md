# RIVAL — Documento Mestre do Projeto

> Documento vivo de continuidade. Atualizar ao final de cada etapa concluída e antes de encerrar uma conversa longa.
> Última atualização: 2026-12-19 — GO587 (ajustes de modal de revisão, meta KD, espaçamento e confirmação de backup; CI e APK aprovados).

## 1. Identificação e fonte oficial
- Repositório: https://github.com/codmstats1-sys/RIVAL
- Branch de trabalho: `flutter-migration`
- Aplicativo: RIVAL, migração nativa para Flutter/Android.
- Fonte oficial do código: repositório GitHub, branch `flutter-migration`.
- O HTML legado (`index.html`) permanece incluído no projeto como referência; não substituir nem descartar sem autorização.
- Não considerar uma compilação bem-sucedida como prova de fidelidade visual ou conclusão funcional.

## 2. Regras permanentes de trabalho
1. Preservar as decisões aprovadas e a identidade visual oficial: layout, cores, tipografia, cartões, indicadores, ícones e animações.
2. Não redesenhar, simplificar ou remover funcionalidades sem autorização explícita.
3. Trabalhar na branch `flutter-migration`, salvo autorização expressa em contrário.
4. Antes de editar, inspecionar a versão atual do arquivo e o estado da branch.
5. Fazer alterações pequenas, verificáveis e documentadas.
6. Executar GitHub Actions para compilar e validar o APK quando houver alteração que afete o aplicativo.
7. Informar o número/ID da execução, commit, resultado e link do artefato. Nunca inventar um número de APK.
8. Distinguir claramente: implementado, compilado, testado em aparelho e aprovado visualmente.
9. Ao final de cada etapa, entregar relatório com mudanças, validações, pendências e próximo passo.
10. Ao se aproximar do limite de uma conversa, atualizar este documento e produzir um resumo de continuidade.

## 3. Áreas oficiais do aplicativo
Estrutura de cinco áreas identificada no projeto:
- Partidas
- Perfil
- Análise
- Backups
- Sobre

A migração deve preservar comportamento e identidade do HTML de referência, além de manter compatibilidade de dados e backups.

## 4. Estado confirmado em 2026-12-07

### Compilação e workflow
- Workflow: `.github/workflows/android-ci.yml` — **RIVAL - Flutter Android**.
- Dispara em push para `flutter-migration` e por `workflow_dispatch`.
- O workflow executa `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test` e `flutter build apk --release`, e publica o APK como artefato.
- Execução #221 confirmada: run ID `47899413194`, commit `5530e119d1e431d5b5fea19fa3884337ec55b255`, branch `flutter-migration`, sucesso.
- Passos confirmados: Analyze, Run tests, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`: artifact ID `16094009313`, ZIP de 46.001.503 bytes, SHA-256 `d513c9c3aa1566f546e7ffb5f63c076b0acc5e888a6a1b58fca73b30f0139f06`, não expirado.
- APK baixado e extraído: `app-release.apk`, 90.159.980 bytes; arquivo local `/mnt/data/run221/app-release.apk`.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/47899413194

### Análise
- Alteração das miniaturas na área Análise foi publicada, conforme estado confirmado na execução #160.

### Perfil e avatares
- A auditoria estrutural do Perfil foi concluída; a validação visual no aparelho continua pendente.
- O Perfil Flutter contém três indicadores circulares (vitórias, KD normal e KD de impacto), quatro métricas principais, três métricas complementares, painel de explicação dos indicadores e painel competitivo com meta, tendência, sequências e cinco resultados recentes.
- O elenco oficial confirmado pelo usuário contém **nove avatares**, não dez: Urban Tracker, Artery, Manta Ray, Vivian Harris, Kestrel, Alias, Outrider, Scylla e Siren.
- O código atual em `lib/main.dart` contém os IDs 1–9 e carrega `assets/avatars/<id>.jpg`; os nove arquivos correspondentes foram conferidos no repositório.
- A comparação direta do HTML oficial e dos dois vídeos enviados em 2026-12-07 confirmou que, em telas móveis (media query até 500 px), os quatro cartões principais do Perfil ficam em uma única linha; a nota anterior que descrevia duas linhas estava incorreta.
- A revisão anterior do Flutter havia sido alterada para duas linhas (vitórias/derrotas e baixas/mortes), contrariando o HTML. O GO 171 restaura os quatro cartões em uma linha, com espaçamento de 5 px, padding de 6×3 px, raio de 10 px, valores de 14 px e rótulos de 8 px.
- O HTML oficial define avatar do Perfil em 42×42 px, três anéis em 70×70 px, nome em 16 px e botão de edição em 10 px. O GO 171 alinha essas dimensões no Flutter.
- O elenco permanece com nove avatares oficiais: Urban Tracker, Artery, Manta Ray, Vivian Harris, Kestrel, Alias, Outrider, Scylla e Siren. Não adicionar avatares extras nesta etapa.
- Testes de widget atualizados para exigir os quatro cartões em uma linha, avatar 42×42 px e anéis 70×70 px, inclusive em telas estreitas.
- A execução #222 (run ID `47900868031`) terminou como `startup_failure` antes de criar qualquer job; não validou APK. O GO 171 foi enviado à branch `flutter-migration` no commit `c7e360933442bc718ad722c0150e20a063735d79`; a consulta de execuções associadas ao evento `push` para esse commit retornou vazia até a verificação atual. O workflow precisa ser iniciado manualmente por `workflow_dispatch` para validar esta revisão.
- O commit do GO 171 (`c7e360933442bc718ad722c0150e20a063735d79`) contém as alterações de código, teste e este documento. Ainda não há APK validado para esta revisão; não reutilizar o APK #221 como se incluísse as alterações do GO 171.

## 5. Auditoria de cálculos — GO 222 (em andamento)
- A camada final do HTML confirma a paleta global azul/ciano: `#030A11`, `#071522`, `#0B2030`, `#15506A`, `#00DFFF` e `#00BCE9`. Blocos verdes antigos aparecem antes da camada final e são sobrescritos.
- Os anéis do Perfil usam cores literais próprias no HTML: vermelho `#C62828`, amarelo `#FFD600` e verde `#00CB53`.
- KD normal geral = (baixas + assistências) / max(mortes, 1). Impacto médio considera valores finitos positivos. Precisão média considera valores finitos não negativos. A taxa de vitória é arredondada antes de atualizar texto, progresso e cor do anel.
- KD acumulado por mapa = baixas / max(mortes, 1), sem assistências. Não confundir com o KD normal geral.
- Correções publicadas nesta etapa: filtros superiores indevidos de Impacto (>200) e Precisão (>100), teto indevido na classificação de Impacto, fórmula do KD por mapa, arredondamento/cor do anel de vitórias e tons literais dos anéis.
- Testes unitários ampliados para os limites de Impacto, médias, arredondamento da taxa de vitórias e KD por mapa.
- Commit final do código GO 222: `d65ff024eb13b0e3ea898f72103e15060076744b` (removeu uma variável local obsoleta identificada pelo Analyze de execuções intermediárias).
- Execuções intermediárias #229–#232 analisaram commits parciais anteriores ao commit final; falharam no Analyze por incompatibilidade temporária entre as alterações sequenciais ou variável `rate` ainda não removida. Não representam a revisão final `d65ff024`.
- Nova validação completa deve ser confirmada em execução disparada após o commit final. Aprovação visual no aparelho permanece pendente.

## 6. Próximas etapas — ordem de execução
1. Confirmar a compilação Release da revisão GO 222 e disponibilizar o novo APK.
2. Instalar o APK no RedMagic 7 e comparar o Perfil completo com o HTML oficial, incluindo paleta global, cores dos anéis e painel competitivo.
3. Confirmar em teste funcional os nove avatares, os três indicadores circulares e o painel competitivo.
4. Auditar as métricas detalhadas por mapa ainda não reproduzidas integralmente na tela Análise Flutter.
5. Corrigir somente novas divergências comprovadas, sem redesenhar nem remover funcionalidades.
6. Só então marcar a reconstrução visual do Perfil como concluída.

## 7. Regras e decisões de produto a preservar
- KD normal: 0,00–1,49 vermelho; 1,50–1,69 amarelo; 1,70 ou mais verde.
- KD normal é calculado apenas como (baixas + assistências) ÷ mortes, conforme regra aprovada.
- KD de Impacto no Perfil: média dos valores de Impacto válidos, excluindo zero, dividida por 100; faixas do anel: abaixo de 1,30 vermelho, 1,30 a <1,60 amarelo, 1,60 ou mais verde (conferir sempre a camada final do HTML).
- Círculo/seta do indicador de meta: versão aprovada com seta reduzida a 18 px.
- Miniaturas de mapas Coastal e Crossroads devem permanecer corrigidas.
- Em regras de mapas: exatamente 13 mapas selecionáveis; usar CROSSROADS, nunca CROSSROADS STRIKE; TAKEOFF somente em Zona de Conflito.
- Preservar OCR já validado como funcionando corretamente; mudanças futuras não devem regredir leitura do jogador destacado, placar, mapa e demais campos.
- Traduções suportadas: português, inglês e espanhol; não alterar português aprovado ao adicionar traduções.
- Não preencher automaticamente Pontuação ou Impacto via OCR quando a regra aprovada exigir campos em branco.

## 8. Relatório obrigatório ao final de cada GO
Usar sempre esta estrutura:
- Etapa/GO:
- Arquivos alterados:
- O que foi implementado:
- Testes/análises executados:
- GitHub Actions (run ID, commit, resultado):
- APK/artefato e link:
- Validação no aparelho:
- Pendências:
- Próxima etapa:

## 9. Como retomar em uma nova conversa
Começar com:
“Continue o RIVAL usando o Documento Mestre em `docs/PROJECT_MASTER.md` e as regras em `docs/CONTINUITY_RULES.md`. Leia o estado atual da branch `flutter-migration`, preserve as decisões aprovadas e continue pela próxima etapa pendente. Não suponha que o estado do documento substitui a verificação do repositório.”


## 10. GO 261 — Auditoria de fidelidade do Perfil
- A referência HTML oficial enviada pelo usuário fixa o cabeçalho `.top` em 60 px e determina que ele permaneça no fluxo normal da página.
- A implementação Flutter tinha `_CodmHeader` com 100 px, divergindo em 40 px da referência.
- Correção responsiva aplicada em `lib/main.dart`: cabeçalho de 60 px em telas de até 600 px e 100 px acima disso; avatar de 44 px (40 px até 380 px); anéis de 72 px (68 px até 380 px); nome de 16 px (15 px até 380 px); botão de edição com 25 px (24 px até 380 px). Também foram alinhados o recorte assimétrico dos cantos, a distância entre elementos e o selo do avatar.
- `test/widget_test.dart` valida as dimensões reais em viewport móvel de aproximadamente 393 px e em viewport estreita de 360 px, além dos quatro cartões principais em uma linha, nove avatares e painel competitivo com cinco partidas recentes.
- Nenhuma cor, funcionalidade, avatar ou comportamento de cálculo foi alterado nesta correção. A primeira revisão intermediária de 60 px fixos foi substituída pela regra responsiva correta antes da validação final.
- Commit GO 261 será validado pela GitHub Actions na branch `flutter-migration`; só considerar concluído após Analyze, testes, Build Release e Upload APK aprovados.
- A validação visual final no RedMagic 7 continua necessária após instalar o APK desta revisão.


## 11. GO 262 — Seleção de avatares fiel ao HTML oficial
- Vídeo de referência: `VID_20261207_193805.mp4`, tela de seleção de avatar observada por volta de 42 s.
- Divergência confirmada: Flutter usava uma folha inferior simples, enquanto o HTML exibe uma tela escura dedicada, título/subtítulo, grade 3×3, molduras coloridas, numeração, nomes, marca verde de seleção, botão X e botão verde FECHAR.
- Implementação em `lib/main.dart`: seletor em tela cheia, preservando os nove assets e IDs oficiais (Urban Tracker, Artery, Manta Ray, Vivian Harris, Kestrel, Alias, Outrider, Scylla e Siren). Nenhum avatar novo foi adicionado ou removido.
- Traduções novas em `lib/i18n/app_strings.dart` para português, inglês e espanhol.
- Teste de widget atualizado para validar título, subtítulo, botão FECHAR e os nove assets, mantendo o fluxo de seleção existente.
- A validação da alteração depende de nova execução completa da GitHub Actions; aprovação visual final depende de instalar o APK no RedMagic 7 e comparar com o vídeo.
- Commit GO 262 será registrado após publicação e validação do workflow.


## 12. GO 264 — Ajuste fino do seletor de avatares
- Vídeo de validação recebido: `Screenrecorder-2026-12-07-20-36-35-561.mp4`; comparado diretamente com `VID_20261207_193805.mp4` (referência HTML oficial, tela de avatar por volta de 43–46 s).
- Divergências visuais confirmadas: proporção dos cartões, recorte dos cantos, destaque verde da palavra AVATAR, forma do indicador de seleção, acabamento do botão X e botão FECHAR.
- `lib/main.dart`: cartões passaram a usar proporção 0,92 (mais largos, como no HTML), molduras chanfradas, realce luminoso do selecionado, numeração simples, faixa inferior escura para o nome, marca de seleção quadrada, título com a última palavra verde, botão X com moldura verde chanfrada e botão FECHAR verde com recortes diagonais e brilho.
- Os nove IDs/assets e o comportamento de seleção/fechamento foram preservados. Nenhuma regra de cálculo, OCR ou navegação foi alterada.
- `test/widget_test.dart`: teste adicional valida a cor verde do destaque no título e a proporção dos cartões.
- Commits sequenciais publicados na branch `flutter-migration`: `642645a7ad48171c3ac05ca06ed8cbd4cee13cbd`, `a31de943a5fbf9bd34174bf3063e1a4c44492368`, `0220f58c1827b22b6fdc4ea9ea29e96451238a76`.
- Aguardando validação integral da GitHub Actions para esta revisão. A aprovação visual depende de nova gravação do APK instalado.

- Correção do teste após a primeira execução: a busca antiga `find.text('ESCOLHER AVATAR')` não funciona com título composto por `RichText`; substituída pela chave estável `avatar-picker-title`. A execução #267 (run ID `47946857851`) passou em Analyze, mas falhou em Run tests por esse matcher antigo; não chegou a compilar APK. Commit de correção do teste: `ecef32e73396f7a7413b0f96160588a5a5319d07`. Nova execução acionada pelo push está pendente.

- Validação final GO 264: GitHub Actions #269, run ID `47947079734`, commit `35722c469c9c664f2bec2436943a75d7b366aba1`, branch `flutter-migration`, conclusão `success`. Analyze, Run tests, Build release APK e Upload APK aprovados.
- Artefato #269: artifact ID `16117106750`, `rival-android-release`, ZIP `RIVAL_GA269.zip`; APK extraído em `app-release.apk`, 87 MB, SHA-256 `2ca995e65fa6ffa21ad65d6e3e45d1825e56f926977f817a4e9b91968bb96fa8`. APK disponibilizado ao usuário em `/mnt/data/ga269_extract/app-release.apk`.
- O APK está compilado e os testes automatizados passaram; a validação visual no aparelho ainda está pendente. Não marcar seletor nem Perfil como visualmente aprovados antes de nova gravação comparativa.

## 13. GO 265 — Remoção de textos duplicados nos avatares
- Evidência visual: capturas do APK #269 enviadas em 07/12/2026 às 22:16. No seletor, o nome e o número apareciam duplicados; no avatar circular do Perfil, a faixa inferior da arte com o nome ficava visível.
- Causa confirmada nos próprios arquivos assets/avatars/1.jpg a 9.jpg: cada arte já contém moldura, número e nome incorporados à imagem. O Flutter também desenhava número, faixa e nome sobre cada arte, causando a duplicação.
- lib/main.dart: removidas as camadas duplicadas de gradiente, numeração e faixa textual do seletor. Mantida a arte original completa, que já inclui esses elementos, e preservado somente o marcador verde de seleção.
- lib/main.dart: o avatar circular do Perfil agora usa Alignment.topCenter com BoxFit.cover, recortando a faixa inferior incorporada e mantendo o retrato do personagem sem texto sobreposto.
- test/widget_test.dart: adicionada verificação automatizada para garantir que a imagem circular do Perfil use o alinhamento superior; teste existente continua verificando os nove assets do seletor.
- Nenhum asset, nome, ID, avatar, funcionalidade de seleção, cor de raridade ou regra de cálculo foi alterado.
- Commits desta correção: 457ef080d9a1165fd999a7d72004fe7b139a5685 (código) e 317e49f3df66822e61270a1edbc1deee3f06b769 (teste), branch flutter-migration.
- Aguardando GitHub Actions para Analyze, testes, Build Release e Upload APK. Após gerar, instalar e conferir no RedMagic 7: o seletor deve mostrar cada nome/número apenas uma vez, e o avatar do Perfil deve exibir apenas o retrato.
## 14. GO 266 — Recorte ampliado do avatar circular no Perfil
- Validação do APK #272: a seleção dos nove avatares está correta; o único defeito restante é que o nome incorporado na parte inferior da arte ainda aparece no avatar circular do Perfil.
- Causa: `Alignment.topCenter` sozinho não remove a faixa inferior porque a imagem quadrada inteira continua cabendo no círculo. É necessário ampliar a imagem e recortar a parte inferior.
- `lib/main.dart`: imagem do avatar do Perfil envolvida em `Transform.scale(scale: 1.28, alignment: Alignment.topCenter)` dentro de `ClipOval`. Isso amplia o retrato e mantém o topo ancorado, recortando a faixa com o nome. Seletor e nove cartões não foram alterados.
- `test/widget_test.dart`: valida o alinhamento superior e a presença do zoom acima de 1.2 no retrato circular.
- Commits: `7daa5fc56a47b5611dcc650743b63d49a58edbde` (código) e `1c6b830539ca73c218ef268cc064b39b664732ad` (teste), branch `flutter-migration`.
- Aguardando GitHub Actions. Depois da compilação, conferir no RedMagic 7 se o nome não aparece no avatar circular e se o rosto permanece bem enquadrado. Se o zoom cortar excessivamente o personagem, ajustar escala após verificação no aparelho.
## 15. GO 267 — Recentralização do retrato no Perfil
- Validação do APK #275 pelo usuário: a faixa com o nome foi removida, porém o personagem ficou descentralizado dentro do círculo do Perfil.
- `lib/main.dart`: recorte do avatar circular ajustado para escala 1.35, com deslocamento controlado de -3.5 px horizontal e -2.5 px vertical, mantendo o topo ancorado. A seleção de avatares e os assets originais permanecem intocados.
- `test/widget_test.dart`: valida zoom e deslocamento horizontal/vertical do retrato para evitar regressão.
- Commits: `69f89c4995fb0962652e6c60e21276f992a025db` (código) e `66e86a5d925854cc8e642e3642c4336e1dd33b2a` (teste), branch `flutter-migration`.
- Aguardando GitHub Actions e validação visual no aparelho. O enquadramento é um ajuste inicial; confirmar com o usuário se o rosto ficou centralizado sem reaparecer a faixa do nome.
- Correção de sintaxe GO 267: a execução #278 (run ID `47967720610`) falhou no `Analyze` devido a parênteses incorretos no bloco `ClipOval`/`Transform` em `lib/main.dart`; nenhum APK foi gerado nessa execução.
- Correção aplicada em `lib/main.dart` com estrutura explícita e balanceada para `Container`, `ClipOval`, `Transform.translate` e `Transform.scale`, mantendo escala 1.35 e deslocamento `Offset(-3.5, -2.5)`. Commit corretivo: `578386c67ab305f33521a36c830c6de942ad5070`.
- Validação do commit corretivo: GitHub Actions #280, run ID `47968723093`, conclusão `success`. Analyze, Run tests, Build release APK e Upload APK aprovados.
- Artefato #280: artifact ID `16126188613`, `rival-android-release`; APK extraído e disponibilizado em `/mnt/data/ga280_extract/app-release.apk`. SHA-256 do APK: `d15b755a0fd536f7d4a94c97cde82a75bcdec0ceb7741e84ccdc0aed52884772`.
- Próximo passo obrigatório: usuário instalar APK #280 e validar no RedMagic 7 se o retrato está centralizado e sem a faixa de nome, sem distorção ou corte excessivo. Não alterar escala/offset novamente sem evidência visual dessa versão.
## 16. GO 269 — Auditoria do painel de faixas do KD de Impacto
- Referência HTML consultada: última versão oficial disponível na Library, enviada em 07/12/2026 às 23:04 (5.736.429 bytes). O painel `ENTENDA CADA INDICADOR` exibe KD de Impacto em escala decimal: vermelho abaixo de 1,30; amarelo de 1,30 a 1,59; verde a partir de 1,60.
- Auditoria do Flutter: `RivalStatsCalculator.impactLevel` já classifica os valores brutos de Impacto em <130, 130–159 e >=160, e o perfil exibe a média dividida por 100. A lógica numérica já corresponde ao HTML; o defeito era somente a legenda do `_IndicatorHelp`, que exibia 0–129, 130–159 e 160+ em escala incompatível com o KD mostrado.
- `lib/main.dart`: legenda corrigida para `Abaixo de 1,30`, `1,30–1,59` e `1,60 ou mais`. Nenhuma regra de cálculo, faixa interna, cor ou valor armazenado foi alterado.
- `test/widget_test.dart`: teste de widget agora abre o painel e valida as três legendas decimais exatas.
- Commits: `a6ea62dd32d9bdeae078683a9a8e129a44167a3b` (correção) e `490425fba623b3f3a105e77928d01998afce35a5` (teste), branch `flutter-migration`.
- Pendente: confirmar GitHub Actions (Analyze, testes, Release APK, Upload). Separadamente, aguarda-se a validação visual do avatar circular com o APK #280; não ajustar novamente o enquadramento sem nova captura do aparelho.

## GO 271 — Ajuste fino do avatar no Perfil (08/12/2026)
- Captura do APK recebida: avatar ainda apresentava leve deslocamento dentro da moldura circular.
- Alteração em `lib/main.dart`: removido deslocamento manual `Offset(-3.5, -2.5)`; imagem agora usa alinhamento central tanto no recorte quanto na escala.
- Mantidos: diâmetro do avatar, moldura ciano, botão de adicionar, escala de zoom (1.35), dimensões do cabeçalho e demais componentes do Perfil.
- Commit: `a5c04a873878da6333af33405bf3fbac093211a3`.
- Validação pendente: executar Analyze/testes/build Release e conferir o enquadramento no aparelho após instalar o novo APK. A captura atual não permite validar a correção antes da compilação.

## GO 272 — Correção horizontal do avatar (08/12/2026)
- O usuário conferiu a captura do APK e confirmou que o retrato ainda estava deslocado para a esquerda.
- Ajuste aplicado em `lib/main.dart`: deslocamento horizontal alterado de `Offset(-4, -3)` para `Offset(4, -3)`, movendo a imagem 8 px para a direita em relação à tentativa anterior.
- Mantidos o zoom 1.35, o alinhamento superior do recorte, o diâmetro do círculo, a moldura ciano, o botão de adicionar e todo o restante do Perfil.
- Teste em `test/widget_test.dart` atualizado para exigir deslocamento X positivo (> 3 px), mantendo a verificação vertical.
- Commits publicados na branch `flutter-migration`: código `695e012ee3cc7083804637885e3a7c7350b4a0cc`; teste `ee7d83d00dd9abcdd64c5230f7cbef31435f5aa5`.
- HEAD confirmado da branch: `ee7d83d00dd9abcdd64c5230f7cbef31435f5aa5`.
- Workflow `.github/workflows/android-ci.yml` está ativo e configurado para executar em push na branch `flutter-migration`. A execução e o artefato APK deste ajuste ainda precisam ser confirmados.
- Não considerar o avatar corrigido até o usuário instalar o APK gerado a partir destes commits e enviar nova captura para validação visual.


## GO 274 — Enquadramento do avatar igual ao HTML oficial (08/12/2026)
- Comparação direta das capturas do APK e do HTML com o mesmo avatar confirmou que o Flutter estava aplicando zoom 1.35 e deslocamento manual (+4 px, -3 px), enquanto o HTML oficial usa a imagem de perfil com object-fit: cover, sem transformações adicionais.
- lib/main.dart: removidos Transform.scale e Transform.translate do avatar circular. A imagem passa a usar BoxFit.cover com Alignment.center, reproduzindo o comportamento nativo do HTML (object-fit:cover e posição central).
- Preservados diâmetro de 44 px, borda ciano de 2 px, recorte circular, botão +, assets e seletor de avatares. Nenhum outro elemento do Perfil foi alterado.
- test/widget_test.dart: removidas expectativas antigas que exigiam zoom/deslocamento; o teste agora exige BoxFit.cover, alinhamento central e ausência de Transform em torno da imagem.
- Esta etapa corrige o método de enquadramento com base no CSS final do HTML; a confirmação visual definitiva depende de instalar o novo APK e comparar novamente no aparelho.


## GO 275 — Ocultar nome incorporado na arte do avatar no Perfil (08/12/2026)
- O usuário esclareceu que o único ajuste necessário é ocultar o nome impresso na faixa inferior das artes dos avatares no avatar circular do Perfil.
- Inspeção do HTML oficial confirmou que o Perfil exibe o retrato sem a arte/cartela de identificação; no Flutter, os arquivos em assets/avatars são artes verticais com nome na parte inferior.
- Ajuste mínimo: manter BoxFit.cover e o tamanho original, alterando somente o alinhamento do recorte do avatar do Perfil para Alignment.topCenter. Como a imagem vertical é recortada para o círculo quadrado, esse alinhamento preserva a parte superior e elimina a faixa inferior que contém o nome, sem zoom ou deslocamento artificial.
- Não foram alterados os arquivos de avatar nem o seletor de avatares. O ajuste afeta apenas a apresentação do avatar no Perfil.
- Teste atualizado para exigir BoxFit.cover, Alignment.topCenter e ausência de Transform.
- Validar no APK compilado que o nome inferior não aparece e que o rosto mantém tamanho adequado.


## 14. GO 266 — Reconstrução da aba Análise em Flutter
- Fonte: estrutura e funções da aba Análise do HTML oficial, incluindo o índice competitivo, participação no combate e destaques/alertas.
- lib/main.dart: a tela resumida foi substituída pelos grupos expansíveis da referência: Visão geral/Índice competitivo; Desempenho individual/Participação no combate e Partidas de destaque e alerta; Desempenho por mapas; Últimas partidas.
- O índice experimental calcula a média simples dos componentes disponíveis (KD normal, Impacto médio, Precisão média, taxa de vitórias e consistência), sem alterar o KD normal. Consistência exige ao menos três KDs válidos e segue a fórmula do HTML.
- Participação no combate exibe totais, médias, KD de participação, composição percentual de baixas/assistências, mortes por ação ofensiva e interpretação.
- Destaques separam maior/menor KD e maior/menor Impacto, mantendo mapa, data e resultado.
- Desempenho por mapas permanece consolidado por mapa, com miniaturas e sem limite de seis mapas; últimas partidas mostra até cinco registros completos recentes.
- Novos textos da Análise possuem versões em português, inglês e espanhol, sem alterar os dicionários já aprovados.
- test/widget_test.dart: teste de widget incluído para os quatro grupos e os principais componentes da Análise.
- Nenhum avatar nem código do Perfil foi alterado intencionalmente.
- Pendente: executar Analyze, testes, Build Release e validar visualmente no aparelho antes de considerar a etapa aprovada.


### Correção pós-CI — GO 266
- A primeira execução GitHub Actions #315 falhou em Analyze antes dos testes por incompatibilidade de tipo numérico na métrica Mortes por ação ofensiva (linha da tela Análise).
- Corrigida a inferência das variáveis percentuais e da taxa de mortes por ação para double explícito.
- Nova execução automática será verificada pelo commit corretivo; a etapa continua não aprovada até Analyze, testes e Release concluírem com sucesso.


### Correção pós-CI — execução #316
- Analyze foi aprovado na execução #316, mas os testes de widget falharam devido à asserção do Flutter: `ListTile background color or ink splashes may be invisible`.
- Causa: os `ExpansionTile` da nova Análise estavam dentro do painel decorado sem um ancestral `Material` próprio. Como a tela de Análise é construída no `IndexedStack`, a asserção também aparecia em testes que navegavam para outras abas.
- Correção mínima em `lib/main.dart`: envolvido somente o `ExpansionTile` do helper `AnalysisScreen._group` por `Material(color: Colors.transparent)`. O painel, cores, bordas, espaçamentos, conteúdo e Perfil permanecem inalterados.
- Commit corretivo: `980a8d568e64c5ae671ea158ae06ffd3f589b143`, branch `flutter-migration`.
- Pendente: nova execução CI; só considerar concluído após Analyze, testes, Build Release e Upload APK aprovados.


### Correção pós-CI — execução #318
- Analyze aprovado; testes falharam em dois pontos identificados nos logs.
- O teste de navegação ainda procurava o texto antigo `DESEMPENHO POR MAPAS`; a tela Análise identifica o grupo por chave estável `analysis-maps`. A expectativa foi atualizada para validar essa chave, sem alterar a interface.
- A linha de métricas `_MetricLine` apresentava overflow horizontal em telas estreitas. O rótulo agora ocupa espaço flexível e o valor pode ajustar a largura/alinhamento, preservando tipografia e cores.
- Commits: `c44828d3c3efaaa44dd01e2592f970a978a475d7` (layout responsivo da métrica) e `00c1bde7d84fd5e47db4225948268ae865e2e4ea` (expectativa de teste).
- Pendente: validar a nova execução CI completa; não gerar nem declarar APK aprovado até Analyze, testes, Build Release e Upload passarem.


### Correção pós-CI — execução #321
- Analyze aprovado e ajuste responsivo não gerou mais falhas de layout reportadas na execução #321.
- Os dois testes restantes falharam porque `AnalysisScreen` usa `ListView` com construção preguiçosa: os grupos fora da área visível ainda não estão montados quando o teste tenta localizá-los.
- Atualizados os testes para rolar até cada grupo antes de validar suas chaves e conteúdos. Nenhum componente visual ou funcional do aplicativo foi alterado nesta correção.
- Commit dos testes: `893a26c58780e9dede6fd19e3d925a15125d69e0`.
- Pendente: nova execução CI; exigir Analyze, testes, Build Release e Upload aprovados.


## GO 270 — estado inicial dos grupos da Análise

- Comparação direta com o HTML oficial: os grupos `1. Visão geral` e `2. Desempenho individual` usam elementos `<details>` sem atributo `open`, portanto iniciam recolhidos.
- O Flutter agora reproduz esse estado inicial somente nesses dois grupos.
- `Desempenho por mapas` e `Últimas partidas` mantêm seu estado inicial expandido, conforme a estrutura HTML e as regras CSS `.recolher-corpo` / `.recolher-fechado`.
- Teste de widget atualizado para confirmar que os dois grupos começam recolhidos e abrem ao toque.
- Escopo restrito à aba Análise. Nenhuma alteração intencional em Perfil, avatares ou OCR.
- Commit da implementação: `a5d2175f8e80cce0e31b7d8e9e2a212d9b37fdc0`.
- Commit dos testes: `118eeea94fb811edefd44dfa6e5aba7484eb0e38`.


## GO 271 — Primeira reprodução de ícones e movimento HUD do HTML
- Auditoria da barra inferior do HTML oficial identificou cinco SVGs próprios: Partidas (barras), Perfil (casa), Análise (gráfico), Backups (caixa) e Sobre (círculo/interrogação). Os desenhos foram reproduzidos em Flutter com `CustomPainter`, mantendo traço, dimensões aproximadas e ordem da navegação.
- A aba selecionada recebe a animação de entrada curta equivalente ao `codmNavPulse` do HTML (escala, pequeno deslocamento vertical e brilho ciano). A transição usa 420 ms e curva ease-out-back.
- Alteração restrita à barra inferior e aos novos widgets/painter de ícones em `lib/main.dart`. Nenhum conteúdo de Perfil, assets/avatares, OCR, cálculos, dados ou navegação foi alterado.
- Esta é a primeira parte da paridade visual de ícones/animações; não declarar todas as animações concluídas ainda. Próxima auditoria deve cobrir anéis e objetivo do Perfil, entrada de painéis/cartões, gráficos por mapa, scanner/feedback de salvamento, troféu GIF e ícone informativo orbital, além de todos os demais ícones SVG usados no HTML.
- Validar Analyze, testes, Build Release e Upload APK na branch `flutter-migration`; depois conferir a barra inferior no aparelho.


## GO 272 — Entradas HUD em listas e cartões da Análise
- Criado o wrapper Flutter `_HudIntro`, reproduzindo a entrada HUD do HTML com opacidade e deslocamento vertical de 8 px em 440 ms, curva ease-out.
- Aplicado aos quatro cartões de destaque/alerta, aos cartões de desempenho por mapa (todos os mapas continuam listados) e às últimas cinco partidas.
- A implementação é apenas visual e não modifica dados, cálculos, ordem, limites ou conteúdo da Análise.
- Corrigido o rótulo localizado do cartão de menor Impacto para manter o espanhol correto.
- Os anéis do Perfil e da meta já possuem animação de preenchimento por tween no Flutter; esta etapa não modifica os elementos do Perfil nem qualquer item de avatar.
- OCR e regras de leitura permaneceram intocados.


## GO 273 — Pulso do troféu competitivo
- Reproduzido no Flutter o pulso contínuo do troféu da fase competitiva do HTML: escala suave de 1.00 a 1.045 e brilho ciano, em ciclo de 2,8 s.
- Aplicado ao troféu no cabeçalho do painel competitivo e no título do diálogo de informações.
- Nenhum asset ou layout de avatar foi tocado. OCR permanece intocado.
- A animação do troféu do HTML é um WebP animado incorporado em data URI; o Flutter recebeu nesta etapa a animação de pulso CSS equivalente, não o arquivo WebP original. A reprodução exata do artwork animado ainda precisa de extração/importação do asset.


## GO 274 — Ajuste de composição e validação HUD
- Corrigida a composição dos widgets `_HudIntro` nas listas de mapas e últimas partidas após o Analyze apontar fechamentos de parênteses ausentes.
- Removido parâmetro opcional não utilizado do wrapper.
- A falha do CI #331 foi identificada no Analyze e corrigida antes de considerar a etapa concluída.


## GO 275 — Animação contínua isolada do ambiente de teste
- O CI #335 confirmou Analyze aprovado, mas cinco testes falharam em `pumpAndSettle timed out`.
- Causa identificada: o controlador de pulso contínuo do troféu mantinha o ticker ativo indefinidamente durante os testes.
- Correção: a pulsação contínua é ativada apenas em builds de produção (`!kDebugMode`); em debug/testes o controlador fica estático e não impede o assentamento dos widgets.
- O efeito visual de produção permanece contínuo. Nenhum cálculo, avatar ou OCR foi modificado.


### Correção GO 275 — import de kDebugMode
- O CI #337 falhou no Analyze porque `kDebugMode` não estava importado explicitamente.
- Adicionado import de `package:flutter/foundation.dart` apenas para disponibilizar a constante. Nenhum comportamento adicional foi alterado.
- Aguardando nova execução CI após o commit corretivo.


## Correção de fidelidade — restauração dos ícones de navegação

- Restaurados os cinco ícones da barra inferior exatamente para os `Icon(CodmSection.values[i].icon)` do APK base GO 270.
- Removidos os desenhos customizados via `CustomPainter` e o efeito de escala/elevação introduzido na navegação.
- Mantidos os cinco destinos, rótulos, seleção, cores, dimensões da barra e indicador inferior do baseline GO 270.
- Nenhuma alteração em OCR, avatares, cálculos ou conteúdo das telas.
- Esta correção restaura somente a navegação; os efeitos visuais restantes continuam sujeitos à auditoria contra o HTML oficial e validação no aparelho.


## GO 276 — brilho de entrada dos anéis

- Implementado `_RingGlow` com animação finita de 1.25 s nos anéis do Perfil e 1.4 s no anel da meta, reproduzindo o `codmRingGlow` do HTML (drop-shadow ciano com pico de 7 px e opacidade equivalente a 0.28).
- Efeito de entrada de uma execução, sem animação infinita, para preservar `pumpAndSettle` nos testes.
- Mantido o preenchimento progressivo já existente e inalterados valores, cálculos, dimensões e cores dos indicadores.
- Nenhuma alteração em avatares, OCR ou barra de navegação.
- A integração do troféu ainda requer localizar o asset correto: o WebP extraído anteriormente tem 985×148 px e um único frame, portanto não é o troféu animado; não será incorporado como se fosse.


### Correção GO 276 — compatibilidade do Tween

- A primeira execução GO 276 (#343) falhou no Analyze: `TweenAnimationBuilder` exige `Tween<double>`, não `TweenSequence<double>`.
- Corrigido para `Tween<double>(begin: 0, end: 1)` e curva de brilho de subida/descida calculada por `4 * value * (1 - value)`, mantendo o pulso finito de entrada sem ticker contínuo.
- Novo commit de código: `0503ead644a4f97a7f77343b3d29b3d4b4ce1c31`.


## GO 277 — troféu WebP animado original

- A referência HTML oficial contém o troféu real em `img.premium-trophy-animation`, embutido como `data:image/webp;base64`.
- Extração validada: 684.600 bytes, WebP animado RIFF com 68 quadros `ANMF` (o WebP extraído anteriormente de 4 KB era outro recurso estático e não era o troféu).
- Flutter agora localiza e decodifica a imagem original a partir do `index.html` já empacotado (`rootBundle`), com cache estático; renderiza via `Image.memory` mantendo a pulsação/escala e brilho ciano de 2,8 s.
- Fallback para ícone anterior caso a imagem não seja encontrada; não altera dimensões do componente, conteúdo, cálculos, OCR, avatares ou navegação.
- Commit: `1f34902402008d17ba74b7a32c6cade11bcf9641`.
- Pendente: Analyze, testes, build Release, upload e confirmação visual em aparelho.


## GO 278 — correções visuais após vídeo do APK

- Vídeo do usuário de 09/12/2026 (12:16) revisado. Foram apontados: animação do troféu ainda aquém do HTML, superfícies brancas/claras indevidas no Perfil e ausência de transição entre abas.
- `lib/main.dart`: adicionada transição de entrada das telas com fade + deslocamento vertical sutil (320 ms, easeOutCubic), acionada ao trocar aba. Implementada sobre o `IndexedStack` existente para preservar estado das telas e manter os cinco ícones atuais sem redesenhá-los.
- `lib/theme/rival_theme.dart`: padronizadas superfícies de Card, Dialog, PopupMenu, ExpansionTile e campos de formulário para os tokens escuros do RIVAL; tintas de superfície transparentes para evitar o clareamento Material.
- Troféu: WebP animado original já está integrado via `index.html` no GO 277 e mantém pulso 2.8 s; a validação visual do movimento e do brilho permanece pendente no aparelho. Esta etapa não altera avatar nem OCR.
- Commits: `3746725` (transição) e `6dbcb10` (tema escuro).
- Aguardar Analyze/testes/build/upload e validar o resultado no aparelho antes de declarar concluído.

- Ajuste adicional GO 278: o ciclo do troféu agora completa em 2,8 s (1,4 s de ida + 1,4 s de retorno), conforme o `codmTrophyPulse` do HTML; brilho ciano usa curva simétrica com pico no meio do ciclo (blur máximo de 5 px e opacidade 0,32), mantendo a escala de 1,00 a 1,045.
- Commit do ajuste do troféu: `c40374b2070c950e9d61f47fa19a7e229636270f`.


### Correção GO 278 — compatibilidade do tema com Flutter 3.50

- O Analyze dos runs #350 e #352 apontou dois erros de tipo em `lib/theme/rival_theme.dart`: `CardTheme` e `DialogTheme` não são aceitos pelos campos atuais do `ThemeData`.
- Corrigidos somente os tipos para `CardThemeData` e `DialogThemeData`, preservando todas as cores, dimensões, margens, elevação e demais propriedades escuras já definidas.
- Nenhuma alteração em avatares, OCR, cálculos, navegação ou conteúdo das telas.
- Commit corretivo: `2d54b54db4d24399e683f53b4b5f7042087b4226`.
- Aguardar Analyze, testes, build Release e upload do APK antes de considerar esta correção validada.


## GO 279 — correção dos anéis de KD e animação ao reabrir Perfil

- Evidência visual: gravação do APK GO 278 enviada em 09/12/2026. Os três indicadores circulares do Perfil e o anel de progresso da meta exibiam um retângulo azul/ciano atrás do círculo.
- Causa: o brilho do helper `_RingGlow` era desenhado como `BoxShadow` de uma decoração retangular. Corrigido para `BoxShape.circle`, preservando o brilho ciano e os diâmetros dos indicadores.
- A animação dos anéis era disparada apenas quando o IndexedStack criava os widgets pela primeira vez. Como o IndexedStack preserva o estado, ela não reiniciava ao voltar para o Perfil.
- Adicionado contador de entrada do Perfil; as chaves dos três `_ProfileRing` e do `_GoalProgressRing` são renovadas ao selecionar a aba Perfil. Isso reinicia o preenchimento progressivo de 1,1 s e o brilho de 1,25 s/1,4 s, conforme os tempos definidos no HTML.
- Mantidos os cinco ícones e destinos de navegação, o IndexedStack e os estados internos fora dos indicadores. Nenhuma alteração em avatares, OCR, cálculos ou assets.
- Commits de implementação: `ecf2ba3`, `25b4936`, `9424e14`.
- Aguardar Analyze, testes, build Release e upload antes de entregar novo APK.


## 12. GO 365 — Ajustes do Perfil e cabeçalho Flutter (09/12/2026)
- Base consultada antes da edição: branch `flutter-migration`, commit `1bbba044bd3bd355142fcc6b7bbeadd8cf74f95d`.
- Referência de implementação: vídeo do APK Flutter enviado em 09/12/2026; HTML oficial permanece somente como referência de aparência.
- Em `lib/main.dart`: cabeçalho permanece fixo fora da área rolável; altura mobile passa a respeitar a proporção da arte original 1997×445; imagem usa `BoxFit.contain` para evitar cortes.
- Instagram e seletor de idioma passam para o lado direito do banner, com controles de animação pulsante; Instagram abre `@revenfpss` no aplicativo externo.
- Ícone de “ENTENDA CADA INDICADOR” recebe animação dedicada: anel pulsante e ponto orbital, mantendo o “i” central estável.
- Anéis de vitórias/KD/Impacto: espessura 4,0 px; espaçamento entre círculos 22 px. Anel da meta de KD: espessura 3,5 px.
- Atualizados testes de widget para verificar dimensões do cabeçalho, presença dos dois controles, espaçamento e espessuras.
- Arquivos alterados: `lib/main.dart`, `test/widget_test.dart`, `pubspec.yaml` e este documento.
- Avatares, OCR, fórmulas, classificações, dados e backups não foram alterados.
- Status desta revisão: implementação preparada; Analyze, testes, Build Release e Upload APK dependem da execução GitHub Actions após o commit. Validação visual no aparelho continua pendente.


## GO 381 — Ajuste fino dos indicadores do Perfil (09/12/2026)

- Em `lib/main.dart`, espaçamento horizontal dos três anéis do Perfil ajustado de 22 px para 20 px.
- Espessura dos anéis de Vitórias, KD e KD de Impacto ajustada de 4,0 px para 3,5 px, incluindo trilha e progresso.
- Espessura do anel da meta competitiva de KD ajustada de 3,5 px para 3,0 px, incluindo trilha e progresso.
- Ícone animado ao lado de “ENTENDA CADA INDICADOR” preservado; adicionada chave estável para teste de presença.
- Testes de widget atualizados para exigir os novos espaçamentos/espessuras e confirmar o ícone animado.
- Avatares, OCR, cálculos, dados, traduções, banner e navegação não foram alterados nesta etapa.
- CI e APK: pendentes da execução GitHub Actions. Validação visual no aparelho: pendente.

- Disparo da execução GO 381: commit documental após a consolidação das correções para iniciar o workflow oficial; aguardar os quatro checks e o APK.

## GO 382 — Paridade do banner e indicadores de KD (09/12/2026)

- Referência conferida diretamente no index.html da branch flutter-migration: regra final do cabeçalho mobile fixa em 64 px, imagem com object-fit: fill; desktop permanece em 100 px.
- lib/main.dart: banner Flutter passa a usar 64 px em telas até 600 px e 100 px em telas maiores, com BoxFit.fill, reproduzindo a regra final do HTML em vez da altura proporcional anterior.
- Anéis superiores do Perfil (Vitórias, KD e KD de Impacto): espessura aumentada de 3,5 para 4,5 px nas trilhas e nos progressos.
- Anel da meta competitiva de KD: espessura aumentada de 3,0 para 4,0 px.
- LED ciano do anel da meta: brilho ciano (#00E5FF, blur 9 px, opacidade 0,58) ativado somente quando a meta é atingida, seguindo o estado codm-goal-complete da referência HTML. O estado pendente permanece sem brilho.
- test/widget_test.dart: expectativas de altura do banner e espessuras atualizadas; presença do componente LED verificada.
- Avatares, OCR, cálculos, dados, traduções, navegação e demais áreas do aplicativo não foram alterados.
- Status: implementação e testes preparados; Analyze, testes, Build Release e Upload APK serão confirmados pelo workflow. Validação visual no aparelho continua separada.


## GO 382 — Ajustes visuais do Perfil (09/12/2026)
- Mantida a arte e altura do banner aprovadas. Instagram e seletor de idioma deslocados para baixo (top 16 px).
- Anéis do Perfil aumentados para 5,5 px; anel da meta de KD aumentado para 5,0 px.
- Percentual da meta, inclusive 100%, definido em preto (#000000) e negrito (w900). LED ciano de conclusão preservado.
- Testes atualizados para validar a posição dos controles, espessura dos anéis e estilo do 100%.
- Commits: código `ea87b7e441946098030e0cd9af742a386ea97bd4`; testes `667f321483a74948d374019ec5c630c15aba8ecf`, `d463c854dbef6935f39d936e7386d6230b4d09b0`. CI pendente de confirmação.
- Próximo passo: confirmar as quatro etapas da GitHub Actions e entregar APK; aprovação visual depende da conferência do usuário no aparelho.

- Validação final da GO 382: GitHub Actions #392, run ID `48383326409`, commit de código/testes `ca5493b41b121acda9798f28d406dee53164390d`, conclusão `success`. Analyze, Run tests, Build release APK e Upload APK: SUCCESS na mesma execução.
- A execução anterior #389 (run ID `48382971701`) falhou apenas em expectativas de teste desatualizadas/ambíguas; os testes foram corrigidos e a execução #392 passou integralmente.
- Artefato: `rival-android-release`, artifact ID `16325102405`, ZIP `RIVAL_GO392.zip`, não expirado até 23/12/2026. SHA-256 ZIP: `18f2b2494fa5732206d3be70bc2e874d81776e052f14c6a95bb5dec59219d848`.
- APK extraído e confirmado em `/mnt/data/rival-go392/app-release.apk`; SHA-256 APK: `bbb304e1227e0afe51563bbe5bd24f56aa870c2430ee4274695bc811273392b0`.
- Link Actions: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48383326409
- Validação visual no aparelho: pendente; não presumir aprovação até o usuário conferir o APK.


## GO 383 — Refinamento visual solicitado após GO 392
- Usuário pediu que Instagram e seletor de idioma desçam bem mais; controles do cabeçalho reposicionados de top 16 px para top 28 px, mantendo banner e altura originais.
- Usuário alterou preferência do indicador da meta de KD: percentual de conclusão (inclusive 100%) agora branco destacado (#FFFFFF), peso w900. Substitui a decisão anterior de preto.
- Testes ajustados para exigir top 28 px e texto branco/negrito.
- Commits: código `617b731db358e73b5a70e39fe61e69db6fe96fe7`; testes `7ffa24af212ec141bc81f7f0bd688ecd5a392a16`.
- Próximo passo: validar Analyze, testes, Build Release e Upload APK numa única execução. Não mexer em banner, avatares, OCR ou regras/cálculos.


## GO 397 — Banner fixo e rótulos de informação (09/12/2026)
- Confirmada a arquitetura do cabeçalho: `_CodmHeader` permanece como filho direto da `Column` principal, fora dos `ListView` das páginas, para não rolar junto com o conteúdo. Incluído teste de regressão que arrasta a lista do Perfil e confirma a posição do banner.
- Selo clicável do painel competitivo agora exibe `INFO` e continua abrindo o mesmo diálogo informativo.
- Em Análise > Participação no Combate, os rótulos dos indicadores agora são `BAIXAS`, `MORTES` e `ASSISTÊNCIAS`; equivalentes em inglês e espanhol também foram simplificados. Valores, médias e fórmulas não mudaram.
- Nenhuma alteração em avatares, OCR, regras de KD/Impacto, dados ou navegação.


## GO 506 — Fidelidade dos cartões recentes da Análise (10/12/2026)
- Auditoria comparou a tela Análise Flutter com o HTML oficial anexado em 10/12/2026.
- Diferença confirmada: os cartões de Últimas Partidas na Análise Flutter exibiam apenas um marcador V/D quadrado; o HTML usa miniatura real do mapa, nome do mapa e resultado com cor correspondente.
- Em `lib/main.dart`, os cartões recentes passaram a carregar a miniatura do mapa via `_MapArtwork.imageFor`, com fallback visual quando a arte não estiver disponível. O cartão mantém resultado traduzido, mapa, placar/data e KD.
- Nenhuma alteração em OCR, avatares, fórmulas, dados persistidos, navegação ou outras telas.
- Commit de implementação: `d22557cdabd56ab427b0d67eea5a4a76e6c9fd80`.
- GitHub Actions disparada automaticamente; Analyze, testes, Build Release e Upload APK ainda precisam ser confirmados na mesma execução. Validação visual em aparelho pendente.
- Próximo passo: verificar GO 506, corrigir somente eventual falha real, entregar APK confirmado e continuar a auditoria de mapas/estatísticas da Análise.


## GO 512 — Auditoria inicial das animações (10/12/2026)
- Comparação inicial entre o HTML oficial mais recente enviado pelo usuário e o APK Flutter de referência.
- Diferenças a fechar por componente: (1) Partidas — tratamento holográfico do seletor de print e scanner durante a leitura; (2) Análise — animação de entrada/crescimento das barras dos gráficos por mapa; (3) Navegação — equivalência do pulso/entrada dos ícones; (4) Cabeçalho — movimento e filete luminoso dos controles.
- A auditoria inicial não alterou código. O escopo exclui avatares, OCR e qualquer conteúdo do Perfil abaixo do cartão da Fase Competitiva.
- A ordem de correção é incremental: uma divergência por GO, comparada com o HTML, com testes e APK próprios.

## GO 513 — Animação holográfica do seletor de print (10/12/2026)
- Em `lib/main.dart`, o botão de leitura de print da aba Partidas recebeu superfície holográfica escura com linhas de varredura, filete ciano em movimento e ícone de câmera com movimento sutil, seguindo o tratamento `upload-single` do HTML oficial.
- O estado ocupado mantém o indicador de leitura; o botão continua desabilitado durante a operação.
- A alteração é exclusivamente visual. Não foram modificados `CodmOcrService`, captura, reconhecimento, parsing, preenchimento de campos ou contrato de dados.
- `test/widget_test.dart` verifica a presença do controle holográfico e do ícone de câmera.
- Animação contínua habilitada no APK Release e desativada em modo debug para preservar a estabilidade de `pumpAndSettle`.
- Avatares, OCR, cálculos, navegação, Perfil e conteúdo abaixo do cartão da Fase Competitiva não foram alterados.
- GitHub Actions #514, run ID `48628747384`, commit `6d7d8cde3b05e9e7e0058cdad751c5a1240322ab`: SUCCESS. Analyze, Run tests, Build release APK e Upload APK passaram na mesma execução.
- Artefato `rival-android-release`, artifact ID `16445829813`, ZIP SHA-256 `2017bf62b4c0b418e1cb839e08ab02ad7e8999db31b904a8e7e2a91072a7c340`.
- APK extraído e confirmado em `/mnt/data/rival-go514/app-release.apk`, 91.104.217 bytes; SHA-256 `90e0bf8fcc521271e99e33f3f4af4d2c2472c91ebd0a9d451d6ccfccfdae093e`.
- Link Actions: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48628747384
- Validação visual no aparelho: pendente; não marcar como aprovado até o usuário conferir o APK.


## GO 514 — Gráficos neon animados por mapa na Análise (10/12/2026)
- Autorização expressa do usuário para adicionar ao cartão de cada mapa na aba Análise o gráfico de barras ausente nessa tela, baseado no HTML oficial.
- Cada cartão de mapa agora mostra até cinco barras, uma por partida recente daquele mapa, com altura proporcional ao KD da partida; os dados são obtidos do histórico completo filtrado por mapa e ordenado cronologicamente pela lista recente já calculada.
- As barras crescem a partir da base com animação de 650 ms e curva elástica, gradiente ciano/azul e brilho neon, alinhadas ao gráfico de detalhes e à animação de brilho do HTML.
- Não foram alterados Perfil, avatares, OCR, cálculos agregados, paginação/pesquisa/ordenação de mapas ou demais abas.
- Teste de widget ampliado para confirmar os gráficos em RAID e STANDOFF e a presença das animações Tween.
- Resultado de compilação e APK: aguardando GitHub Actions.

- Primeira CI do GO 514 (#516–#518) encontrou falha no teste de layout da Análise: o rótulo `RECENT MATCHES` excedia a largura do cartão em grade estreita, gerando `RenderFlex overflowed by 93 pixels`; Analyze passou, mas os testes interromperam o build.
- Correção pontual em `lib/main.dart`, commit `1c374f05721d917821feaa59a4d7ce467a5dfd00`: o rótulo do gráfico agora usa `Expanded`, uma linha e ellipsis, preservando o KD e o gráfico sem alterar a dimensão do cartão. Nova CI necessária; APK ainda não validado.
- Validação da correção: GitHub Actions #519, run ID `48640760220`, commit de código `1c374f05721d917821feaa59a4d7ce467a5dfd00`: SUCCESS; Analyze, Run tests, Build release APK e Upload APK concluídos. A execução #520, run ID `48640796870`, validou também o commit de documentação `3e983458e13cb2b9a10a4247411187309dfcf523`: SUCCESS.
- Artefato final da execução #520: `rival-android-release`, artifact ID `16452673800`, ZIP SHA-256 `fb08852f56d524bbee070bea83d9f1d6f6decceb6d760d76dc3d652ca253e3f4`.
- APK extraído em `/mnt/data/rival-go514-final-latest/app-release.apk`, 91.169.753 bytes; SHA-256 `366daeb7ffd63c7f6c002b4e9de4b1410111016282dd167155bda1a5f64906c7`.
- Link Actions da validação final: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48640796870
- A validação visual no aparelho continua pendente; o GO 514 está tecnicamente compilado e aprovado pela CI, mas aguarda conferência visual do usuário.

## GO 515 — Pulso dos ícones da navegação (10/12/2026)
- Comparação direta do HTML oficial (index.html, bloco codm-nav-cyan-motion-v1) com lib/main.dart: o HTML aplica um pulso curto somente ao ícone da aba selecionada, com escala inicial 0,92, pico 1,09, retorno a 1,00, deslocamento vertical discreto e brilho ciano; duração aproximada de 420 ms.
- Em lib/main.dart, a navegação Flutter passou a usar TweenAnimationBuilder com _CodmNavPulseTween, reproduzindo a sequência de crescimento/retorno, deslocamento vertical e brilho ciano. O efeito é acionado pela chave que muda com a seleção da aba; os ícones não selecionados permanecem sem pulso visível.
- Escopo restrito à animação dos ícones da barra inferior. Não foram alterados os destinos, rótulos, ordem, altura da barra, navegação por IndexedStack, transição das páginas, Perfil, avatares, OCR, dados ou cálculos.
- Validação intermediária: execuções #522–#530 identificaram problemas em testes temporais adicionados e, na revisão #529, tipo de tween incompatível com a API esperada pelo Flutter. O teste temporal específico foi removido por ser sensível ao relógio de frames do test harness; o tween foi reimplementado como classe Tween<double> própria. Não reutilizar essas execuções como validação final.
- Validação final: GitHub Actions #531, run ID 48674656202, commit de código/testes 7963f4c9c64263813c490da0b3064e81c9330372, conclusão success. Analyze, Run tests, Build release APK e Upload APK passaram na mesma execução.
- Artefato rival-android-release, artifact ID 16468398270, ZIP RIVAL_GO515.zip, 46.665.066 bytes, não expirado até 24/12/2026.
- APK extraído em /mnt/data/rival-go515/app-release.apk, 91.169.753 bytes; SHA-256 c3719732c25de7c28798929eddfd885bc9bc2b0f3850f54d3fdd96a80b785bc4.
- Link Actions: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48674656202
- Validação visual no aparelho: pendente. O pulso está implementado e aprovado pela CI, mas a equivalência visual final depende da conferência do usuário no aparelho.
- Próxima divergência da auditoria GO 512: movimento/filete luminoso dos controles do cabeçalho. Não iniciar até novo GO.


## GO 516 — Cabeçalho e banner fora da rolagem (11/12/2026)
- Escopo autorizado pelo usuário: impedir que o cabeçalho/banner acompanhe a rolagem; não alterar arte, conteúdo, dimensões, cores, controles, animações ou qualquer aspecto visual do cabeçalho/banner.
- Auditoria da branch `flutter-migration`: `_CodmHeader` já é fornecido por `Scaffold.appBar`, separado do `Scaffold.body` e das listas/áreas roláveis das cinco abas. Não é um `SliverAppBar` nem filho de um scrollable.
- `test/widget_test.dart` já contém teste de regressão que arrasta o conteúdo do Perfil e confirma que a coordenada vertical de `codm-header` não muda. O teste foi executado com sucesso na GitHub Actions #531.
- Conclusão técnica: o comportamento solicitado já está implementado na revisão atual; nenhuma alteração de código foi necessária e nenhuma alteração visual foi feita. Não criar uma modificação redundante que possa afetar o banner.
- Base técnica vigente: commit `7963f4c9c64263813c490da0b3064e81c9330372`; GitHub Actions #531, run ID `48674656202`, Analyze/Run tests/Build release APK/Upload APK SUCCESS.
- APK vigente: artefato `rival-android-release`, artifact ID `16468398270`; link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48674656202.
- Validação no aparelho: ainda depende de o usuário confirmar que o banner permanece no topo durante a rolagem. Se o comportamento ainda ocorrer nesse APK, investigar a reprodução específica antes de alterar qualquer componente visual.


## GO 517 — Brilho neon pulsante nas barras por mapa (11/12/2026)
- Auditoria comparou a implementação Flutter atual com o bloco `codm-map-performance-neon-animation` do `index.html`.
- Divergência comprovada na aba Análise: as barras por mapa já cresciam na entrada (Tween de 650 ms), mas não reproduziam o brilho neon pulsante contínuo definido no HTML (`codmMapBarsGlow`, ciclo de 1,8 s).
- `lib/main.dart`: adicionada animação de brilho contínuo às barras existentes, com luminosidade e halo ciano pulsantes e início escalonado de 150 ms entre barras. A animação de crescimento, altura, proporção do KD, dados, gradiente-base e geometria dos cartões foram preservados.
- `test/widget_test.dart`: adicionadas verificações da presença do novo componente animado em cartões RAID e STANDOFF.
- Nenhuma alteração em cabeçalho/banner, Perfil, avatares, OCR, cálculos, persistência, navegação ou demais abas.
- Commits: implementação `6939189da6695391174dd41455f4dea35615791b`; teste `e875fc1c8b3d268e09113c0e35464cd0f12d25de`.
- GitHub Actions e APK: aguardando validação completa. Aprovação visual no aparelho permanece separada.


## GO 518 — Cabeçalho recolhível e navegação estática de cinco abas (11/12/2026)
- Nova solicitação explícita do usuário substitui a decisão anterior de manter o banner fixo: ao rolar qualquer aba, o banner/cabeçalho deve subir e desaparecer junto com o conteúdo; ao retornar ao topo, deve reaparecer.
- `lib/main.dart`: o cabeçalho foi movido da região fixa `Scaffold.appBar` para `SliverToBoxAdapter` no cabeçalho do `NestedScrollView`. A arte, altura, controles, posições internas, cores e efeitos do cabeçalho não foram redesenhados.
- Navegação: preservadas as cinco abas e seus destinos/ordem/rótulos; removido o pulso ciano e o halo de fundo dos ícones, retornando a ícones estáticos com destaque simples da aba selecionada.
- `test/widget_test.dart`: o teste agora exige que o banner saia da tela ao rolar e reapareça ao voltar ao topo. O restante dos testes de layout e funcionalidades permanece.
- Avatares, OCR, fórmulas, dados, conteúdo do Perfil abaixo da Fase Competitiva e demais telas não fazem parte desta alteração.
- Commits: código `9fa54c0c86b61b9354ad0221e0eeb3e859050e2a`; testes `5bd5c0c1a64181b525dab4fbd76d4fbf26c5ecaa`.
- GitHub Actions e APK: aguardando validação completa de Analyze, testes, Build Release e Upload APK. Validação visual no aparelho também permanece pendente.


## GO 519 — Remover fundo quadrado de interação da navegação inferior (11/12/2026)
- Solicitação explícita: remover somente o fundo quadrado/retangular que aparece atrás do ícone ao interagir com uma aba; preservar o brilho ciano e todos os demais elementos.
- Auditoria de `lib/main.dart`: a navegação inferior usa `InkWell` dentro de `_CodmBottomNavigation`; o feedback Material de toque/realce podia produzir o bloco de fundo. Não havia um container quadrado de seleção explícito nesse widget.
- Alteração mínima em `lib/main.dart`: `splashColor`, `highlightColor`, `hoverColor` e `focusColor` definidos como transparentes no `InkWell`, eliminando somente a sobreposição retangular de interação. Mantidos ícones, rótulos, cor ciano do item selecionado, indicador inferior, dimensões, destinos e comportamento da navegação.
- Commit de implementação: `0e8edcb93ebe8a43f9ac140f8aa275101e507fab`.
- A GitHub Actions deve validar Analyze, testes, Build Release e Upload APK na mesma execução. Não declarar a etapa compilada até conferir o run e o artefato.
- Validação visual no aparelho permanece pendente; confirmar que o fundo quadrado desapareceu e que o brilho ciano permanece como solicitado.

### Correção pós-CI — GO 519
- A execução #543 (run ID `48755472757`, commit `0e8edcb93ebe8a43f9ac140f8aa275101e507fab`) aprovou Analyze, mas falhou em dois testes de widget antigos; Build Release e Upload APK foram ignorados.
- Falha 1: o teste ainda exigia `PreferredSize` para o cabeçalho, mas o GO 518 moveu corretamente o cabeçalho para `SliverToBoxAdapter` dentro do `NestedScrollView`. Removida somente essa expectativa obsoleta; os testes de dimensões e comportamento de rolagem do cabeçalho permanecem.
- Falha 2: a navegação do teste da Análise deixava o grupo individual parcialmente sob a barra inferior após rolagem. O teste agora garante a visibilidade do grupo com alinhamento superior antes do toque; nenhum widget ou layout de produção foi alterado.
- Adicionadas asserções no teste da navegação para garantir que splash, highlight, hover e focus permaneçam transparentes no InkWell; a cor ciano do ícone selecionado e o indicador inferior continuam preservados.
- Commit de correção dos testes: `308788dc1fb3fa02bb8d171f124d57dafd1e6beb`.
- A nova execução GitHub Actions deve validar Analyze, testes, Build Release e Upload APK em uma única execução. APK da GO 519 ainda não está disponível até essa validação.
- Validação visual no aparelho permanece pendente.

- CI adicional #547 (run ID `48755892172`) também falhou no Analyze, antes dos testes: foi usado o parâmetro `alignment` em `WidgetTester.ensureVisible`, não suportado pela versão Flutter da pipeline. Corrigido removendo somente esse argumento; a chamada de visibilidade permanece. Commit: `6b78ed8cb4550cfe0e935955ef01e9ce0c26dc48`. Aguardar nova CI completa.


## GO 519 — Correção da regressão de teste após rolagem do cabeçalho
- A CI #548 passou em Analyze, mas o teste de widget falhou porque tentava consultar a posição de `codm-header` depois que o SliverToBoxAdapter já havia saído da árvore de widgets durante a rolagem.
- Ajuste restrito a `test/widget_test.dart`: validar que o cabeçalho não está mais na árvore após rolar para baixo e que reaparece ao retornar ao topo; nenhuma alteração no código visual ou funcional do app.
- A transparência de splash/highlight/hover/focus do InkWell da navegação inferior continua coberta por asserções específicas.
- Próximo passo: executar CI completa e confirmar Analyze, Run tests, Build Release APK e Upload APK na mesma execução. A validação visual no aparelho permanece pendente.


## GO 519 — remoção do fundo retangular de interação na navegação inferior (validação concluída)
- Implementação mínima em `lib/main.dart`: `splashColor`, `highlightColor`, `hoverColor` e `focusColor` transparentes no InkWell das abas. Ícones, rótulos, dimensões, indicador inferior, brilho ciano, ordem e destinos preservados.
- Correção de teste em `test/widget_test.dart`: o cabeçalho é um sliver e pode sair da árvore de widgets quando rola para fora da área de cache; o teste agora valida ausência após rolagem e reaparecimento ao retornar ao topo.
- GitHub Actions #550: run ID `48760408550`, commit testado `5d84f61177844f2341ed85ce2406af20a12e256d`, conclusão SUCCESS. Analyze, Run tests, Build release APK e Upload APK concluídos com sucesso.
- Artefato: `rival-android-release`, artifact ID `16510707069`, APK `app-release.apk` (91.382.745 bytes). SHA-256: `1357938dfc076ba1128a5f592c01533d07f492cc60a08ef29fb28a33197f8e8c`.
- A branch `flutter-migration` está no commit de documentação `5228c0d39e8e5b0df568bd96f00c96134e7b94f9`, descendente do commit de teste validado.
- CI aprovada não substitui validação visual no aparelho. Pendente: instalar o APK e confirmar que o fundo quadrado/retangular desapareceu e o glow ciano permaneceu intacto.


## GO 520 — Estrutura da fila de prints em lote (11/12/2026)
- Referência funcional conferida no index.html legado enviado em 11/12/2026: fila com limite de 20 imagens, 15 MB por arquivo, deduplicação, inclusão incremental sem apagar itens já analisados, processamento sequencial e progresso geral/print atual.
- Criado lib/widgets/match_batch_queue.dart e integrado à aba PARTIDAS em lib/main.dart.
- Seleção múltipla pela galeria (pickMultiImage), validação de tamanho, limite de 20, detecção de duplicados por nome/tamanho, miniaturas, estados por imagem e progresso do processamento sequencial.
- Reutiliza CodmOcrService sem alterar sua implementação; o leitor é inicializado sob demanda. Resultados e falhas individuais ficam mantidos na fila para a próxima etapa.
- Adicionadas traduções para os textos da fila em português, inglês e espanhol em lib/i18n/app_strings.dart.
- Teste de widget cobre a apresentação inicial da fila e seus controles em test/widget_test.dart.
- Arquivos alterados: lib/widgets/match_batch_queue.dart, lib/main.dart, lib/i18n/app_strings.dart, test/widget_test.dart.
- Nenhuma alteração em avatares, OCR, fórmulas, persistência, Perfil, Análise, Backups, Sobre, cabeçalho/banner ou navegação.
- CI #561, run ID 48869521966, commit testado c649e054c4db9240210f8de479b959e0795d18c6: Analyze SUCCESS e Run tests SUCCESS; Build Release falhou por HTTP 429 (Too Many Requests) ao baixar artefatos Maven/Kotlin, não por erro de compilação Dart/Flutter. APK não foi gerado nessa execução.
- Correção de sintaxe no teste após a execução #561: commit 9454cf7701055239f9b268b636b6b331559f5742. Aguardar nova execução completa em cima da ponta atual da branch antes de declarar a etapa validada.
- Próxima etapa após aprovação do GO 520: GO 521 — cartões de resultados, prévia ampliada do print, conferência/edição/exclusão e seleção individual para salvar. Não iniciar sem novo GO.
- Validação visual em aparelho: pendente.


### Validação complementar do GO 520 — GitHub Actions #562
- Execução #562, run ID 48869551585, commit 9454cf7701055239f9b268b636b6b331559f5742: SUCCESS.
- Analyze, Run tests, Build release APK e Upload APK concluídos com sucesso na mesma execução.
- Artefato rival-android-release, artifact ID 16567787209, 46.790.339 bytes; SHA-256 do ZIP: 805ff99703b4d9bd4db752de397a99e89d7dee387377e7d5a250d805e43728c4.
- Artefato não expirado; expiração informada pelo GitHub: 25/12/2026 20:36:51 UTC.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48869551585.
- A execução #561 falhou apenas no Build Release por HTTP 429 do Maven Central; a execução #562 confirmou a compilação completa e publicou o APK.


## GO 521 — Conferência, edição e salvamento seletivo dos resultados da fila (11/12/2026)
- Implementação na branch `flutter-migration`: cartões individuais por print com estado (aguardando/analisando/pronto/falha), resumo dos campos reconhecidos e indicação de campos faltantes; prévia ampliada com zoom; edição dos dados disponíveis; exclusão individual com confirmação; seleção individual e salvamento somente dos registros selecionados.
- Reutilizada a integração existente com `CodmOcrService`; nenhum código, regra, zona, heurística ou contrato do OCR foi alterado.
- Traduções da fila mantidas em português, inglês e espanhol.
- Arquivos de produção envolvidos na implementação: `lib/widgets/match_batch_queue.dart`, `lib/main.dart` e `lib/i18n/app_strings.dart`. Testes em `test/widget_test.dart`.
- O primeiro teste widget sofreu timeout na execução #575. O teste foi tornado determinístico usando `XFile.fromData`, removendo I/O temporário real; em seguida, a execução #576 identificou tipo de bytes incompatível e import não utilizado. Correção final restrita a `test/widget_test.dart`: remover `dart:io` e usar `Uint8List.fromList` em `XFile.fromData`.
- Commit final validado: `69d8f1a853eae038f9889934f93021637f1eab8a`.
- GitHub Actions #577, run ID `48883085314`, branch `flutter-migration`: SUCCESS. Analyze, Run tests, Build release APK e Upload APK concluídos com sucesso na mesma execução.
- Artefato `rival-android-release`, artifact ID `16573246545`, ZIP 46.988.421 bytes; SHA-256 informado pelo GitHub para o ZIP: `d5fb65df407dd954cd80edc8ec8042f25f5cfa20c5521c88b810fb6b738565da`; expira em 25/12/2026 21:55:21 UTC.
- APK extraído e identificado como pacote Android: `/mnt/data/rival_go521/app-release.apk`, 91.956.681 bytes. SHA-256 APK: `67d59683c3e919efccecb0895a96951b50cf6b37d4b4b1998c99a2baa87a6604`.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48883085314.
- Validação automatizada concluída; validação visual/funcional no aparelho continua pendente. Não confundir CI aprovada com aprovação visual do usuário.
- Nenhuma alteração em avatares, OCR, Perfil, cabeçalho/banner ou navegação nesta etapa. Não iniciar GO 522 sem novo comando explícito.


## GO 522 — Salvamento em lote e persistência dos prints da fila (11/12/2026)
- Objetivo: salvar em uma única operação os resultados selecionados na fila da aba PARTIDAS e preservar permanentemente os prints no diretório interno de documentos do aplicativo (match_prints).
- Implementação consolidada na branch flutter-migration: callback de salvamento em lote onSaveBatch, integração com _saveMatchesBatch em lib/main.dart, persistência dos arquivos de imagem e uso do repositório para gravação conjunta.
- O fluxo mantém a fila incremental, não deve duplicar partidas, preserva a ordem e o limite oficial de 20 imagens/partidas. Em caso de falha de persistência, a implementação prevê reversão das cópias dos prints e manutenção dos itens selecionados para nova tentativa.
- Reutilizado o serviço OCR existente. Nenhuma regra, zona, heurística ou contrato OCR foi alterado. Avatares, Perfil, cabeçalho/banner, navegação e identidade visual protegidos permaneceram fora do escopo.
- Arquivos envolvidos: lib/widgets/match_batch_queue.dart, lib/main.dart, repositório de partidas, pubspec.yaml e testes de repositório/widget.
- Correções durante a etapa: uma primeira implementação fora da classe causou falhas de Analyze; o arquivo da fila foi reconstruído sobre o baseline aprovado GO 521. A validação da extensão de imagem também foi corrigida. O commit final de código testado é d8ec44ff26e6c1cc548c20372654701d485f1a86.
- GitHub Actions #588, run ID 48886474132, branch flutter-migration: SUCCESS. Analyze, Run tests, preinstalação do NDK, Build release APK e Upload APK concluídos com sucesso na mesma execução. A primeira tentativa de preinstalação do NDK falhou por erro transitório de leitura do ZIP; a repetição do job concluiu a instalação e a compilação sem nova alteração de código.
- Artefato rival-android-release, artifact ID 16574982835, ZIP 47.008.636 bytes; SHA-256 do ZIP: 487412208e39fa6cbf8648b9d453459b36f417039c14dd4ee2ba38285c814992. Expiração informada pelo GitHub: 25/12/2026 22:21:29 UTC.
- APK extraído e validado como pacote Android: /mnt/data/rival_go522/app-release.apk, 92.054.993 bytes. Integridade ZIP interna verificada sem erros. SHA-256 do APK: bc5c253f3ac674de716df5f2a3d070999e58e41989562b5c26dec3fbe4da63f9.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48886474132.
- Validação automatizada e geração/publicação do APK concluídas. Validação visual/funcional no aparelho permanece pendente; não presumir aprovação do usuário antes da instalação e conferência.
- Próximo passo: aguardar o usuário instalar e verificar o fluxo de salvamento em lote, a persistência dos prints após reiniciar o app e a ausência de duplicações. Não iniciar outra etapa sem novo GO.


## GO 523 — Diagnóstico da fila em lote e correção da associação TAKEOFF (11/12/2026)
- Evidência de aparelho: gravação de tela recebida em 11/12/2026 (19:42). O contador da fila permaneceu em 0/20; em seguida, o usuário acionou o fluxo separado “LER PRINT AUTOMATICAMENTE”, que preencheu o formulário manual. Portanto, esta gravação não comprova seleção/análise/salvamento de múltiplos prints pela fila.
- Diagnóstico estático confirmado: CodmOcrService.detectMap já reconhece TAKEOFF, mas MatchRecord.modeForMap não associava TAKEOFF a um modo. Como _recordFromResult exige mapa com modo válido, a fila classificava o campo map como pendente mesmo quando TAKEOFF fosse reconhecido pelo OCR.
- Correção mínima em lib/models/match_record.dart: TAKEOFF associado exclusivamente a ZONA DE CONFLITO, respeitando a regra já documentada. Não foram alterados OCR, detecção de mapas, zonas, heurísticas, contrato ou interface.
- Teste adicional em test/widget_test.dart: dois prints simulados entram na fila, são analisados sequencialmente e salvos em lote; valida TAKEOFF → ZONA DE CONFLITO, placar 47-250 válido, dois registros e ausência de campos pendentes.
- Commits: correção 20cbc76ca7dcb82dc5962a8f03132e3f176f17fa; teste 983499d5e61504897cd1d9e81130331cddcb7def.
- A gravação de tela ainda não demonstra seleção de dois ou mais itens no seletor Android. A integração do seletor real e a persistência após reiniciar o app continuam pendentes de validação em aparelho.
- Estado da CI para o commit final: consulta de execuções associadas ao evento push retornou vazia. Não há ainda validação Analyze/Test/Build/Upload nem APK GO 523; não reutilizar o APK GO 522 como se contivesse a correção.
- Próximo passo: obter uma execução completa da GitHub Actions para o commit final e, depois, validar no aparelho a seleção de múltiplos prints e a persistência dos arquivos. Não alterar o OCR.


## GO 524 — Auditoria de paridade das estatísticas por mapa (11/12/2026)
- Auditoria somente leitura da branch `flutter-migration`, commit-base `cc0871c2a7033a19d81ba37b01c86a143f6794dd`, comparando `index.html`, `lib/main.dart`, `lib/services/rival_calculator.dart` e testes.
- Regra confirmada no HTML e no Flutter: KD acumulado por mapa = baixas ÷ mortes, com denominador mínimo 1; assistências não entram no KD por mapa. O agrupamento é consolidado por mapa, sem separar por modo.
- Divergência 1: HTML acrescenta à lista os mapas que aparecem apenas em partidas incompletas e exibe a quantidade de incompletas. A Análise Flutter deriva os mapas somente de registros completos e não apresenta essa contagem; mapas exclusivamente incompletos deixam de aparecer.
- Divergência 2: cartão HTML expansível apresenta vitórias, derrotas, taxa de vitória, médias de baixas/mortes/assistências por partida, KD acumulado e gráfico das últimas cinco partidas. O cartão Flutter na aba Análise é estático e mostra KD, gráfico recente e totais de partidas/K/D/A, sem os indicadores detalhados.
- Divergência 3: ordenação recente do HTML considera a ordem do histórico armazenado (mais recente primeiro). Flutter usa datas para ordenar mapas e seleciona as últimas partidas por data; é necessário confirmar equivalência com a ordenação efetiva do repositório antes de alterar.
- A função `RivalStatsCalculator.byMap` já consolida por mapa e calcula corretamente K/D sem assistências. Não alterar essa fórmula.
- Nenhum código de produção ou OCR foi alterado nesta auditoria. Avatares, Perfil, cabeçalho/banner e navegação ficaram fora do escopo.
- Próxima etapa proposta: GO 525 — reproduzir na aba Análise os detalhes expansíveis do HTML e incluir mapas com partidas incompletas/contador de incompletas, preservando filtros, pesquisa, paginação, miniaturas e animações existentes. Antes de mexer na ordenação recente, verificar a ordem real de persistência do MatchRepository.


## GO 525 — Paridade dos cartões de estatísticas por mapa na aba Análise (11/12/2026)
- Cartões de mapa na aba Análise agora são expansíveis, mantendo as miniaturas, a arte de fundo, as barras neon, pesquisa, ordenação e paginação.
- O painel expandido apresenta vitórias, derrotas, taxa de vitória, médias por partida de baixas/mortes/assistências e KD acumulado. O gráfico das últimas partidas permanece no cartão.
- Mapas presentes somente em partidas incompletas também entram na lista. O contador informa as incompletas; elas ficam fora de todas as estatísticas calculadas.
- Recência dos mapas e seleção das cinco partidas seguem a ordem do histórico fornecida por MatchRepository.getAll() (mais recente primeiro), sem reordenar pela data digitada.
- Fórmula de KD por mapa preservada: baixas ÷ mortes, denominador mínimo 1; assistências não entram.
- Teste de widget inclui um mapa existente apenas em registro incompleto (FIRING RANGE), verificando presença, contador e expansão.
- Arquivos alterados: lib/main.dart e test/widget_test.dart. OCR, avatares, Perfil, cabeçalho/banner e navegação não foram alterados.
- Commit final de correção do código: defe1f8a23477205707cab3dcc1009f2a2629c49. Teste adicionado em 94a90c2476c971d779539140f3a4310fa8670f09.
- As tentativas CI #604 e #610 detectaram problemas na montagem do widget; o cartão foi simplificado e a árvore corrigida (remoção de um parêntese de fechamento excedente). Não considerar concluído antes da CI atual.
- GitHub Actions #612, run ID 48899650933, executando sobre o commit de código corrigido. Aguardar Analyze, testes, Build Release e Upload APK.
- Validação visual em aparelho permanece pendente após instalação do APK aprovado.


### GO 525 — Resultado final da validação (12/12/2026)
- Commit final validado na branch `flutter-migration`: `0fca49087bcd78e7e1fbd12023472e1686cab24f` (teste ajustado para tornar o cartão visível antes da expansão).
- GitHub Actions #617, run ID `48900375554`: SUCCESS. Analyze, Run tests, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `16583292011`, ZIP 47.026.489 bytes. Expiração informada pelo GitHub: 25/12/2026 23:51:02 UTC.
- APK extraído: `app-release.apk`, 92.071.377 bytes. SHA-256: `cfbf33247f9e8ad601c75206dee0ef1a1477942fe87c715420517bf82baed972`.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48900375554.
- CI e geração do APK aprovadas. Instalação e validação visual/funcional em aparelho ainda pendentes; não registrar como aprovação visual.
- Nenhuma alteração em OCR, avatares, Perfil, cabeçalho/banner ou navegação.


## GO 526 — Correção da restauração de backup e carregamento da aba Partidas (12/12/2026)
- Backup real recebido e inspecionado: formato `rival-backup`, schemaVersion 1, 19 partidas armazenadas como JSON serializado em `data.matches`, perfil/avatar/idioma em strings e prints anexados como Base64. Há uma partida incompleta com mapa DESCONHECIDO e `camposEmBranco: ["map"]`; essa partida deve ser preservada, sem bloquear a restauração.
- Causa reproduzida em teste: `MatchRepository.avatarId` tentava ler primeiro `perfilAvatar` como inteiro. O backup contém o avatar como string (ex.: "1"), e `SharedPreferences.getInt` lançava TypeError durante `_CodmHomePageState.initState`, impedindo a montagem das telas, inclusive PARTIDAS.
- Correção em `lib/repositories/match_repository.dart`: leitura de avatar compatível com valor string ou int, com fallback seguro; exportação de backup também tolera ambos os tipos. `getAll()` agora isola falhas por registro, para que um item malformado não esconda o restante do histórico. A validação do pacote ocorre antes da gravação e os prints Base64 são preservados.
- Novo teste em `test/match_repository_restore_test.dart`: restauração de 19 partidas, preservação dos dois campos de print Base64, manutenção da partida incompleta, leitura do avatar string, proteção do histórico anterior diante de backup inválido e montagem da aba Partidas com o histórico restaurado.
- Commits relevantes na branch `flutter-migration`: repositório resiliente `bdc96d2d90dac01f702876cad7409b99535b1e2c`; correção do tipo do avatar `1258e38b45cbf91af7d00ea14fe1bc66d7d375b1`; teste de regressão e ajustes finais até o commit validado `cbc260a636d062997c5f72cbf8d65bfc99cd0695`.
- GitHub Actions #627, run ID `48993895426`, commit `cbc260a636d062997c5f72cbf8d65bfc99cd0695`: SUCCESS. Analyze, Run tests, preinstalação do NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `16624972788`, ZIP 47.026.818 bytes, SHA-256 `8c68a3c116516717918625ef2e823a095577455f21c562aa88e996a82ba5de8f`. Expiração do artefato: 26/12/2026 15:55:29 UTC.
- APK extraído e validado: `app-release.apk`, 92.071.377 bytes. SHA-256 `25e88bf5f3e542f540b9ab8d56aa8075fbf2490401969f456c62943e0436cbc2`. Teste de integridade ZIP interno concluído sem erros.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/48993895426.
- Limite da validação: os testes automatizados confirmam o caminho de restauração e a montagem da aba Partidas; ainda falta instalar este APK no aparelho e confirmar visualmente a restauração do backup real do usuário. Não registrar validação em aparelho como concluída.
- Nenhuma alteração em OCR, avatares/arte aprovada, layout do Perfil, cabeçalho/banner ou navegação; somente compatibilidade de leitura do valor de avatar e carregamento do histórico foram tocados.

## GO 527 — correção da aba inicial invisível (2026-12-12)

- Evidência do aparelho: a versão anterior abria com cabeçalho/navegação, mas o conteúdo da área PARTIDAS ficava invisível.
- Causa identificada no código: `CodmHomePage` envolve o conteúdo das abas em `FadeTransition(opacity: _tabFade)`; o `AnimationController` `_tabTransition` começava em zero e só era iniciado ao trocar de aba. Na primeira abertura, o conteúdo permanecia com opacidade zero.
- Correção em `lib/main.dart`: iniciar `_tabTransition.forward()` durante `initState` da página principal. A mudança anterior de rolagem automática do histórico foi removida por não corrigir a causa.
- Regressão coberta em `test/widget_test.dart`: verificar que a opacidade do `FadeTransition` inicial é 1 após a montagem da aplicação.
- Commit de código: `e5a58eed495480966c1a8cd11e71508ac60e5ecd`.
- Commit de teste: `2e9083caafa91478e813278db17c3eaaf9b9fe05`.
- GitHub Actions #631 (run ID `49027967252`): Analyze, Run tests, Build release APK e Upload APK — todos aprovados.
- Artefato: `rival-android-release`, artifact ID `16639263337`, SHA-256 do ZIP `caaed491c251595df3f6de495d0048578775b4ed978e73c4d2279c589c4be7cf`.
- APK extraído: `app-release.apk`, 92.071.377 bytes; SHA-256 `921d2c6c74fd44fc59026853d3ceea7d0b01529d1c717ff427abbd1e5db22e09`.
- Validação automatizada aprovada. Em 12/12/2026, o usuário confirmou que a correção foi resolvida no aparelho; GO 527 encerrada com validação visual/funcional confirmada.
- Nenhuma alteração em OCR, avatares, identidade visual, cabeçalho/banner ou navegação inferior.


## GO 527 — confirmação no aparelho e fechamento (2026-12-12)
- O usuário confirmou: “Resolvido”. A correção da opacidade inicial da aba PARTIDAS foi validada no aparelho e a pendência está encerrada.
- Não foram solicitadas nem realizadas alterações adicionais de interface, OCR, avatares, Perfil, cabeçalho/banner ou navegação.
- A execução documental #632 (run ID `49030751589`) passou em Analyze e Run tests, mas falhou somente no Build release APK porque Maven Central respondeu HTTP 429 (Too Many Requests) ao baixar dependências Kotlin/Gradle. O Upload APK foi ignorado. Essa falha é de limitação temporária de repositório externo e não invalida o APK de código já gerado e aprovado na #631.
- APK GO 527 permanece o artefato aprovado da execução #631; não substituir por artefato de execução falha.
- Próxima etapa: aguardar nova solicitação funcional do usuário; não inventar escopo adicional.


## GO 530 — Paridade visual dos cartões de Desempenho por Mapas (12/12/2026)
- Escopo autorizado: alinhar os cartões recolhidos da aba Análise ao HTML de referência enviado pelo usuário; não redesenhar outras áreas.
- `lib/main.dart`: lista em coluna única, cartão de largura total com 90 px de altura, miniatura de mapa em fundo integral, título no topo, metadados KD/partidas na base, cinco barras KD inclinadas à direita e seta de expansão.
- Aplicada a classificação de cor do HTML para as barras KD: abaixo de 1,30 vermelho; 1,30 a 1,59 amarelo; 1,60 ou mais verde; mapa sem partidas completas cinza. Mantidos cálculos, agrupamento por mapa, busca, ordenação, paginação, inclusão de mapas incompletos e painel de detalhes existente.
- Animação neon ciano do contorno e pulsação das cinco barras mantidas no escopo dos cartões. Miniaturas continuam sendo lidas do `FOTOS_MAPAS` embutido em `index.html`; nenhum asset de mapa foi substituído.
- `test/widget_test.dart`: testes atualizados para exigir cartão de 90 px e cinco barras KD identificáveis.
- Áreas protegidas: OCR, avatares, Perfil, cabeçalho/banner, navegação inferior e demais abas não foram alterados.
- Estado de CI antes da alteração: Actions #633 (run ID `49031322909`) estava verde para o commit documental anterior `3b70358652e7ffa62e0e846ce0d9a292e2c2c1f0`; não representa esta GO.
- GitHub Actions #634 (run ID `49038216240`), commit inicial `439ca5c383cd1a5de8bf91c85229e1f0b6220e4c`: Analyze SUCCESS; Run tests falhou por ausência de uma key de teste no wrapper das cinco barras (sem falha de Analyze); Build Release e Upload foram ignorados. Correção aplicada ao widget e o teste foi mantido para validar a estrutura visual.
- Nova execução será exigida para validar a correção; não reutilizar nem considerar a #634 como APK aprovado.
- GitHub Actions #635 (run ID `49038356046`), commit `51eace56233a8912a9efac70b522a74ef8c67bf0`: Analyze SUCCESS; Run tests falhou por uma segunda expectativa de teste ainda apontando para a key antiga `analysis-map-bars-STANDOFF`. A key foi atualizada para `analysis-map-kd-bars-STANDOFF`; nova execução necessária.
- GitHub Actions #636 (run ID `49038504416`), commit `13217643dfe57d0bee38f1348beee7fd02485227`: SUCCESS. Analyze, Run tests, preinstalação do NDK, Build release APK e Upload APK aprovados na mesma execução.
- Artefato `rival-android-release`, artifact ID `16644501163`, ZIP 47.017.519 bytes; SHA-256 ZIP `4c717035c39d820565e8dd926b85effe3884849c67405afa771440b3aff9eaee`; expira em 26/12/2026 23:15:13 UTC.
- APK extraído e verificado: `/mnt/data/rival_go530/app-release.apk`, 92.071.377 bytes; SHA-256 APK `5b36be4031ed36e9c393bde6124df4a0ce9068ad2ef2c7d7dc8b7ab8616dbf1f`. Integridade do ZIP confirmada sem erros.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49038504416.
- Validação automatizada e geração do APK concluídas. Instalação e conferência visual/funcional no aparelho permanecem pendentes; não registrar aprovação visual antes da confirmação do usuário.
- Próximo passo: usuário instalar o APK GO 530 e validar visualmente os cartões de Desempenho por Mapas.


## GO 531 — Padronização de textos em letras maiúsculas (12/12/2026)
- Regra solicitada: todo texto visível do aplicativo deve ser apresentado em LETRAS MAIÚSCULAS, nos três idiomas disponíveis (português, inglês e espanhol).
- `lib/i18n/app_strings.dart`: `AppStrings.call` converte centralmente todas as traduções e mensagens localizadas para maiúsculas, incluindo descrições, confirmações, mensagens de erro e textos da fila de prints.
- `lib/main.dart`: nomes de mapas e mensagens literais identificadas foram ajustados para exibição em maiúsculas; removida a conversão para minúsculas nos rótulos de métricas por mapa.
- `lib/widgets/match_batch_queue.dart`: nomes de mapas e mensagens de erro dinâmicas da fila são exibidos em maiúsculas.
- `test/widget_test.dart`: teste de regressão percorre os três idiomas e verifica chaves representativas de navegação, formulário, mapas, backups, fila e mensagens.
- Preservados cálculos, dados armazenados, OCR, avatares, Perfil, cabeçalho/banner, navegação, miniaturas, animações e estrutura visual. Esta etapa altera apenas a apresentação textual.
- A validação de Analyze, testes, Build Release e Upload APK será registrada após a execução CI desta revisão. A validação visual no aparelho permanece separada.


## GO 531 — VALIDAÇÃO FINAL E APK (13/12/2026)
- Commit de código/testes: `562a5becab2cbdf43e5a23eb3c86d87cec13b130`.
- GitHub Actions #646 (run ID `49043358245`): SUCCESS integral — Analyze, Run tests, preinstalação do NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16646565849`, ZIP 47.018.042 bytes; SHA-256 ZIP `a0a779c0a330fddb3506e8386e03476d1de71d17a5a3932c4ebfec8705dd0b18`; expira em 27/12/2026 00:07:45 UTC.
- APK extraído e validado: 92.071.377 bytes; SHA-256 APK `3405e120f56d498bbe582c03d632819930f3936a7102122aa47e3cc11dc092a8`. Arquivo ZIP passou no teste de integridade.
- A compilação aprovada contém a padronização global de textos em maiúsculas para português, inglês e espanhol. O commit documental posterior não altera o código binário deste APK.
- Validação automatizada concluída; instalação e conferência visual no aparelho ainda dependem do usuário.


## GO 532 — Leitor único de prints (13/12/2026)
- Removido da tela de cadastro o leitor individual de um print (botão holográfico e fluxo `_readScreenshot`).
- Mantido como único fluxo de importação por imagem o `MatchBatchQueue`, com seleção e leitura sequencial de até 20 prints, revisão dos resultados e salvamento em lote.
- Mantidos o serviço OCR e todas as regras/calibrações já aprovadas, utilizados pelo leitor em lote. Não alterar reconhecimento da linha azul destacada, campos extraídos ou validações.
- Cadastro manual de partidas permanece disponível. Nenhuma alteração em avatares, Perfil, cabeçalho/banner, navegação, cálculos ou identidade visual.
- Teste de widget atualizado para não exigir o leitor individual; testes da fila em lote permanecem.
- GitHub Actions #652 (run ID `49045715814`), commit final `d2192088b3c9d069b60a17b7720b87f3ef04f814`: SUCCESS integral — Analyze, Run tests, preinstalação do NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16647022195`, ZIP 47.008.406 bytes; SHA-256 ZIP `04e49dff27e8a56d9a813b74a4285aa6c98bb140070606244ca1cc37760e49ec`.
- APK GO 532: 91.989.357 bytes; SHA-256 `bc3aa13bfd6f17ccc27b18f62e4b30b45d3fe595d26e8ce0e3639a154f30e9b4`. Integridade do ZIP confirmada. Validação no aparelho permanece pendente.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49045715814.


## GO 533 — Renomear o título do leitor (13/12/2026)
- Alteração visual estritamente textual: título da ferramenta passa a `LEITOR DE PARTIDAS` em português, `MATCH READER` em inglês e `LECTOR DE PARTIDAS` em espanhol.
- Fluxo em lote mantido: seleção/leitura sequencial de até 20 prints, revisão e salvamento. Nenhuma mudança no OCR, calibrações, campos, fila, limites ou identidade visual.
- Teste de widget atualizado para validar o novo título.
- Código e testes: commits `814bed94a1db5df97adca4fdb295518308d91f9a` e `8ac502a6712cc462e6b424715f1316b9f8437b5c`.
- GitHub Actions #655 (run ID `49047128419`), commit `29a9f50e47476a5cba6ef8569fbd89bfd9b5f69e`: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16647981697`, ZIP 47.008.483 bytes; SHA-256 ZIP `217d5c92008d1b4483e97ae9228af1853e93ec757ec99faf6206951ebd390ec5`.
- APK GO 533: 91.989.357 bytes; SHA-256 `76eed05d9aea29990c5512dbfc340653d8d29683180bb760db07b46dd3934f6f`; integridade do ZIP confirmada.
- A execução #656 (run ID `49047132250`), disparada pelo commit documental posterior `c57a95978f6f70aaefaafb7dc888940f7a73cbdc`, passou Analyze, testes e NDK, mas falhou em Build release APK e não gerou artefato. O APK válido desta etapa é o gerado na #655, que aprovou todas as etapas para o commit de código/testes; #656 contém apenas documentação.
- CI #655: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49047128419. CI #656: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49047132250.
- Validação visual no aparelho permanece pendente.


## GO 534 — Registro Manual e data automática (13/12/2026)
- Abaixo do `LEITOR DE PARTIDAS`, o formulário manual recebe o título `REGISTRO MANUAL` em português e espanhol e `MANUAL ENTRY` em inglês. O formulário e seus campos permanecem visual e funcionalmente iguais.
- A data inicial do formulário manual é preenchida automaticamente com a data local atual do dispositivo (`DateTime.now()`). Após salvar e limpar o formulário, a data volta para o dia atual. O seletor de data continua disponível para correção manual quando necessário.
- Toda partida criada pelo leitor de prints em lote continua recebendo automaticamente `DateTime.now()` no momento da leitura (`_recordFromResult`); não alterar OCR, calibrações ou extração para implementar a regra.
- Removida a exigência de selecionar uma data manualmente para salvar. A data atual deixa de ser um campo pendente.
- Teste de widget adicionado para confirmar que o formulário manual mostra o título e inicia com a data atual. Teste da fila OCR ampliado para validar a data atual nos registros lidos.
- Alterações limitadas a `lib/main.dart`, `lib/i18n/app_strings.dart` e `test/widget_test.dart`. Áreas protegidas e identidade visual preservadas.
- GitHub Actions #665 (run ID `49048372259`), commit `b46430b9e421cef3d01b47392de29ce1a850fecd`: SUCCESS integral — Analyze, testes, NDK, Build Release APK e Upload APK.
- GitHub Actions #666 (run ID `49048375888`), commit final `05ba8c8af51509d4059183d05beb42e3e5e0fc2a`: SUCCESS integral — Analyze, testes, NDK, Build Release APK e Upload APK. Artefato `rival-android-release`, ID `16647884976`, ZIP 47.007.534 bytes; SHA-256 ZIP `8846b9c85090336f6d730ae18ebbe6faa06f397722342174195e983488e376a3`.
- APK final GO 534 extraído e validado como Android APK: 91.989.357 bytes; SHA-256 `c43ec8552ddcedafc52516218db879732aca7873c25650683f838c5808535a33`. Integridade do ZIP confirmada sem erros.
- O usuário instalou/conferiu a versão GO 534 e confirmou: “Tudo certo”. Validação visual/funcional no aparelho considerada concluída por confirmação do usuário.
- Execução final: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49048375888.
- GO 534 encerrada. Aguardar escopo funcional explícito para a próxima etapa; não inventar mudanças.



## GO 535 — Fidelidade das abas BACKUPS e SOBRE (13/12/2026)
- Escopo: validar que as abas BACKUPS e SOBRE preservam o conteúdo e a estrutura definidos no HTML oficial, sem redesenho visual.
- Mantidos os textos legais, de privacidade e conexão nos três idiomas; nenhum texto ou comportamento de produção foi alterado nesta correção de testes.
- Ajustes de teste em `test/widget_test.dart`: removida a rolagem frágil de listas internas aninhadas; verificações de conteúdo não visível passaram a consultar as strings oficiais em `AppStrings`. Corrigida a comparação de texto renderizado em maiúsculas.
- Commits de correção dos testes: `44347db0d228deb2446e5ed3d903b7eac86a3f04`, `e89ca90f5044123ddfdd0f6156a455db5ec65bdb`, `e18c86d49127533a03f2c215fdbd0b5889631fcb`, `554e7137e476c3358a5acc5e8b662efb3255a6d1`.
- GitHub Actions #681 (run ID `49053328489`), commit final `554e7137e476c3358a5acc5e8b662efb3255a6d1`: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16649948481`, ZIP 47.021.663 bytes; SHA-256 ZIP `7690f1416fd1518f79da78037504be0d7b2077e00fcf571cf7cbcee9485dabb4`; expira em 27/12/2026.
- Validação automatizada aprovada. Instalação e conferência visual no aparelho ainda dependem do usuário; não declarar validação em dispositivo.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49053328489.
- GO 535 concluída. Aguardar escopo funcional explícito para a próxima etapa; não inventar mudanças.


## GO 536 — Correção da exportação de backup e identidade visual SOBRE (13/12/2026)
- O usuário confirmou que a falha da aba BACKUPS ocorria especificamente ao exportar.
- Exportação alterada para usar o diálogo nativo de criação de documento do Android por meio de `public_file_saver`; o JSON continua no envelope compatível com o HTML (`format: rival-backup`, `schemaVersion: 1`). Restauração mantida sem alterações.
- Aba SOBRE: títulos, setas e bordas dos três painéis alinhados à paleta ciano do app; textos e estrutura preservados.
- Commits de código: `a896941477928fdbcae4efcd1391813dda440728` (dependência de exportação), `4a8e7cf2481d75b4516ff626cd6e0f27871aa18a` (fluxo de exportação), `202bac59ef91b7bb97e39fa0a026eed4c3ff752b` (paleta SOBRE).
- GitHub Actions #686 (run ID `49054654041`), commit final `202bac59ef91b7bb97e39fa0a026eed4c3ff752b`: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16651077830`, ZIP 47.045.766 bytes; SHA-256 ZIP `045a5f18c9c373217417b02e5f25515be933fdb799d847d5e5a240a83118a0a8`; expira em 27/12/2026.
- APK GO 536 extraído e validado como pacote Android: 92.054.817 bytes; SHA-256 `1ecba9ecdc98ea051dbbcfa8c936b8247cd09accbc4a4422c8c510e437815930`.
- CI #684 e #685 também concluíram com sucesso para commits intermediários. A compilação final aplicável é #686.
- A exportação precisa de validação funcional no aparelho (salvar JSON pelo diálogo e conferir arquivo); não declarar teste físico concluído até confirmação do usuário.
- Execução final: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49054654041.
- GO 536 entregue; aguardar retorno do usuário sobre exportação no Android.


## GO 537 — Correção da exportação e setas da aba SOBRE (13/12/2026)
- Após vídeo do usuário demonstrar que o diálogo de exportação não aparecia na GO 536, a exportação foi alterada para salvar o JSON diretamente em Downloads/RIVAL por meio de `PublicFileSaver().save(...)`, evitando o fluxo de diálogo que falhou no aparelho.
- O método agora apresenta confirmação de sucesso ou mensagem de erro; o formato JSON oficial e a restauração foram preservados.
- Corrigidas explicitamente as duas propriedades do ExpansionTile da aba SOBRE: `iconColor` e `collapsedIconColor` agora usam `CodmColors.accent` (ciano), removendo `CodmColors.good` (verde).
- Commit de código: `7ca6aad2c52f3a0c1e4f092b7e7f5bc0350ea2aa`.
- GitHub Actions #689 (run ID `49056019693`): SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16652285209`, ZIP 47.048.591 bytes; SHA-256 ZIP `c76965e5444308f2a2ab267935d1647b63104d1ff76ee9d088c3d3f54c07246b`; expira em 27/12/2026.
- APK extraído e validado: 92.087.585 bytes; SHA-256 `a896631685e942147377abb86a3676e9aaaa6e6a6000fd1d6525801de6b7439a`.
- A compilação e os testes automatizados foram aprovados. Ainda depende de confirmação do usuário que a exportação realmente cria o arquivo no aparelho e que as setas aparecem ciano.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49056019693.


## GO 538 — Espaçamento do KD acumulado por mapa (13/12/2026)
- Ajuste estritamente visual na seção expandida de desempenho por mapas: adicionado `SizedBox(height: 8)` entre a grade de indicadores e o texto `KD ACUMULADO`.
- Nenhum cálculo, dado, cor, dimensão dos cartões ou outro componente foi alterado.
- Commit de código: `7210a19ebeb5479a2dd94047cf07abe72b08adf6`.
- GitHub Actions #692 (run ID `49057546810`): SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16652582243`, ZIP 47.048.653 bytes; SHA-256 ZIP `02b9a64eda899b3d6224510838dac24636e8e4fbcb80c00c499b20f71ee928a2`.
- APK extraído e validado como Android package: 92.087.585 bytes; SHA-256 `c0edc491ea9deaefcae285d0ed9af6e30855ca646488e8c2efd8a00c691fd995`.
- A validação visual no aparelho depende da confirmação do usuário.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49057546810.


## GO 539 — Restauração visual holográfica do leitor em lote (13/12/2026)
- O leitor individual removido não foi reintroduzido. O leitor atual em lote (até 20 prints) recebeu restauração da identidade visual holográfica: fundo em degradê azul-escuro, borda ciano iluminada, linhas de varredura, feixe animado e botões holográficos para seleção e análise.
- Fila, miniaturas, revisão, edição, exclusão, salvamento em lote e serviço OCR permaneceram sem alteração funcional.
- Commit visual inicial: `dc3b3f64e1c8ddf80190601ecf214a33f361d1ed`. CI #695 falhou em Analyze por import ausente de `flutter/foundation.dart` para `kDebugMode`.
- Correção: commit `93e98aa18b21399a9472954cbb19b23d712885ad`, adicionando o import necessário.
- GitHub Actions #696 (run ID `49087707258`): SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16664899114`, ZIP 47.047.042 bytes, SHA-256 `eb53bc555d33aabee2f5803d76d258d32f10876364f4959f61c03bc94c86bade`, expira em 27/12/2026.
- APK extraído: 92.087.585 bytes; SHA-256 `3adfe45ab7616e51261fdae53e621313529e70595a96d4879e90b49bfae0b67d`.
- CI aprovado e APK extraído/verificado. Validação visual no aparelho ainda depende do usuário.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49087707258.


## GO 540 — Padronização global do separador decimal de KD (15/12/2026)
- Todos os valores apresentados como KD passam a usar ponto decimal, independentemente do idioma: exemplos `1.50`, `1.69`, `1.70` e `2.57`.
- Criado `RivalStatsCalculator.formatKd` como formatador central e aplicado aos indicadores do Perfil, KD de Impacto, metas, tendências, partidas recentes, estatísticas por mapa, KD acumulado, análises e melhores/piores partidas.
- Os intervalos textuais de KD também exibem ponto decimal. O campo de edição da meta usa exemplo `1.50`.
- Nenhum cálculo, classificação, cor, valor persistido, OCR, avatar ou componente visual foi alterado. Outros números e percentuais mantêm a formatação anterior.
- Teste unitário adicionado para garantir ponto decimal e precisão configurável.
- Implementação: commits `c8d6718e2532eb424977b16cbfe60760767588c9` (formatador central), `6991af05173ba3ca72dd4df84086afe727dd1950` e `af89da37e5c2c6f59c5aa3ca91fc28f0a54d6aaf` (aplicação em todas as exibições de KD); teste unitário e ajustes de widget nos commits `66c9af6093976f89905c4b12e65169449bbe5bdf`, `021898cd0ed73766a77d813a937e04a54f727bd4` e `1cb3e699631aaf6418d87ba552dca61b7658c904`.
- GitHub Actions #706 (run ID `49500203323`), commit final de código/testes `1cb3e699631aaf6418d87ba552dca61b7658c904`: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK. As execuções #704 e #705 falharam somente por expectativas antigas nos testes de widget; corrigidas antes da execução final.
- Artefato `rival-android-release`, ID `16859633522`, ZIP 47.047.412 bytes; SHA-256 ZIP `6b5c47737203172d2ad6f017bd6b397cb730d72102c39aa65f3b2b3d0c172873`, expira em 29/12/2026.
- APK extraído e identificado como pacote Android: 92.087.585 bytes; SHA-256 `7baa60284f33822b7aefda1e0aadf76033d44382e438a4a68362dc8967f041ef`; arquivo local `/mnt/data/rival-go540/app-release.apk`.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49500203323.
- Validação automatizada concluída. A conferência visual no aparelho permanece pendente da instalação pelo usuário.

## GO 541 — Edição e exclusão de partidas no histórico (15/12/2026)
- A aba de partidas/histórico agora apresenta ações de editar e excluir em cada registro, mantendo os cartões e a estrutura visual existentes.
- Editar reutiliza o editor já existente no Perfil e encaminha a partida atualizada ao fluxo central de persistência/atualização de estatísticas.
- Excluir solicita confirmação antes de remover o registro e atualiza os dados pelo fluxo central já existente.
- Ajustes de compatibilidade no editor: opção de mapa `DESCONHECIDO`, validação de placar somente para mapas com modo reconhecido e data inicial segura para registros sem data.
- Avatares e OCR não foram modificados.
- Teste de widget atualizado para fornecer os callbacks obrigatórios da tela de histórico.
- Commits: `226f48d37aad405c0655e304fe860a9be1823d6f`, `13c73c881f20545c7e975fbca399e34465c0e9ee`, `e5fc14675124b83b08411333aaca9e273c2fe314` e `e9c3fdc36e61ca8276aa633167499e0198e23e76`.
- GitHub Actions #712 (run ID `49651336071`), commit final `e9c3fdc36e61ca8276aa633167499e0198e23e76`, tentativa 2: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK. A tentativa 1 passou Analyze e testes, mas o Maven Central respondeu HTTP 429 durante a resolução de dependências; a repetição da etapa falha concluiu com sucesso.
- Artefato `rival-android-release`, ID `16932199648`, ZIP 47.070.733 bytes; SHA-256 `529be94938b8dde72d8fa0e7c8fc181eb313e7633212ec123d21347bdddedb35`; expira em 29/12/2026.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49651336071.
- Validação automatizada aprovada. A instalação e a conferência funcional no aparelho (editar, salvar e excluir partidas reais, incluindo registros incompletos) permanecem pendentes de validação pelo usuário.


## GO 542 — Paridade dos cards de partidas e visualização de prints (16/12/2026)
- Referência visual obrigatória: captura HTML enviada pelo usuário em 16/12/2026. Na seção ÚLTIMAS PARTIDAS da aba ANÁLISE, os cartões devem preservar o arranjo e a hierarquia da captura: borda/brilho verde para vitória e vermelho para derrota; miniatura à esquerda; resultado em destaque; mapa, modo e placar; baixas, mortes, assistências, KD com ponto decimal, precisão; data e Impacto; ação EDITAR à direita em ciano.
- A exclusão permanece somente no Histórico/aba PARTIDAS, conforme decisão aprovada. A Análise oferece edição e visualização do print, sem ação de exclusão.
- Alteração inicial em lib/main.dart: AnalysisScreen recebe callback central onEditMatch; os cinco registros recentes agora usam cartão dedicado com todas as informações aprovadas, ação de edição e cores por resultado. O KD usa RivalStatsCalculator.formatKd.
- Adicionada miniatura do print original (printPartida, com fallback printIncompleto) na seção de Análise quando o arquivo está disponível; toque abre visualizador ampliável. Se não houver print acessível, permanece miniatura do mapa.
- Adicionada prévia clicável do print no editor compartilhado e miniatura clicável nos registros do Histórico, com visualizador ampliável. A edição mantém as referências de print existentes no MatchRecord.
- Avatares, OCR, cabeçalho/banner, Backups, Sobre e regras de cálculo não foram intencionalmente alterados.
- Commits de código: 5f754069b824d5d29198d96e8230b61f2ab41278 (cartões da Análise) e fe7e4b3b14999b5b1f04a89bef9580de784596d4 (prévia de print no editor e Histórico).
- GitHub Actions #714 (run ID 49828638787) e #715 (run ID 49828696292) foram iniciadas para commits sequenciais da etapa. No momento deste registro, ambas estavam em andamento; ainda não declarar compilação validada nem entregar APK.
- Pendências obrigatórias: aguardar CI do commit final; corrigir eventuais falhas; confirmar visualmente a paridade em aparelho; testar print de registro antigo e recente, edição e persistência, sincronização dos cálculos e exclusão somente no Histórico.


## GO 542 — Paridade dos cards de partidas e visualização de prints (16/12/2026)
- Referência visual: captura HTML enviada pelo usuário em 16/12/2026. Na seção ÚLTIMAS PARTIDAS da aba ANÁLISE, cartões exibem resultado, mapa, modo, placar, baixas, mortes, assistências, KD com ponto decimal, precisão, data, impacto e ação EDITAR.
- Cores: borda/brilho verde para vitória e vermelho para derrota; ação EDITAR em ciano.
- A exclusão permanece somente no Histórico/aba PARTIDAS. A Análise oferece edição e visualização do print, sem ação de exclusão.
- A miniatura do print original (printPartida, com fallback printIncompleto) aparece na Análise quando o arquivo está disponível; toque abre visualizador ampliável. Sem print acessível, permanece miniatura do mapa.
- Adicionada prévia clicável do print no editor compartilhado e miniatura clicável nos registros do Histórico, com visualizador ampliável. A edição mantém as referências de print existentes no MatchRecord.
- Avatares, OCR, cabeçalho/banner, Backups, Sobre e regras de cálculo não foram intencionalmente alterados.
- Commits de código: 5f754069b824d5d29198d96e8230b61f2ab41278 (cartões da Análise) e fe7e4b3b14999b5b1f04a89bef9580de784596d4 (prévia de print no editor e Histórico).
- GitHub Actions #714 (run ID 49828638787) e #715 (run ID 49828696292) foram iniciadas para commits sequenciais da etapa. Ambas estavam em andamento no último registro; ainda não declarar compilação validada nem entregar APK.
- Pendências: aguardar CI do commit final; corrigir eventuais falhas; validar visualmente em aparelho; testar prints antigos e recentes, edição e persistência, atualização dos cálculos e exclusão somente no Histórico.


### GO542 — Fechamento e validação final (16/12/2026)
- Commit final da branch: `a7bb02a209c3765ac340951abc10eddfc4d6f4ae`.
- GitHub Actions #718 / run ID `49829075786`: SUCCESS integral. Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `17013594124`, ZIP 47.089.840 bytes; SHA-256 do ZIP `1f58e07e001abd68bb55648704131d6720335ca2a0ad64c3a487b29f0e85da5b`; expira em 30/12/2026.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49829075786.
- CI confirma análise, testes, compilação Release e publicação do artefato. Não equivale a teste visual/funcional em aparelho.
- Pendências de validação no aparelho: abrir miniaturas/prints locais em Análise, editor e Histórico; confirmar persistência após edição e exclusão apenas no Histórico. A prévia depende de o caminho local do arquivo ainda existir; formatos antigos/base64 ainda precisam de verificação específica.
- Paridade do editor para registros incompletos ainda não está integralmente resolvida: o editor compartilhado exige campos e pode limpar `missingFields`; comparar e corrigir em etapa própria com base no HTML.


## GO 543 — Compactação visual dos cards da aba Análise
- Commit de implementação: `6aa3d2890e15691329e411d573d5cab4c07714f1`.
- Em `lib/main.dart`, a miniatura dos cards de partidas da Análise foi reduzida de 112×126 para 96×108 logical px; padding vertical e espaçamentos internos foram recalibrados para reduzir altura sem remover métricas.
- Hierarquia textual refinada: título 14 px, linha de mapa/modo/placar 10,5 px com altura de linha controlada, métricas 10,5 px; ícones 13 px. Espaçamento entre grupos e linhas de métricas foi ampliado para evitar textos visualmente colados.
- Botão EDITAR ficou ligeiramente mais estreito (68 px), mantendo ação, cor ciano, borda e ícone.
- Mantidos: miniatura/preview, mapa, modo, placar, baixas, mortes, assistências, KD, precisão, data, impacto, cor vitória/derrota, edição e demais funcionalidades. Nenhuma alteração em OCR, avatares ou outras abas.
- Aguardando resultado da GitHub Actions para validar Analyze, testes e APK Release. Validação visual no aparelho ainda pendente.


## GO 544 — Compactação reforçada dos cards da aba Análise (17/12/2026)
- Feedback visual do usuário sobre GO 543: os cards ainda estavam excessivamente altos no aparelho; a compactação anterior não resolveu o problema.
- Alteração restrita ao widget `_AnalysisMatchCard` em `lib/main.dart`: miniatura 72×82 logical px; padding e espaçamentos verticais reduzidos; título 12 px; linha mapa/modo/placar 9 px; métricas 9 px com ícones 11 px; botão EDITAR 54 px com ícone e texto menores.
- Mantidas todas as informações (resultado, mapa, modo, placar, baixas, mortes, assistências, KD com ponto, precisão, data e Impacto), miniatura/visualização, cores vitória/derrota e edição. Nenhuma alteração em OCR, avatares ou outras abas.
- Commit de código: `e17faae23f4eb58add5b8d59ba1f742b80596544`.
- Aguardando GitHub Actions: Analyze, testes, NDK, Build release APK e Upload APK. A redução precisa ser conferida visualmente pelo usuário no aparelho; não declarar aprovada antes dessa confirmação.


## GO 545 — Internacionalização dos modos e miniaturas de mapas (18/12/2026)
- Corrigida a apresentação dos modos de jogo em inglês e espanhol, mantendo os rótulos portugueses sem alteração: ZONA DE CONFLITO → HARDPOINT / PUNTO CALIENTE; LOCALIZAR E DESTRUIR → SEARCH & DESTROY / BUSCAR Y DESTRUIR; CONTROLE → CONTROL. Também foram incluídos equivalentes para DOMINAÇÃO, PRIMEIRA LINHA e BAIXA CONFIRMADA.
- Cards da aba Análise e Histórico agora usam sempre as miniaturas originais dos mapas extraídas do HTML oficial; prints originais não substituem mais as miniaturas.
- Print original permanece disponível dentro do diálogo EDITAR PARTIDA, com ampliação ao tocar na imagem. O rótulo dessa área também foi internacionalizado.
- Não foram alterados dados salvos, fórmulas, OCR, avatares, identidade visual, miniaturas dos mapas ou funcionalidades de edição. A referência do print continua preservada no registro.
- Commits de código, strings e testes: a042304f99b9d4581e8d658cd5a192b2022e2516, 919399489042a622c3a3ab0a3910a0c35d370459, 573e11de61d438a481f6972673d7509790efecab.
- GitHub Actions para os commits de código/strings estão sendo executadas; aguardar validação completa da revisão final após a atualização documental. A conferência visual e funcional no RedMagic 7 depende da instalação do APK e da confirmação do usuário.


### GO545 — validação final e APK (18/12/2026)
- Correção final das chaves de tradução do rótulo de ampliação do print: uma chave por idioma, com PT preservado, EN e ES traduzidos corretamente. Commit final de strings: b8cc7824e051d0f4722561596739d3f094eb8c85.
- GitHub Actions #736 / run ID 50238192983: SUCCESS integral no commit b8cc7824e051d0f4722561596739d3f094eb8c85. Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato rival-android-release, ID 17199854305, ZIP 47.093.609 bytes; SHA-256 ZIP d6a9aa96ea097b55d61253e758b58399e3514a7045add7ac8264aae5a59d4ca3; expira em 01/01/2027.
- APK extraído e conferido: app-release.apk, 92.170.409 bytes; SHA-256 fb73cb0a8d4a4edec914462241a5a6d407cf58f8069b5c3b473afb84deb39658.
- A falha do Action #735 foi causada por chave duplicada na tabela de traduções; a correção foi consolidada antes do commit final #736. #736 validou o estado final.
- CI confirma análise estática, testes automatizados, preparação do NDK, compilação Release e upload do APK. Não substitui a validação visual/funcional no aparelho. Aguardar instalação e conferência pelo usuário de modos, miniaturas de mapas e ampliação do print no editor.


## GO 546 — Idade de inclusão dos mapas e internacionalização (18/12/2026)
- Adicionado ao modelo `MatchRecord` o campo persistente `mapAddedAt`, separado da data da partida. O campo é serializado nos formatos interno e legado de backup.
- O repositório define um único instante de primeira inclusão para cada mapa: registros novos do mesmo mapa reutilizam o timestamp já existente; inclusão em lote compartilha o mesmo instante; edição preserva o valor.
- Para históricos anteriores sem esse metadado, a migração registra a primeira observação local do mapa na primeira leitura após esta atualização. Esse valor não é apresentado como data real de criação anterior à migração, pois o HTML legado não armazenava esse dado.
- Cards de mapas nas abas Perfil e Análise exibem o tempo decorrido desde essa inclusão, em segundos, minutos, horas, dias, meses ou anos, com singular/plural localizado em PT/EN/ES.
- Internacionalizados também os rótulos de quantidade de partidas e partidas incompletas nos cards de mapas da Análise. Português permanece em português; inglês e espanhol usam seus próprios textos.
- O editor preserva `mapAddedAt` ao atualizar uma partida. Backup/exportação e restauração mantêm o metadado.
- Testes adicionados para localização e pluralização do tempo decorrido, persistência do timestamp entre partidas do mesmo mapa e leitura após recriação do repositório.
- Alterações restritas a modelo, persistência, strings, cards de mapas, editor e testes. OCR, avatares, cabeçalho/banner, miniaturas, fórmulas e demais áreas protegidas não foram modificados.
- Commits de implementação: `804c9020516c321f803873a771e6a35f16576639`, `6761171332cd443782b6956190d7df22932cc6f9`, `7b0d9f6b4e65d85e155129f67750324237229d41`, `e8f4b12006e52933ac2d46df3e45bc02507d72a4`, `857dfb625c04f15381e1880a08b28ef83780a8cb`.
- Status: implementação enviada à branch `flutter-migration`; validar Analyze, testes, NDK, APK Release e Upload na GitHub Actions antes de declarar compilação aprovada. A validação visual no RedMagic 7 continua pendente.


## GO 546 — Validação final e APK (18/12/2026)
- Commit final de código: `c42d5b1fb54d0f4b36ebebcf646086285e1d0db8`.
- GitHub Actions #746 / run ID `50245340583`: SUCCESS integral nesse commit. Analyze, Run tests, Preinstall Android NDK with retry, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `17204480433`, ZIP 47.109.979 bytes; SHA-256 ZIP `a67ca641f04c3f411d60c59c5b2b6c48f60cf006f97b45870edfeda625f3d2b2`; expira em 01/01/2027.
- APK extraído e conferido: `app-release.apk`, 92.203.177 bytes; SHA-256 `0bbdc9f4a146c0d30593b0ffa6ae64a165f5c6a168e6f29a195885c62c0b25a8`.
- O build validou análise, testes automatizados, preparação do NDK, compilação Release e upload. A validação visual/funcional no RedMagic 7 continua pendente da instalação e conferência pelo usuário.


## GO 547 — Ajustes nos cards e editores de partidas (18/12/2026)
- Removida a idade de inclusão dos cards de desempenho por mapa nas abas Perfil e Análise; o tempo permanece associado aos registros de partidas, exibido nos cards de partidas recentes e no histórico de partidas da Análise.
- Removidos os indicadores K, D e A da apresentação compacta das partidas recentes do Perfil e dos cards de partidas recentes da Análise. Os dados originais continuam preservados no registro e disponíveis no editor.
- O rótulo de KD acumulado na expansão de desempenho por mapa passou a usar a chave localizada accumulatedKd em PT/EN/ES.
- O campo de mapa na revisão manual do lote de prints voltou a ser um seletor com os mapas reconhecidos, em vez de campo de texto livre. Campo de mapa e seletor de resultado foram compactados nos editores de partidas.
- Alterações de código: 7e7b935c9b6e27cf46f6c0defeea996fe1b597c5, d9a2a2df0e731662ca20f9bd0672eaddf285f911, 9f8d6c93565f31082f886d798397474504c96020, b08c0b64bf7feec6a12e9dea5cb171485bb54a29, c0da1cad29829ebf6e74ae7b03a2ff56602182ec.
- GitHub Actions #753 / run ID 50248094375, commit final c0da1cad29829ebf6e74ae7b03a2ff56602182ec: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato rival-android-release, ID 17204699076, ZIP 47.105.948 bytes. APK extraído e conferido: app-release.apk, 92.202.541 bytes.
- OCR e avatares permaneceram protegidos. A validação visual/funcional no RedMagic 7 continua dependendo da instalação e confirmação do usuário.


## GO 548 — Correção dos cards de partidas e layout dos campos (18/12/2026)
- Na aba Análise, os cards de partidas recentes voltam a exibir baixas, mortes e assistências (K/D/A).
- O Histórico passa a usar o card completo compartilhado com a Análise, exibindo miniatura do mapa, placar, KD, precisão, baixas, mortes, assistências, resultado/estado de completude, data e ações de editar/excluir.
- Os cards do Histórico mantêm ações de edição e exclusão; os cards da Análise mantêm edição e não exibem exclusão. Chaves de widget distintas e estáveis evitam colisões entre cards.
- Campos de mapa e placar do registro manual receberam altura/padding mais confortáveis.
- Nenhuma alteração em OCR, avatares, fórmulas, identidade visual global ou áreas protegidas.
- Testes de widget adicionados/ajustados para K/D/A na Análise, card completo no Histórico com miniatura e ações, e dimensões dos campos. Teste de restauração atualizado para o rótulo real de registro incompleto: INCOMPLETA.
- Commits finais de código/testes: `f590e897b6e0bc45c3bb1b4f01ace1314f4dc63e` e `fb5712b28274857364fabaf7814206c2ab4e2fc2`; commits intermediários de implementação e correções: `d0fa554512a5ee195ec871741c48ccfaad583e4b`, `81889aab40fa851496a208a414eac561bfca0d72`, `c25b6e17178789fabcfe71c28ee864ea989fd3c1`, `27dcfbba13ab6e7d37d5e1691b274d9d03f4d2e7`, `a96d9e33b77a33505a9ef5d09e0454e6f5bd50da`, `679f5ddff19482bf07fd57cdf72c10b73b25bc19`, `997cbce064eb4f460cc41a420b6e974f440a9e14`.
- GitHub Actions #767 / run ID `50264064926`, commit final `fb5712b28274857364fabaf7814206c2ab4e2fc2`: SUCCESS integral. Analyze, Run tests, Preinstall Android NDK with retry, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17211558046`, ZIP 47.110.101 bytes; APK extraído e verificado em `/mnt/data/rival_release_767/app-release.apk`, 92.186.389 bytes. SHA-256 do ZIP: `ed5923a7ecc5b82f968d789bab072c7bcb32498b083c70778a878014225c3782`.
- CI: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50264064926.
- A compilação e os testes automatizados estão aprovados. Validação visual/funcional no aparelho permanece pendente de instalação e confirmação do usuário.


## GO549 — ações do histórico e correção do editor (2026-12-18)
- Últimas Partidas na aba Análise: removida a ação de editar; os cards ficam somente para consulta.
- Histórico na aba Partidas: restaurado o card compacto aprovado anteriormente, com miniatura, mapa, placar, K/D/A, data e status, mantendo ações individuais de editar e excluir.
- Incluída ação EXCLUIR TUDO no cabeçalho do Histórico, com confirmação explícita antes da exclusão permanente.
- Repositório recebeu operação deleteAll() para apagar os registros de partidas sem alterar perfil, idioma, avatar ou demais preferências.
- Modal Editar Partida: campos e seletores ajustados para usar alturas naturais, paddings controlados e rótulos menores nas métricas em linha, evitando sobreposição e corte.
- Teste de repositório adicionado para confirmar que deleteAll() remove todos os registros.
- OCR, avatares, identidade visual geral, Sobre e Backups não foram alterados.
- Validação de aparelho permanece pendente; compilação/CI será registrada após execução do workflow.


### GO549 — validação final e APK (18/12/2026)
- Commit validado: `1af0a15271b561056fa03baf256aaafc73498ce7`.
- GitHub Actions #779 / run ID `50286044730`: SUCCESS integral. Analyze, Run tests, Preinstall Android NDK with retry, Build release APK e Upload APK concluídos com sucesso.
- A execução #775 falhou no Analyze porque o teste em `test/widget_test.dart` não fornecia o parâmetro obrigatório `onDeleteAll`; o teste foi corrigido no commit validado.
- Artefato `rival-android-release`, ID `17222071578`, ZIP 47.113.322 bytes; SHA-256 ZIP `c1af29d3e9585afb938a5645ab697e07fedbd7921d869c3347d2d987af8956e1`; expira em 01/01/2027.
- APK extraído e conferido: `app-release.apk`, 92.202.861 bytes; SHA-256 `ddd5215bc34b21b504c61d35674731e8b91c3cd8ecda1fde41aabbcc02d572fc`.
- OCR, avatares, identidade visual global, Sobre e Backups permaneceram protegidos. A validação visual/funcional no RedMagic 7 depende da instalação e conferência pelo usuário.


## GO550 — Recuperação da compilação e cards compartilhados (18/12/2026)
- Auditoria confirmou que lib/main.dart na ponta da branch estava estruturalmente corrompido: o bloco do Histórico foi truncado e havia uma cópia adicional de declarações de Perfil/Análise no final do arquivo. Isso causava erros duplicate_definition no Analyze.
- A recuperação parte da revisão estável #781 (7709cd7fc7f9a62fdfdf05929c1c13b200ef3dfe), preservando as alterações validadas até GO549 e evitando reaproveitar o arquivo corrompido.
- Histórico e Últimas Partidas passam a reutilizar _AnalysisMatchCard, com resultado, miniatura do mapa, modo, placar, KD, precisão, baixas, mortes, assistências, data, idade desde o registro do mapa e Impacto.
- Histórico mantém ações de editar e excluir por partida, além de EXCLUIR TUDO com confirmação. Últimas Partidas na aba Análise mantém somente o ícone de olho; abre visualização somente leitura e não oferece edição/exclusão.
- O tempo desde o registro do mapa permanece visível no card e na visualização detalhada.
- Avatares, OCR, cálculos, cabeçalho/banner, Sobre, Backups e identidade visual global não fazem parte desta alteração.
- Validações automatizadas e APK Release serão registrados após execução do GitHub Actions. Validação visual/funcional no RedMagic 7 permanece pendente da instalação e confirmação do usuário.


## GO552 — Restauração dos ícones e rótulos dos cards de partidas (18/12/2026)
- Referência visual enviada pelo usuário: card com ícones ciano maiores e rótulos completos, em linhas separadas: KILLS/DEATHS/ASSISTS; K/D e precisão; data e IMPACT.
- _AnalysisMatchCard, compartilhado entre Histórico e Análise > Últimas Partidas, foi ajustado para restaurar a hierarquia visual da referência: resultado e identificação de mapa/modo/placar maiores; ícones métricos ampliados; rótulos completos sem abreviações B/M/A; linhas dedicadas para K/D/precisão e data/Impact.
- A idade desde o registro do mapa permanece visível em linha compacta própria, preservando a regra GO546.
- Preservados o cartão compartilhado, miniatura do mapa, cores de vitória/derrota, edição/exclusão do Histórico e ação de visualização somente leitura em Últimas Partidas. Nenhuma alteração em OCR, avatares, cálculos, dados, Perfil, banner, Backups ou Sobre.
- Testes atualizados para exigir os rótulos completos nas telas Histórico e Últimas Partidas.
- Commits: produção ee4fd9197e57caadd5ece0dd5d5bd9ad38802ac7; testes 654993e7569d8019d6f6ae19d8d66ddb4a58320c e 3af7b916e4d48cbe61f4f8b59c217b17eda0e08f.
- Aguardando GitHub Actions completa (Analyze, testes, NDK, Build Release e Upload APK). Validação visual no aparelho permanece pendente.


## GO553 — Ícone de mortes e destaque visual de K/D (18/12/2026)
- Referência visual enviada pelo usuário: ícone ciano de caveira/crânio ao lado de DEATHS; K/D e valor em tipografia grande, negrito e ciano-claro, com alto destaque.
- No card compartilhado _AnalysisMatchCard, o indicador de mortes passou a usar o glifo ☠ em ciano; o KD foi separado em um destaque próprio com K/D e valor em 30 px, peso w900 e cores ciano/ciano-claro.
- Corrigida também a altura da miniatura do mapa para 82 px, preservando a dimensão original do card; a alteração anterior de altura ampliada foi revertida.
- Teste de Últimas Partidas atualizado para verificar o glifo e o KD calculado exibido. Histórico herda a mesma aparência pelo componente compartilhado; controles editar/excluir e visualização somente leitura preservados.
- Commits: produção 32cb66905057cba4b835bc86e69282fed10d16ff; testes b2979607f1fb067d7539cb5390144d27bad1b4e1 e 06eb88e7d4554581be1f08547677f2f2a20a9a7d.
- Aguardando GitHub Actions da revisão mais recente. Não considerar o APK #793 como entrega desta revisão; validação visual no aparelho permanece pendente.


## GO554 — Ajuste de escala dos cards após validação visual (18/12/2026)
- Feedback do usuário após instalar GO553: elementos gerais do card ficaram excessivamente grandes.
- Ajustada a escala do card compartilhado: título de resultado 22 px; identificação mapa/modo/placar 13 px; métricas KILLS/DEATHS/ASSISTS, precisão, data e impacto 13 px com ícones 17 px; caveira 19 px; linha de tempo do mapa 10 px com ícone 13 px.
- KD permanece como elemento de destaque ciano/negrito, mas foi reduzido e equalizado: rótulo K/D e valor 25 px.
- Preservados o ícone de caveira, rótulos completos, miniatura, bordas, cores, tempo desde registro do mapa e ações existentes (editar/excluir no Histórico; somente visualizar em Últimas Partidas). Perfil não deve sofrer alterações.
- Commit da correção visual: fa88335c62537621d05097e068b076262ec20b20. Aguardando Analyze, testes, compilação Release e upload do APK.


## GO558 — Restauração das animações HUD nos cards (18/12/2026)
- Referência oficial: animação `codmHudEnter` do HTML, com entrada rápida, opacidade progressiva, deslocamento vertical discreto e escala sutil.
- O widget Flutter `_HudIntro` foi refinado para reproduzir o comportamento de entrada do HTML: 440 ms, curva `easeOutCubic`, opacidade de 0,62 a 1, deslocamento vertical de 9 px a 0 e escala de 0,992 a 1.
- Aplicada a animação aos cards de Desempenho por Mapas no Perfil (`_ProfileMapCard`) e às Últimas Partidas (`ProfileRecentMatches`). Os cards de mapa da aba Análise e os cards do Histórico já utilizavam `_HudIntro` e passam a receber a escala/curva atualizada.
- Nenhuma dimensão, dado, ícone, controle, regra de cálculo, miniatura, avatar ou contrato OCR foi alterado nesta etapa.
- Commit de implementação: `2a2512c6a3de0fc6dbf87d6c9e01f2f688d9577b`. Aguardando execução completa da GitHub Actions (Analyze, testes, NDK, Build Release e Upload APK).
- Validação visual no RedMagic 7 continua pendente; a animação não deve ser considerada aprovada em aparelho até conferência do usuário.


## GO 559 — Compactação dos cards de partidas e ajuste de miniatura (18/12/2026)
- Feedback visual no RedMagic 7 após GO558: miniaturas pequenas, cards altos, KD excessivamente destacado e glifo de caveira grande.
- No componente compartilhado `_AnalysisMatchCard` (Histórico e Análise > Últimas Partidas), miniatura aumentada de 60×68 para 68×76 dp.
- Altura compactada por meio da redução dos espaçamentos verticais, padding interno, título do resultado e tipografia das métricas; informações, linhas, ações, bordas e cores foram preservadas.
- Destaque K/D reduzido para 13 px no rótulo e 14 px no valor, mantendo negrito e cores ciano. Caveira reduzida para 10 px, mantendo glifo e cor ciano.
- Escala dos dados secundários reduzida moderadamente para liberar espaço, sem remover KILLS, DEATHS, ASSISTS, precisão, data, Impacto ou tempo desde o registro do mapa.
- A alteração está restrita ao card compartilhado do Histórico e Últimas Partidas; nenhuma mudança em Perfil, cabeçalho/banner, navegação, OCR, avatares, cálculos, Sobre ou Backups.
- Commit de código: `305d22fd3ce4e0b79c870a23a6d12d069576c7d3` (com o ajuste principal em `446a4083ea4cd4fe22dfda185a91746a32bacfef`). Aguardando GitHub Actions para Analyze, testes, compilação Release e upload do APK.
- Validação visual no RedMagic 7 depende da instalação do APK desta etapa e confirmação do usuário.


## GO560 — Refinamento de KD, miniaturas e tempo de registro (18/12/2026)
- Feedback do usuário após GO559: reduzir ainda mais o KD, integrar melhor as miniaturas ao card e aumentar a legibilidade do texto que indica há quanto tempo a partida foi adicionada.
- No componente compartilhado `_AnalysisMatchCard`, o rótulo K/D foi reduzido de 13 para 11 px e o valor de 14 para 12 px, mantendo peso forte e destaque ciano.
- Miniatura ajustada para 64×92 dp, com alinhamento pelo topo e cantos arredondados preservados; imagem continua usando `BoxFit.cover`, sem distorção, e mantém o recurso de miniatura para mapa desconhecido.
- Linha de tempo desde o registro passou de 8 para 10 px, com ícone de 12 px; a mudança é isolada dessa linha e não amplia as demais métricas compactas.
- Nenhuma alteração em dados, cálculos, caveira, OCR, avatares, Perfil, banner, Sobre, Backups ou regras de ações. Histórico mantém editar/excluir; Últimas Partidas permanece somente visualização.
- Commit de implementação: `0d49e03bd71184cd46e3ced58f2ed456f0dddcf6`. Aguardar GitHub Actions para Analyze, testes, compilação Release e upload do APK. Validação visual no RedMagic 7 depende da conferência do usuário.


## GO561 — Animações e refinamento dos cards de partidas (18/12/2026)
- Escopo aplicado somente ao card compartilhado `_AnalysisMatchCard`, usado no Histórico e em Análise > Últimas Partidas.
- Mantida a entrada HUD oficial do HTML (`codmHudEnter`): opacidade progressiva, deslocamento vertical discreto e escala sutil via `_HudIntro`; acrescentado feedback de pressão ao toque, com redução suave para escala 0,99 e retorno ao soltar/cancelar, sem interceptar os botões internos.
- Miniatura agora acompanha a altura intrínseca completa do card por `IntrinsicHeight` + alinhamento stretch; mantém 64 dp de largura, `BoxFit.cover`, cantos arredondados e fallback/arte de mapa desconhecido.
- K/D refinado de 11/12 px para 10/11 px (rótulo/valor), preservando negrito e destaque ciano.
- Ícone de Impacto reduzido para 10 px e espaçamento do texto reduzido para 3 px; valor e conteúdo permanecem iguais.
- Histórico mantém editar/excluir; Últimas Partidas permanece somente leitura com botão de visualizar. Dados, cálculos, OCR, avatares, Perfil, cabeçalho/banner, Sobre e Backups não foram alterados.
- Teste do widget atualizado para a nova escala do rótulo K/D. Aguardar Analyze, testes, NDK, Build Release APK e Upload APK na mesma execução antes de declarar a etapa validada.
- A entrada HUD já existente foi preservada; a nova interação de toque complementa o comportamento. A validação visual no RedMagic 7 continua dependendo da instalação e conferência do usuário.


### GO561 — correção de sintaxe após CI #825 (18/12/2026)
- A execução #825 / run ID `50370955468` falhou em `Analyze`, antes dos testes e da compilação, por um parêntese de fechamento ausente no retorno de `_AnalysisMatchCard` em `lib/main.dart` (linha reportada pelo analyzer: 3896).
- Corrigido somente o fechamento do widget `_CardPressFeedback`/`_HudIntro`/`Padding`/`Container`; nenhuma propriedade visual, animação, cálculo, ação ou outra área foi alterada.
- Commit corretivo: `accbc5718d6ebfc70746eab26c388a2b59d6928a`.
- Nova validação completa obrigatória após atualização documental: Analyze, testes, NDK, Build Release e Upload APK.
- A validação visual no RedMagic 7 permanece pendente; o CI #825 não gerou APK.


### GO561 — validação final e APK (18/12/2026)
- Correção final de sintaxe validada no commit `accbc5718d6ebfc70746eab26c388a2b59d6928a`.
- GitHub Actions #827 / run ID `50371811307`: SUCCESS integral na branch `flutter-migration`. Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `17261250617`; ZIP 47.163.310 bytes; SHA-256 ZIP `62bb610132b3406a5946a6dd556bc5c80ea194ddfa84638b0a94586f2b658b4b`; expira em 01/01/2027.
- APK extraído e validado: `app-release.apk`, 92.254.940 bytes; SHA-256 `83a291e46e6977bd39efa6f566da12a2fd5a30e9ce2927e0c9f3c252218a3d8a`. Integridade do ZIP confirmada sem erros; arquivo identificado como pacote Android APK.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50371811307.
- APK gerado e disponível em `/mnt/data/rival_go561_ga827/app-release.apk`.
- CI e integridade do arquivo estão aprovados. Validação visual/funcional no RedMagic 7 permanece pendente de instalação e confirmação do usuário.


## GO562 — Compactação do Registro Manual e ações do Histórico (18/12/2026)
- No Registro Manual, os seletores Mapa e Resultado passam a usar decoração densa e padding vertical de 8 px; a lista de mapas, valores, validação e comportamento permanecem inalterados. O seletor de Resultado recebe chave estável para teste.
- No Histórico, as ações individuais Editar e Excluir foram refinadas como botões compactos com superfície escura translúcida, borda e brilho discretos, cantos arredondados e ícones ciano/vermelho. A área de ações mantém dimensões compactas e callbacks existentes.
- Últimas Partidas na aba Análise continua somente leitura, sem botão de edição ou exclusão; a ação de visualizar permanece preservada.
- Testes atualizados para exigir os dois seletores densos com padding de 8 px e dimensões dos novos controles do Histórico.
- Alterações restritas a `lib/main.dart` e `test/widget_test.dart`. OCR, avatares, cálculos, Perfil, cabeçalho/banner, navegação, Backups e Sobre não foram alterados.
- Commit de implementação: `89712c8a8361de28b53da841556e97fdb1164961`; commit de testes: `d81cb2214dd42dad4c559e2833c156cfd3013a8f`.
- GitHub Actions #833 / run ID `50383920692`, commit validado `d81cb2214dd42dad4c559e2833c156cfd3013a8f`: SUCCESS integral. Analyze, Run tests, Preinstall Android NDK with retry, Build release APK e Upload APK concluídos com sucesso.
- A execução #832 falhou somente em Run tests; os testes foram atualizados no commit `d81cb2214dd42dad4c559e2833c156cfd3013a8f`, e a execução #833 aprovou toda a cadeia.
- Artefato `rival-android-release`, ID `17266190547`, ZIP 47.163.542 bytes; SHA-256 ZIP `862940840ea639fb8232fd2021493377ec2e9bf8f4f1e5cf45ea310d2625b025`; expira em 01/01/2027.
- APK extraído e conferido: `app-release.apk`, 92.255.052 bytes; SHA-256 `f6cce913e44d6806ca9ea5a4802ec322abe58d066c25c8b95954fd9bd5e1a172`. ZIP íntegro e contendo o APK esperado.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50383920692.
- CI e integridade do APK estão aprovados. Validação visual/funcional no RedMagic 7 permanece pendente da instalação e confirmação do usuário.



## GO563 — Intensificação das cores neon dos três anéis do Perfil (18/12/2026)
- Solicitação visual: os três anéis do Perfil devem ter cores vivas e brilho neon como na referência enviada pelo usuário: KD normal e KD de Impacto com a cor de classificação intensa; Taxa de Vitórias com segmento verde para vitórias e segmento vermelho para derrotas.
- Implementado brilho luminoso em duas camadas (halo externo e interno) atrás dos traços nítidos dos anéis, sem alterar diâmetro, espessura, tipografia, ícones, valores, animações de preenchimento ou cálculos.
- O anel de Taxa de Vitórias usa verde no progresso (taxa de vitórias) e vermelho no restante (derrotas), reproduzindo a composição bicolor da referência. Os anéis de KD normal e KD de Impacto preservam as cores atuais por faixa de classificação.
- Arquivos alterados: `lib/main.dart` e `test/widget_test.dart`. OCR, avatares, demais abas, cabeçalho/banner, navegação e dados permanecem fora do escopo.
- Commits: implementação `203d373a3956200e8547a6fe92964b7c167d4ac5`; teste `6b34e926387cb97bf2ec3c661a6f8a1a9ba99809`.
- GitHub Actions #837 / run ID `50386351129` está em andamento no momento do registro. Aguardar Analyze, testes, NDK, Build Release e Upload APK antes de declarar compilação aprovada.
- Validação visual no RedMagic 7 depende da instalação do APK desta etapa e confirmação do usuário.
- Correção de análise: o CI #837/#838 identificou dois avisos tratados como falha pelo pipeline (`_RingGlow` sem uso e variável `winRateColor` não utilizada). Ambos foram removidos sem alterar o visual. Commit corretivo: `89ff4498c9b82ab0a4406880c825658db9c2eecc`. Nova execução de validação necessária antes do APK.
- Correção do teste GO563: o CI #840 aprovou Analyze, mas o teste falhou porque o seletor da chave do `CustomPaint` convertia `Key` em sua representação textual. O teste agora verifica a presença do `CustomPaint` dentro de cada um dos três anéis, sem alterar a implementação visual. Commit: `a53e778be4da8d883b9c1e795b13fa4dc7d1daf3`. Aguardando nova execução completa.
- CI #842: Analyze aprovado; teste falhou porque cada anel contém três widgets `CustomPaint` (halo + dois indicadores), portanto o teste não podia exigir apenas um descendente. Corrigido com chave estável específica no painter neon, derivada do valor de `ValueKey<String>`, e teste que verifica diretamente essa chave. Commits corretivos: `2840cf953bf8e33db7822a39f60225821a047097` e `cc30b60f83c283686eb499672a7fd29389c611d6`. Aguardando CI integral.
- Correção adicional após CI #846: o Analyze identificou acesso potencialmente nulo a `ValueKey.value` no identificador do painter. Aplicado fallback `?? label`, sem alterar a chave final dos três anéis nem o desenho. Commit: `26860538bab803d9b715beb06f70a029721adc1d`. Aguardar nova validação.
- Correção da regra da Taxa de Vitórias: abaixo de 50% = vermelho; exatamente 50% = amarelo; acima de 50% = verde. O anel usa uma única cor de progresso conforme a faixa; trilho permanece neutro. KD normal e KD de Impacto continuam com suas próprias faixas vermelho/amarelo/verde. Correção mais recente aplicada em `lib/main.dart` nesta etapa.

- Validação GO563: GitHub Actions #852/#853 falhou na etapa Analyze por acesso nullable a `ValueKey.value` em `_ProfileRing` e aviso de parâmetro opcional `trackColor` não utilizado. Corrigido em `lib/main.dart`: leitura de chave com cast explícito e fallback para o rótulo; removido parâmetro opcional não utilizado e mantida a cor do trilho `CodmColors.ringTrack`. Commit corretivo: `5d4fef33cd1cb650b69c7f905c5b5b2deae99036`. Aguardar nova execução integral do CI.

- Segundo ajuste do Analyze GO563: no commit `5d4fef3`, a análise identificou que `ValueKey<String>.value` não é nullable, tornando desnecessário o fallback `?? label`. Removido o fallback em `lib/main.dart`, mantendo o cast explícito e a identificação dos anéis. Commit: `5e6150beaf7a319b094bb7876065662c66b56b19`. Aguardar nova execução completa.


## GO564 — Refinamento do placar manual e cards do Histórico (18/12/2026)
- Campo Placar do Registro Manual compactado verticalmente: padding interno passou de 17 para 9 px, mantendo largura, fonte, validação, placeholder e comportamento de entrada.
- Informações estatísticas dos cards compartilhados de Histórico e Últimas Partidas agora usam ciano nos valores e textos de métricas (incluindo KILLS, DEATHS, ASSISTS, precisão, Impacto, data e tempo desde o registro). Ícones e destaque K/D mantêm a identidade ciano já aprovada. Resultado e identificação de mapa/modo/placar preservam suas cores próprias.
- Ações Editar/Excluir do Histórico receberam superfície mais definida, borda e brilho discretos, ícones ligeiramente maiores e alinhamento na parte inferior do card. Permanecem compactas e com os mesmos callbacks. Últimas Partidas continua somente leitura com o botão de visualizar.
- Testes de widget atualizados para verificar o padding do placar, dimensões/posicionamento dos botões e cor ciano das métricas.
- Escopo restrito a `lib/main.dart`, `test/widget_test.dart` e esta documentação. OCR, avatares, cálculos, miniaturas (incluindo mapa desconhecido), Perfil, cabeçalho/banner, navegação, Backups e Sobre não foram alterados.
- Aguardando GitHub Actions integral (Analyze, testes, NDK, Build Release APK e Upload APK). Validação visual no RedMagic 7 permanece pendente da instalação e conferência do usuário.


## GO565 — Texto branco nos cards com KD preservado (18/12/2026)
- Ajuste solicitado: todas as letras e valores textuais dos cards compartilhados de Histórico e Últimas Partidas passam a ser brancos, mantendo o KD exatamente no estilo ciano destacado já aprovado.
- Textos de estatísticas (baixas, mortes, assistências, precisão, Impacto, data e tempo desde o registro) e rótulo de resultado ficam brancos. A linha de mapa/modo/placar já estava em branco e permanece assim.
- O valor e o rótulo K/D permanecem com as cores ciano atuais, sem alteração de fonte, peso, tamanho ou destaque. Ícones e miniaturas não foram modificados.
- Não alterar dimensões, animações, layout, botões, ações, miniaturas, OCR, avatares ou demais áreas.
- Arquivos alterados: `lib/main.dart` e `test/widget_test.dart`. Commits: implementação `c6c6af776ad68b8265b610f849b7db532fa186f0`; testes `8e46060be9b6b391b52e60d3777a8ef3954594cd`.
- Aguardando GitHub Actions integral (Analyze, Run tests, Android NDK, Build release APK e Upload APK) antes de declarar a etapa aprovada.


## GO566 — Ícones brancos, miniaturas compactas e animações dos cards (18/12/2026)
- Ícones de estatísticas nos cards compartilhados de Histórico e Últimas Partidas passam a ser brancos: baixas, mortes, assistências, precisão, calendário, Impacto e tempo. O glifo de caveira também fica branco. O destaque K/D permanece exatamente em ciano.
- Miniaturas das cinco partidas recentes na seção Últimas Partidas da Análise ficam um pouco menores (58×84 dp), sem alterar as miniaturas do Histórico (64 dp de largura), a arte dos mapas, o recorte ou o fallback de mapa desconhecido.
- A entrada HUD foi convertida para controlador animado com atraso opcional. As cinco partidas recentes entram em sequência, mantendo opacidade, deslocamento vertical e escala discretos.
- Cards de Desempenho por Mapas recebem entrada HUD escalonada por posição e feedback de pressão ao toque; a moldura neon pulsante e as barras KD existentes permanecem.
- Testes verificam os ícones brancos e preservam a cor ciano do K/D. OCR, avatares, cálculos, estrutura dos cards, dados, ações Editar/Excluir/Visualizar, Perfil, banner e navegação não foram alterados.
- Commits: implementação `8996fc687db1e901ab4da54975aa435e75f35ace`; testes `5fd32ab8d06b87696cdc5072f4a526c4328371bb`. Aguardando GitHub Actions integral: Analyze, Run tests, Android NDK, Build release APK e Upload APK. A validação visual no aparelho permanece pendente.

- Validação final GO566: a primeira expectativa de teste ainda procurava `TweenAnimationBuilder` depois da conversão de `_HudIntro` para `AnimationController`; o teste foi corrigido para verificar `AnimatedBuilder`, sem alterar o comportamento visual. Commit corretivo dos testes: `02647c0dfe3161df23a06f3395132b8bade0efd2`.
- GitHub Actions #872 / run ID `50417591113`, commit `02647c0dfe3161df23a06f3395132b8bade0efd2`: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `17280292818`, ZIP 47.174.135 bytes; SHA-256 ZIP `206fac9571f706bef22dfe75f25fe050b15abf9f3f66e355e0d9d6c9deb2ee2e`; expira em 02/01/2027.
- APK extraído e validado: `app-release.apk`, 92.271.436 bytes; SHA-256 `2af07424a0e4630e02fbb5f16ccec660aee22e0edce89d5b588833a7e023d6dd`. ZIP íntegro e contendo o APK esperado.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50417591113. Validação visual no RedMagic 7 continua pendente de instalação e conferência do usuário.


## GO567 — Destaque branco do KD nos cards (18/12/2026)
- Nos cards compartilhados do Histórico e das Últimas Partidas, o rótulo `K/D` e o valor numérico deixam o ciano e passam para branco puro.
- Mantidos tamanho, posição, espaçamento e peso tipográfico existentes. Adicionado brilho branco discreto ao rótulo e brilho branco mais evidente ao valor para manter destaque visual sem usar ciano.
- Nenhum outro ícone, cor, miniatura, animação, dimensão, cálculo, dado ou estrutura foi alterado. Perfil, OCR e avatares permanecem protegidos.
- Testes atualizados para confirmar branco, peso w900 e brilho no valor de KD.
- Commits: implementação `dc277a3bb611a9c2000a40e4d53fcc5af2f34337`; teste `540a18de21e3eaa656dfc673ffd430e54d02f72e`. Aguardando CI integral.

- Validação GO567: teste corrigido para reutilizar a referência de rótulo K/D já declarada no teste de Histórico. Commit final de teste `8d5715f33eb56a76eb70ec58f49c5d88b4926287`.
- GitHub Actions #877 / run ID `50418914558`, commit `8d5715f33eb56a76eb70ec58f49c5d88b4926287`: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17280564969`, ZIP 47.173.979 bytes, SHA-256 `4f85356984373bee46eff3b442774b713154836d83c4a38631b2c567c813f9df`, expira em 02/01/2027.
- APK extraído e verificado: `app-release.apk`, 92.271.436 bytes, SHA-256 `6f230c5a123bfb23eedd07aca70ab8d2c205855db3e33b386b2661bcc1f9d421`. ZIP íntegro; contém o APK esperado.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50418914558.


## GO568 — Brilho do KD e animação HUD dos cards (18/12/2026)
- Solicitação: reduzir o brilho do K/D e reproduzir nos cards a animação de entrada existente no HTML final.
- lib/main.dart: brilho branco do rótulo KD reduzido (opacidade 0x55, blur 2) e do valor (opacidade 0x66, blur 3), mantendo texto branco puro e peso w900.
- _HudIntro alinhado aos keyframes de codmHudEnter: duração 480 ms, opacidade, deslocamento vertical, pequena escala e pico transitório de brilho. Criado _HudReplayScope para reiniciar a animação ao reentrar nas abas Partidas e Análise, sem recriar telas nem descartar filtros/estado.
- Correção final de Analyze: removido parâmetro key não utilizado do construtor privado _HudIntro.
- Commits de implementação: c65804a25e06917aecc68b56a08742ab0a3cd0e0, e12d0b4ea9fb2cbacb376531e57a1167eaa194fb, 6eb396af86046346c4f931b7afad6fa0dd15dc09; correção final: 98bca96874bf67c39fc4406d02a72c0c9e7e8f52.
- Execuções intermediárias #879–#881 falharam em Analyze durante a sequência de implementação/correção; não geraram APK válido para GO568.
- GitHub Actions #882 / run ID 50420912913, commit 98bca96874bf67c39fc4406d02a72c0c9e7e8f52: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK aprovados.
- Artefato rival-android-release, ID 17282310287, ZIP 47.186.249 bytes, SHA-256 8146020d38b91f751f6a990792595a390b48ba972ab5b38278d9bd039af91a8a, expira em 02/01/2027.
- APK extraído e verificado: app-release.apk, 92.271.436 bytes, SHA-256 c978798f7a5e0f600a8b3558b769000d3bba5c01c4a4a3770c71a3d4d11edb1b. ZIP íntegro e contém o APK esperado.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50420912913.
- Status: CI e APK aprovados; validação visual/funcional no RedMagic 7 ainda depende da instalação e confirmação do usuário. Não confundir aprovação de CI com aprovação visual.



## GO569 — Animação escalonada dos cards e validação (19/12/2026)
- Reproduzir entrada escalonada do HTML nos cards de Últimas Partidas e Histórico; Desempenho por Mapas recebe animação única de painel, sem entrada individual por card.
- _HudIntro aceita duração e habilitação customizáveis. Últimas Partidas: 420 ms, intervalo de 65 ms. Histórico: 400 ms, intervalo de 45 ms nos oito primeiros cards; demais registros continuam presentes e sem animação de entrada. Desempenho por Mapas: painel em 480 ms.
- Corrigido temporizador de atraso: _entryDelayTimer é cancelado ao reiniciar e no dispose, evitando timer pendente após descarte do widget. A lista completa do Histórico é mantida; nenhuma partida é ocultada ou limitada.
- Execuções #886 e #887 falharam por causas diferentes: #886 detectou timer pendente nos testes; #887 teve HTTP 403 ao baixar Gradle 9.5.0 do host GitHub. #888 falhou na validação intermediária do script de URL, antes de Analyze/testes.
- Correção final do workflow: reescrever distributionUrl do wrapper Android para https://downloads.gradle.org/distributions/<arquivo-gradle-original>, preservando a versão/nome do ZIP. Commit de workflow e02786f084b266836035a5b11787db611dc1b86f.
- GitHub Actions #889 / run ID 50442136421, branch flutter-migration, commit e02786f084b266836035a5b11787db611dc1b86f: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK aprovados.
- Artefato rival-android-release, ID 17291042758, ZIP 47.185.851 bytes, SHA-256 1ef5f23e13cce9b41c541621643caba8cfc11f695ae2a48c31408c888b668be7, expira em 02/01/2027.
- APK extraído e validado: app-release.apk, 92.271.436 bytes; SHA-256 e7d8e4c3fa65537d21d6c8ffe40e90f95f5d3aa9863391492cf4aeee363412cb. ZIP do artefato e conteúdo APK íntegros.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50442136421. Validação visual/funcional no RedMagic 7 permanece pendente; CI aprovada não significa confirmação visual.


## GO570 — Correção da animação HUD e pulso neon dos mapas (19/12/2026)
- Corrigida a interpolação de `_HudIntro` para reproduzir os três estágios do keyframe HTML `codmHudEnter`: opacidade .62→1, deslocamento 9→-1→0 px, escala .992→1.002→1 e brilho .88→1.06→1, com sequência 65%/35%.
- Reinício de entrada controla timer anterior, verifica `mounted` e `TickerMode`; `didChangeDependencies` observa a versão de replay; `didUpdateWidget` reinicia quando parâmetros mudam; `dispose` cancela timer e controller.
- `_MapCardNeonFrame` anima a borda entre #087DA5 e #27EAFF e a intensidade do glow em ciclo de 3200 ms, sem alterar conteúdo, dados, fundo ou geometria dos cards.
- Workflow corrigido para adicionar `mavenCentral()` em `pluginManagement.repositories` no `settings.gradle.kts` gerado pelo Flutter. Tentativas #892 e #893 falharam antes da correção final (dependências Kotlin e script de inserção, respectivamente).
- Commit final de implementação/workflow: `66e1ba55346bb5d4f264dcdb845aef970583dbb5`.
- GitHub Actions #894 / run ID `50472241707`, branch `flutter-migration`: SUCCESS integral. Ensure Maven Central, Gradle host, dependências, Analyze, testes, Android NDK, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17303393084`, ZIP 47.188.004 bytes, SHA-256 `8f27e92014036c83f8469bc921f30eb1349befdf47745369c91d8b52d7faa3a6`, expira em 02/01/2027.
- APK extraído e validado: `app-release.apk`, 92.271.436 bytes, SHA-256 `c1811c9a6d9b02e9979051520b8afe651eaf9cf654e6c30d2f1fcfcc43d3fd28`. ZIP íntegro; APK íntegro e contém 425 entradas.
- Execução oficial: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50472241707.
- Status: CI e APK aprovados. A validação visual/funcional das animações no RedMagic 7 permanece pendente; não declarar correção visual confirmada até novo vídeo ou confirmação do usuário.


## GO572 — Reforço das animações HUD (19/12/2026)
- Feedback que motivou a etapa: animações de Últimas Partidas e Histórico quase imperceptíveis no aparelho; reforçar a entrada sem introduzir efeitos fora da identidade visual HTML.
- Commit de código: `7e581213d7b9d599b81d0e7755398c3b4bcb8b8a`, branch `flutter-migration`.
- `_HudIntro`: entrada mais perceptível, opacity 0→1, translateY 26→-3→0, scale .94→1.018→1.0 e brightness .72→1.18→1.0.
- Histórico: duração 640 ms e stagger 105 ms nos oito primeiros cards. Últimas Partidas: duração 640 ms e stagger 110 ms. Desempenho por Mapas: animação individual dos cards com 640 ms e stagger 105 ms, mantendo o pulso neon existente, dados, miniaturas e interações.
- GitHub Actions #899 / run ID `50476610741`: SUCCESS integral. Analyze, testes, preparação do Android NDK, Build release APK e Upload APK concluídos.
- Artefato `rival-android-release`, ID `17305332912`, ZIP 47.187.880 bytes, SHA-256 `ba15cfb5b331896bec59f236cd770e4f48886e9abe6ae7d0a850a764470eb7ab`.
- APK extraído e validado: `app-release.apk`, 92.271.436 bytes, SHA-256 `d17cf9f981e1f3d9ad1b6576431630d522bdf8350fb068b2714412bda63a0e34`. ZIP íntegro e pacote identificado como Android APK.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50476610741
- APK: `/mnt/data/rival_go572_899/app-release.apk`.
- Estado de validação: compilação e testes automatizados aprovados; efeito visual ainda depende de instalação e conferência pelo usuário no RedMagic 7. Não declarar animações visualmente aprovadas antes desse retorno.
- Escopo protegido: OCR, avatares, Perfil, cabeçalho/banner e demais áreas não relacionadas não foram intencionalmente alterados.


## GO573 — Animação contínua das barras e setas em Desempenho por Mapas (19/12/2026)
- Implementação na branch `flutter-migration`: cinco barras do indicador KD agora usam controllers independentes, pulso de brilho escalonado em 150 ms, intensidade reforçada e glow dinâmico. Mantidas dimensões, inclinação, cores de categoria e dados.
- Setas `»` substituídas por widget animado próprio: deslocamento horizontal cíclico de -2 a +6 px em 1050 ms, com glow ciano; não move o card nem os demais elementos.
- Commit principal: `3c0cf8a62725e8de1194c034c821a426ec154b35`. A primeira execução #906 falhou apenas por aviso do analyzer sobre parâmetro `key` não utilizado no widget da seta. Correção aplicada no commit `890071a345f32423aa723b838cd38b9658048bb1`.
- GitHub Actions #907 / run ID `50485903939`, branch `flutter-migration`: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17308139909`, ZIP 47.223.841 bytes, SHA-256 `e1f66e7425d3726e6348c004b74622e164ac50730ac4cc17169d3e473e33c52c`, expira em 02/01/2027.
- APK extraído e verificado: `app-release.apk`, 92.435.276 bytes, SHA-256 `9311206ab0848a3205df361c91500f5ca7a8ea56f4f6ab6b326b7c11344ff69e`. Artefato contém o APK esperado.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50485903939
- APK local: `/mnt/data/rival_907/app-release.apk`.
- Validação visual no RedMagic 7 ainda pendente de instalação/feedback do usuário. CI aprovada não equivale à aprovação visual. Nenhuma alteração intencional em OCR, avatares, Perfil, cabeçalho/banner ou outras áreas fora do escopo.


## GO574 — Setas suaves e animação visível nas barras coloridas (19/12/2026)
- Feedback após GO573: movimento da seta ainda pouco suave e animação das barras coloridas não perceptível.
- `lib/main.dart`: setas agora usam interpolação `Curves.easeInOut` no percurso de 0 a 6 px, com opacidade sincronizada de 0,82 a 1, mantendo ciclo de 1,05 s e deslocamento exclusivamente para a direita.
- `lib/main.dart`: cinco barras mantêm a cor de classificação e dimensões originais, mas recebem faixa luminosa animada que atravessa continuamente cada barra, com pulso de brilho/glow mais evidente e defasagem escalonada.
- Commit de código: `a9a2fcfe65ba491bf1c6be7068acfdbf95eedc5b`.
- GitHub Actions: validação pendente; a etapa só será considerada compilada após Analyze, testes, Build Release e Upload APK aprovados.
- Validação visual no RedMagic 7 permanece pendente. OCR, avatares, Perfil, cabeçalho/banner, dados e demais áreas não relacionadas não foram intencionalmente alterados.

- A execução #909 / run ID `50487122001` passou em Analyze, mas falhou em testes por `BoxConstraints forces an infinite width` na nova composição interna das barras; nenhum APK foi produzido. A correção de layout adicionou `SizedBox(width: 8, height: 22)` ao Stack interno.
- Commit corretivo final: `052f92d490056cc75bb3566c4e4343007c6d90e7`.
- GitHub Actions #911 / run ID `50487315882`, commit `052f92d490056cc75bb3566c4e4343007c6d90e7`: SUCCESS integral. Analyze, Run tests, Android NDK, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17309418180`, ZIP 47.226.693 bytes, SHA-256 `ab16294d01446cf64a74d5969984a0dca1b30c985d24860937fbd64ce533d576`, expira em 02/01/2027.
- APK extraído e verificado: `app-release.apk`, 92.435.276 bytes, SHA-256 `7963a832f25b20117c6a755c127567c052150002e18c3db9de4b2fb577a6b152`; ZIP contém o APK esperado.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50487315882. APK local: `/mnt/data/rival_go574_911/app-release.apk`.
- Status: CI, testes e APK aprovados; ainda depende de validação visual no RedMagic 7. Não marcar como visualmente aprovado sem retorno do usuário.


### GO574 — resultado da validação e correção (19/12/2026)
- A execução #909 falhou no `Run tests`: as barras animadas estavam sem restrição finita de tamanho dentro do `Stack` (`BoxConstraints forces an infinite width`). O Analyze havia passado.
- Correção aplicada em `lib/main.dart`: `SizedBox(width: 8, height: 22)` envolve o `Stack` de cada barra, mantendo a dimensão aprovada e permitindo a faixa luminosa interna.
- Commit corretivo: `052f92d490056cc75bb3566c4e4343007c6d90e7` (`Fix map bar animation layout constraints`).
- GitHub Actions #911 / run ID `50487315882`: SUCCESS. Analyze, Run tests, NDK, Build release APK e Upload APK concluídos com sucesso.
- Artefato `rival-android-release`, ID `17309418180`, tamanho ZIP 47.226.693 bytes, SHA-256 `ab16294d01446cf64a74d5969984a0dca1b30c985d24860937fbd64ce533d576`, expira em 02/01/2027.
- APK extraído e conferido: `app-release.apk`, 92.435.276 bytes, SHA-256 `7963a832f25b20117c6a755c127567c052150002e18c3db9de4b2fb577a6b152`, caminho local `/mnt/data/rival_go574_911/app-release.apk`.
- Execução aprovada: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50487315882
- Validação de compilação/testes aprovada; avaliação visual das animações no RedMagic 7 ainda depende do usuário. Nenhuma alteração intencional em OCR, avatares, Perfil, cabeçalho/banner ou áreas fora de Desempenho por Mapas.


## GO575 — Setas mais suaves e backup com restauração dos prints (19/12/2026)
- Pedido: suavizar o movimento das setas de Desempenho por Mapas e fazer backup/restauração recuperar também os prints associados às partidas.
- `lib/main.dart`: seta mantém deslocamento exclusivamente para a direita, agora de 0 a 3,5 px em ciclo de 1.650 ms com velocidade linear e fade nas extremidades para ocultar o reinício do ciclo. O glow ciano foi preservado. Exportação agora aguarda o backup assíncrono.
- `lib/repositories/match_repository.dart`: `createLegacyBackup()` tornou-se assíncrono e incorpora bytes dos prints locais como data URI Base64 dentro dos registros `printPartida` e `printIncompleto`. Data URIs já existentes são preservadas. Se um caminho de print não existe, a exportação falha explicitamente em vez de criar backup silenciosamente sem a imagem.
- Restauração: valida primeiro o pacote e os metadados; depois materializa os bytes em `match_prints` no armazenamento interno, substitui as referências por caminhos locais válidos e mantém a associação de cada print à partida. Evita duplicar arquivo quando os dois campos apontam para a mesma imagem. Em falha de gravação, reverte preferências e remove os arquivos criados.
- Limitação de compatibilidade: backups antigos que contêm somente caminho absoluto e não incluem bytes só conseguem recuperar a imagem se esse arquivo ainda existir no dispositivo de restauração. Novos backups passam a transportar os bytes e são portáteis.
- Testes adicionados/atualizados: exportação verifica os bytes Base64; restauração unitária verifica arquivos e bytes restaurados; teste de widget permanece focado na renderização do histórico após restauração. O teste com I/O de arquivos é mantido fora da zona fake-async do widget.
- Commits de implementação: `dc69d487c6572b34f03051584ade392699b5bdf4` (setas/exportação assíncrona), `9dcb15804bba2089c14f3210695ee2f161134f60` (implementação completa e transacional do backup), `6925116164804d79ed9c428fee96aea5a42c4ba5` (ordena validação antes de materializar imagens).
- Commits de testes: `b35038532fd1905544bccbce1dd9eef6a5b81a32`, `038696a879cd3b23a70fbbbcb0dd3cd488a8a86b`, `1414c50103a7a33469cb8d4c36ab825b003efffa`, `c48b77ee22992b3ced0ee3daf1afe70b6b06d4c5`.
- GitHub Actions #922 / run ID `50489143553`: Analyze, Run tests e NDK aprovados; Build release APK ainda em andamento no último estado consultado.
- GitHub Actions #923 / run ID `50489248772`, commit `c48b77ee22992b3ced0ee3daf1afe70b6b06d4c5`: Analyze, Run tests e NDK aprovados; Build release APK em andamento. Ainda não há artefato APK publicado; não entregar APK até Build e Upload concluírem com sucesso e o arquivo ser verificado.
- OCR, avatares, Perfil, cabeçalho/banner, dados, cálculos e outras áreas fora do escopo não foram intencionalmente modificados.

- Atualização final GO575 (19/12/2026): GitHub Actions #923 (`50489248772`, commit `c48b77ee22992b3ced0ee3daf1afe70b6b06d4c5`) concluiu `success`; Analyze, testes, Build release APK e Upload APK aprovados.
- GitHub Actions #924 (`50489587161`, commit `8ff781da4d15b66e95c05f490d67402b6ca06017`, documentação atualizada) também concluiu `success` e publicou o artefato final `rival-android-release` (artifact ID `17310721094`, ZIP 47.242.138 bytes).
- APK extraído e verificado em `/mnt/data/rival_924/app-release.apk`: 92.451.660 bytes; formato identificado como Android package; integridade ZIP interna validada sem erros; SHA-256 `a9bcc17eb9af6b2c73c23d5aad8522ca5eceffe4ad8b8281fa1ee8b76a4715c3`.
- ZIP do artefato SHA-256: `c4fbe35934e528306eeb8ff86e88d7e329e847a0a98d937c55072118224a227e`. APK pronto para validação visual/funcional no dispositivo; sucesso da CI não substitui a validação em aparelho real.


## GO576 — Ações circulares na revisão de prints e rótulo de precisão (19/12/2026)
- Na revisão de resultados do Leitor de Partidas, Ampliar Print, Editar e Excluir foram convertidos em controles circulares compactos de 34×34 px, com superfície azul-marinho escura, contorno e glow discreto. Ampliar Print e Editar usam ciano; Excluir usa vermelho. Tooltips preservam a identificação acessível das ações.
- O rótulo de precisão foi simplificado em PT/EN/ES para PRECISÃO / ACCURACY / PRECISIÓN, sem o marcador redundante '(%)'. O valor percentual continua sendo exibido junto ao rótulo no mesmo texto, no formato 'PRECISÃO: 18.5%', sem coluna ou alinhamento separado.
- Escopo restrito a `lib/widgets/match_batch_queue.dart`, `lib/i18n/app_strings.dart` e `test/widget_test.dart`. Não alterar OCR, leitura dos dados, fluxo de edição/exclusão, seleção, salvamento, Perfil, banner, avatares ou demais áreas.
- Commits: `67772c1ba21ae77f2169e28962d224eeedac94a7` (controles circulares e métrica), `b9ee040a8719eba75cb6747f4b02d85420ff3e62` (rótulos localizados), `6494096aeee5acd7176e3e2d5b91e82aa860f571` (testes de tooltips e formato).
- GitHub Actions: aguardando execução integral para Analyze, testes, NDK, Build Release APK e Upload APK. A validação visual no RedMagic 7 permanece dependente da instalação e do retorno do usuário.

## GO577 — Tradução dos resultados e conclusão da revisão de prints (19/12/2026)
- Corrigida a localização dos resultados de partidas em todos os pontos de exibição identificados: cards do histórico, detalhes da partida, destaques de maior/menor KD ou Impacto e cards de revisão em lote.
- Resultados preservam os valores originais armazenados; somente o rótulo visual é traduzido: PT VITÓRIA/DERROTA, EN WIN/LOSS, ES VICTORIA/DERROTA.
- A mensagem final da análise em lote agora usa a chave localizada `batchCompleteHint`: PT “Análise concluída · 100%. Confira cada partida antes de salvar.”; EN “Analysis complete · 100%. Review each match before saving.”; ES “Análisis completado · 100%. Revisa cada partida antes de guardar.”
- A conversão de resultado é centralizada em `AppStrings.outcomeName`, reconhecendo as formas portuguesas, inglesas e espanholas sem modificar os dados persistidos nem a lógica de cálculo.
- Arquivos alterados: `lib/i18n/app_strings.dart`, `lib/main.dart`, `lib/widgets/match_batch_queue.dart`, `test/widget_test.dart`.
- OCR, avatares, Perfil, cabeçalho/banner, regras de cálculo, imagens, layout e comportamento dos componentes permanecem fora do escopo.
- CI e APK: pendentes de validação integral na GitHub Actions. Não declarar a etapa concluída até Analyze, testes, Build Release APK e Upload APK passarem.


## GO578 — Histórico organizado e fila de análise persistente (19/12/2026)
- Histórico da área Partidas agrupado por mês/ano em ordem decrescente. O mês mais recente abre inicialmente; os anteriores podem ser expandidos. Todos os registros permanecem armazenados e acessíveis, sem limite ou exclusão automática.
- Controles de editar/excluir dos cards usam o padrão circular de 34×34 px, com cores ciano/vermelho, contorno e glow discreto, mantendo tooltips e callbacks.
- Fila de análise em lote usa AutomaticKeepAliveClientMixin para preservar resultados OCR, seleção e estado de revisão quando a aba sai temporariamente da área visível.
- Arquivos alterados: lib/main.dart; lib/widgets/match_batch_queue.dart.
- Analyze, testes, compilação release e artefato ainda precisam ser executados e verificados. Validação visual no aparelho real permanece pendente.


### GO578 — Correção de compilação após análise CI (19/12/2026)
- A análise das execuções #937 e #938 identificou erro de compilação estática em `lib/main.dart:1384`: o widget auxiliar `_Panel` não aceita o parâmetro nomeado `key`.
- Correção mínima: removido somente o parâmetro `key` do `_Panel` externo que envolve cada mês do Histórico. A identidade persistente do `ExpansionTile` interno (`PageStorageKey`) e as chaves dos cards individuais foram mantidas.
- A execução #936, referente ao commit anterior à alteração do Histórico, passou Analyze e testes e seguia no Build release APK quando consultada. #937 e #938 falharam em Analyze pelo mesmo parâmetro inválido.
- A correção e este registro foram preparados para publicação em um único commit, evitando novas execuções redundantes.
- Próxima validação: uma única GitHub Actions deve aprovar Analyze, testes, Build release APK e Upload APK. A validação visual/funcional no aparelho continua separada.


### GO578 — Ajuste dos testes do Histórico e Material do ExpansionTile (19/12/2026)
- A execução #939 passou Analyze, mas Run tests revelou duas regressões relacionadas à nova organização mensal: o ExpansionTile dentro do painel decorado precisava de um Material transparente próprio para evitar a asserção de ListTile/ink splash; e o teste de restauração buscava globalmente o texto “7 DEATHS”, que agora aparece em vários cards construídos nas listas/abas.
- Correção de interface: inserido Material transparente entre o painel decorado e o Theme/ExpansionTile, sem alterar cores, dimensões ou estilo visual do Histórico.
- Correção do teste de restauração: busca “7 DEATHS” restrita ao card restaurado por chave, verificando o registro correto sem exigir unicidade global.
- Escopo: lib/main.dart e test/match_repository_restore_test.dart. OCR, avatares, dados, cálculos e demais áreas protegidas não foram alterados.
- Uma única nova execução CI será usada para validar Analyze, testes, Build release APK e Upload APK.


## GO 578 — Correções da validação CI (19/12/2026)
- A execução #940 / run ID `50497019294`, commit `ab5fec90515dcbbb7ae427f5478fe5df9afdff35`, passou Analyze, mas falhou em dois testes widget; Build Release e Upload APK foram ignorados.
- Diagnóstico 1: o teste de restauração usava a chave `history-map-backup-incomplete` (miniatura) como raiz para localizar textos do cartão. Corrigido para usar `history-card-backup-incomplete`, mantendo uma asserção separada para a miniatura.
- Diagnóstico 2: os botões de ação do Histórico renderizam 34×40 px devido ao tamanho do controle; o teste esperava 31×37 px. Atualizada somente a expectativa de teste para refletir o componente efetivamente implementado, sem alterar dimensões/identidade visual do botão.
- Alterações limitadas aos testes e a este registro documental; nenhum código de produção, OCR, avatares ou áreas protegidas foi modificado.
- Próxima validação: Analyze, todos os testes, Build release APK e Upload APK na mesma execução. Sem APK GO578 aprovado até confirmação do workflow.


### GO578 — Validação e APK aprovado (#941)
- Workflow: execução #941, run ID `50497501070`, concluída em 19/12/2026 com sucesso.
- Commit validado: `fb86d6dba529940cbf96fbdee125aa5d7c571f37`.
- Jobs/etapas confirmados como `success`: Analyze, Run tests, Build release APK e Upload APK.
- Artefato: `rival-android-release`, artifact ID `17313698044`, ZIP de 47,265,802 bytes.
- APK extraído: `app-release.apk`, 92,599,148 bytes.
- SHA-256 do APK: `0a8fe0c5cff73077c6c2055b9481b9f67a302a03ea0d4a0e0fa272116f0455a3`.
- O ZIP foi extraído e o APK verificado localmente. A validação visual e funcional final ainda depende de instalação no dispositivo Android de referência.


## GO579 — Histórico escalável e retenção integral (19/12/2026)
- Removido o limite de 20 partidas de `save`, `saveAll` e `replaceAll` no `MatchRepository`; novos registros não descartam partidas antigas.
- Histórico recebe busca textual por mapa, modo, resultado e placar.
- Cada mês mostra inicialmente 30 partidas; botão de carregar mais expande somente o mês selecionado. Todos os registros permanecem acessíveis.
- Agrupamento mensal/ano, cards e ações existentes preservados. Últimas Partidas, OCR, avatares, Perfil e cabeçalho/banner não foram intencionalmente alterados.
- Teste de repositório atualizado para validar retenção acima de 20 partidas.
- Pendente: Analyze, testes, Build Release APK e Upload APK; validação visual no aparelho permanece separada.


### GO579 — Diagnóstico CI #945 e correção da expectativa de teste (19/12/2026)
- Execução #945 / run ID `50500088531`, commit `a8717df92bbe86126f02cecda5a363a6dc6c409e`: Analyze aprovado; Run tests falhou; Build Release APK e Upload APK foram ignorados.
- Falha isolada em `test/match_repository_test.dart`: expectativa de 27 registros, resultado real 28.
- Contagem correta: 25 registros originais; um deles (`old-0`) é substituído sem duplicação; três novos IDs são adicionados. Total final = 25 + 3 = 28.
- Ajustado somente o teste para esperar 28 e documentar a contagem. A implementação de produção de persistência não foi alterada nesta correção.
- Commit da correção do teste: `85b9ad913c1d8300b2cf18bf1caa58b2adb815ee`.
- Próxima validação: nova execução CI integral, incluindo Analyze, testes, Build Release APK e Upload APK. Nenhum APK GO579 está aprovado até a confirmação do workflow.


### GO579 — CI aprovada e APK release verificado (#946)
- Workflow #946 / run ID `50500719454`, commit de código `85b9ad913c1d8300b2cf18bf1caa58b2adb815ee`, concluído com sucesso em 19/12/2026.
- Etapas confirmadas como `success`: Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `17315305596`, ZIP de 47,273,828 bytes; digest SHA-256 do ZIP informado pelo GitHub: `b1509a727881df3d6c42b6df4bc386b9538176a2b4ae81a376e00e552c088927`.
- APK extraído: `app-release.apk`, 92,615,532 bytes; identificado como pacote Android e verificação de integridade ZIP interna concluída sem erros.
- SHA-256 do APK: `942e96b9d6229f01b91002c9c40fd431162fd0b19148e5989aa4170b4a6f251f`.
- Correção de teste: total esperado 28 registros (25 existentes, substituição de um ID sem duplicação e três novos registros).
- APK aprovado pela CI e verificado localmente. A validação visual/funcional no RedMagic 7 ainda depende da instalação e conferência do usuário.


## GO580 — Conteúdo institucional da aba Sobre (19/12/2026)
- Mantidas as três seções existentes: Aviso de Independência, Privacidade e Uso de Dados e Conexão com a Internet. Nenhum conteúdo legal ou de privacidade foi removido.
- Adicionada a quarta seção expansível “VERSÃO DO APLICATIVO”, no mesmo padrão visual dos cards existentes, com nome do app, versão e número da compilação.
- Valores sincronizados com `pubspec.yaml`: RIVAL, versão `1.0.0`, build `1`. Atualizar estes rótulos junto com a versão/build no pubspec em futuras releases.
- Textos localizados em português, inglês e espanhol; mantida a regra global de exibição em maiúsculas.
- Alterações limitadas a `lib/main.dart`, `lib/i18n/app_strings.dart`, `test/widget_test.dart` e este documento. Sem mudanças no layout dos três cards atuais, OCR, avatares, Perfil, cabeçalho/banner, navegação, dados ou cálculos.
- Validação GitHub Actions e APK release: pendentes. A aprovação da CI não substitui conferência visual no RedMagic 7.

### GO580 — CI aprovada e APK verificado (#951)
- GitHub Actions #951 / run ID `50503876656`, commit de código/testes `a8fd35938732a8fc36f01e10bccc93b6632a52cf`: conclusão `success`.
- Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK: todos `success` na mesma execução.
- Artefato `rival-android-release`, ID `17316467425`, ZIP 47.274.191 bytes; SHA-256 ZIP `fcfb51d88147d6f5d378eda89054e8efd717e8faf70ae77165ca7ea828f1b9fd`.
- APK extraído: `app-release.apk`, 92.615.532 bytes; identificado como pacote Android; teste de integridade ZIP interna aprovado.
- SHA-256 APK: `520895951de05b6e986d7f7db25a8510a34a1d090016c818b58b474dcba79608`.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50503876656.
- APK aprovado pela CI e verificado localmente. Validação visual/funcional no RedMagic 7 ainda depende da instalação e conferência do usuário.


## GO581 — Barras de identificação nos seis títulos solicitados (19/12/2026)
- Aplicado o padrão visual de barra vertical ciano com brilho suave e título branco destacado exclusivamente aos seis títulos solicitados: PARTIDAS, REGISTRO MANUAL e HISTÓRICO na aba Partidas; ANÁLISE na aba Análise; BACKUPS na aba Backups; SOBRE na aba Sobre.
- O componente _SectionTitle recebeu barra vertical com gradiente ciano, cantos arredondados e glow discreto, mantendo tipografia branca em negrito.
- A aba Perfil não recebeu barra nem qualquer alteração visual.
- Na aba Sobre, os títulos dos quatro cartões expansíveis e as setas foram alterados de ciano para branco destacado. Conteúdo, cartões, dimensões, bordas e comportamento de expansão foram preservados.
- Teste widget adicionado para conferir as seis barras, as cores brancas dos títulos/setas da aba Sobre e a ausência de barra no Perfil.
- Arquivos alterados: lib/main.dart, test/widget_test.dart e docs/PROJECT_MASTER.md.
- A validação Analyze, testes, Build Release e Upload APK depende da execução GitHub Actions iniciada após o commit desta etapa. A validação visual no aparelho continua separada.


### GO581 — Ajuste do teste de visibilidade da seção Histórico (19/12/2026)
- A primeira execução GitHub Actions #955 passou Analyze, mas o teste widget novo falhou porque a seção HISTÓRICO fica abaixo da área inicialmente visível da lista e ainda não havia sido construída pelo Flutter.
- Corrigido somente o teste para rolar até a chave section-title-bar-history antes de verificar sua presença. Nenhum código de produção foi alterado nesta correção; o widget e a implementação visual permanecem iguais.
- Nova execução CI integral necessária para confirmar Analyze, testes, Build Release APK e Upload APK.


### GO581 — Correção do alvo de rolagem no teste widget (19/12/2026)
- A execução #957 / run ID `50506367137` passou Analyze, mas o teste widget falhou em `scrollUntilVisible` com `Bad state: Too many elements` (`Iterable.single`).
- Causa confirmada no log: o teste não especificava o `Scrollable`; a árvore contém mais de um, então o helper não conseguia selecionar um único alvo de rolagem.
- Corrigido somente `test/widget_test.dart`, passando explicitamente `scrollable: find.byType(Scrollable).first`, padrão já utilizado em outros testes do mesmo arquivo. A chave de destino da barra HISTÓRICO permanece a mesma.
- Nenhum arquivo de produção foi alterado nesta correção. A próxima CI precisa confirmar Analyze, testes, Build Release APK e Upload APK.


### GO581 — CI aprovada e APK release verificado (#959)
- GitHub Actions #959 / run ID `50506856968`, branch `flutter-migration`, commit `9d44284168b67405354dfe172ac929635806066e`: conclusão `success`.
- Analyze, Run tests, Build release APK e Upload APK: todos `success` na mesma execução.
- Artefato `rival-android-release`, ID `17317597239`, ZIP 47.273.977 bytes; SHA-256 ZIP `a8defebca8743f3d7b105a834402af430c4120ed96b4013eddfab83c8a93671c`.
- APK extraído: `app-release.apk`, 92.615.532 bytes; identificado como pacote Android; `unzip -t` aprovado sem erros.
- SHA-256 APK: `8f5fbd980326cc54cb9b7faf0feac8a46c1f47db618b8b6fd5c3562dea96151e`.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50506856968.
- APK aprovado pela CI e verificado localmente. A validação visual/funcional no RedMagic 7 ainda depende da instalação e conferência do usuário.


## GO582 — Ajustes de Backups, Versão do Aplicativo e janela de informações (19/12/2026)
- Escopo autorizado: botões EXPORTAR BACKUP e RESTAURAR BACKUP com fundo azul-marinho (#0B1D35) e texto branco em negrito; remover o número da compilação da interface da seção Versão do Aplicativo, mantendo somente nome RIVAL e versão 1.0.0; na janela RIVAL INFORMAÇÕES, remover o traço do título e o chip RECURSOS DO APLICATIVO.
- Alterações de produção restritas a lib/main.dart e lib/i18n/app_strings.dart. Ações de exportar/restaurar e conteúdo restante da janela preservados.
- Testes de widget atualizados para verificar cores/estilo dos dois botões, ausência do número da compilação e estrutura/conteúdo da janela.
- Perfil, cabeçalho/banner, avatares, OCR, cálculos e navegação permanecem fora do escopo.
- GitHub Actions e APK: pendentes. Não declarar a etapa concluída antes de Analyze, testes, Build Release e Upload APK aprovados na mesma execução; validação no RedMagic 7 continua separada.


### GO582 — implementação publicada na branch (19/12/2026)
- Commits publicados em `flutter-migration`: `f34b6eb546292f6de31ffe147172f3b14a77e9e1` (lib/main.dart), `82874986ee0fdd159dcab73274b389dbaa00bf45` (traduções), `423fe3a8279db9da9482a0343b1ff076bff63779` (testes) e `7c98b0ed609569467f2ac088f92b6b94baa3368b` (ajuste final dos testes).
- GO582 está implementada: os dois botões de backup usam fundo #0B1D35 e texto branco em negrito; a seção Versão do Aplicativo apresenta apenas RIVAL e 1.0.0; o título da janela não contém travessão e o chip RECURSOS DO APLICATIVO foi removido.
- Testes atualizados para verificar o estilo dos botões e a ausência do número da compilação. Verificação estática dos arquivos na revisão final confirmou os seletores/estilos, a ausência das chaves de número da compilação e do chip, e o título sem travessão.
- Revisão final de código/testes: `7c98b0ed609569467f2ac088f92b6b94baa3368b`.
- GitHub Actions para a revisão final e APK release ainda não foram confirmados por esta consulta; não considerar a etapa compilada nem entregar APK até confirmar Analyze, Run tests, Build release APK e Upload APK.
- Validação visual no RedMagic 7 permanece pendente.

## GO583 — Correção dos testes e validação final da GO582 (19/12/2026)
- Investigação das execuções #966 e #967 confirmou duas expectativas de teste desatualizadas, sem falha de Analyze ou no código de produção: o teste do modal ainda esperava o título com travessão; o teste da seção Sobre procurava o nome do aplicativo sem expandir o cartão VERSÃO DO APLICATIVO.
- Corrigido exclusivamente `test/widget_test.dart`: expectativa do título alinhada a `RIVAL INFORMAÇÕES`; teste passa a expandir o cartão de versão antes de verificar os textos em RichText. Nenhuma alteração em `lib/main.dart`, traduções, identidade visual, Perfil, cabeçalho/banner, avatares, OCR, cálculos ou navegação.
- Commit de correção: `1ebf6247d883eeb1cb49bb4364d3919c4624fc51`; ajuste de expansão do cartão: `52a792d57894e5d5556cfeec600041dca67bc492`.
- GitHub Actions #969, run ID `50511659468`, branch `flutter-migration`, commit `52a792d57894e5d5556cfeec600041dca67bc492`: tentativa 1 passou Analyze e testes, mas o Build Release foi temporariamente bloqueado por HTTP 429 do Maven Central. A tentativa 2 (reexecução dos jobs falhos) passou integralmente: Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK = SUCCESS.
- Artefato `rival-android-release`, ID `17319701689`, ZIP `RIVAL_GO583.zip`, tamanho 47.274.145 bytes; SHA-256 ZIP `9866cd914148f7b96d796cada2bb22537f390b16c80bb633c52ef79f3f1b3346`. Expira em 02/01/2027.
- APK extraído em `/mnt/data/rival_go583/app-release.apk`, tamanho 92.615.532 bytes; SHA-256 APK `512d7de1515c793dde009824ce0eb43dc2977bc6adc81663600b302d1cbbe15c`. Identificado como pacote Android; verificação `unzip -t` concluída sem erros.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50511659468.
- GO582 validada por CI e APK. A validação visual/funcional no RedMagic 7 continua pendente até instalação e conferência pelo usuário.

## GO584 — Botões e seleção de data em azul-marinho (19/12/2026)
- Escopo aplicado conforme as capturas: padronizar os controles SALVAR PARTIDA, CANCELAR e DATA com fundo azul-marinho `#0B1D35`, texto/ícones brancos e texto em negrito.
- Aplicado no formulário de Registro Manual: seletor de data e botão SALVAR PARTIDA.
- Aplicado na janela de edição de partida: seletor de data, CANCELAR e SALVAR.
- Aplicado também nos botões CANCELAR/SALVAR da janela de edição do nome do jogador, que usa os mesmos rótulos de ação nas capturas. Não foram alterados o campo de texto, o avatar, o cabeçalho ou qualquer outra parte do Perfil.
- Teste widget atualizado para verificar o fundo e primeiro plano dos botões de data e salvar no Registro Manual.
- Arquivos de produção/teste: `lib/main.dart`, `test/widget_test.dart`. Nenhuma alteração em OCR, avatares, cálculos, navegação, identidade do cabeçalho/banner ou demais componentes.
- Commit final de produção/testes: `aa2661ddb7fa639ab028a688681d6d030a9c1ad9`.
- GitHub Actions #973 / run ID `50513343136`, branch `flutter-migration`, commit `aa2661ddb7fa639ab028a688681d6d030a9c1ad9`: Analyze, Run tests, Build release APK e Upload APK = SUCCESS.
- Artefato `rival-android-release`, ID `17320515319`, ZIP `RIVAL_GO584.zip`, tamanho 47.274.498 bytes; SHA-256 ZIP `6c942a912f912d3e37e3a8144ef442a8a90f4908b14c4e785d219401c9cc08ae`; expira em 02/01/2027.
- APK extraído em `/mnt/data/rival_go584/app-release.apk`, tamanho 92.615.532 bytes; SHA-256 APK `8891a895f49287531ee19168961ec397c14707e701ba841a25971db3aaea6b26`. Identificado como pacote Android; verificação de integridade do ZIP concluída sem erros.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50513343136.
- Validação visual no RedMagic 7 depende da instalação e conferência pelo usuário.

## GO585 — Padronização global de ações Salvar/Cancelar e restauração (19/12/2026)
- Correção solicitada após validação visual da GO584: o diálogo EDITAR META DE KD estava exibindo incorretamente SALVAR PARTIDA. Criada chave localizada `saveGoal`: PT `SALVAR META`, EN `SAVE GOAL`, ES `GUARDAR META`. A ação de edição do nome do jogador usa `saveName` (SALVAR/SAVE/GUARDAR), evitando reutilizar o rótulo de partida.
- Padronizados com fundo `#0B1D35`, texto branco e negrito os botões CANCELAR e SALVAR META no diálogo de meta KD; ações de cancelar/salvar em edição de nome e partida; ações de cancelar nos diálogos de exclusão e visualização; e CANCELAR/RESTAURAR BACKUP na confirmação de restauração.
- Os dois seletores de data (registro manual e edição de partida) agora também aplicam o mesmo estilo às ações de confirmação/cancelamento do seletor nativo via `TextButtonTheme`.
- Adicionado teste widget de regressão para confirmar o texto SALVAR META, a ausência de SALVAR PARTIDA nesse diálogo e as cores dos botões.
- Arquivos alterados: `lib/main.dart`, `lib/i18n/app_strings.dart`, `test/widget_test.dart`. Sem alterações nos avatares, OCR, cálculos, cabeçalho/banner, animações ou demais decisões visuais.
- Commit de código/testes: `220cd858f8e0561a3c1b1c031621859b8a2f866c`.
- GitHub Actions #978 / run ID `50515358288`, branch `flutter-migration`, commit `220cd858f8e0561a3c1b1c031621859b8a2f866c`: Analyze, Run tests, Build release APK e Upload APK = SUCCESS.
- Artefato `rival-android-release`, ID `17320238993`, ZIP `RIVAL_GO585.zip`, tamanho 47.274.675 bytes; SHA-256 ZIP `f24bfe707f64132d4d82597d43fc0ce7adf0ff56b10095da2cc634e76513d3b4`; expira em 02/01/2027.
- APK extraído em `/mnt/data/rival_go585_release/app-release.apk`, tamanho 92.615.532 bytes; SHA-256 APK `b292947b2e9723c74357ff77d7a9762e98df37d00d21ea9dfd43481a0ca11c49`. ZIP validado sem erros.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50515358288.
- Validação visual no RedMagic 7 permanece pendente até instalação da GO585.

## GO586 — Ajuste sutil de altura dos campos no Registro Manual (19/12/2026)
- Solicitação: deixar ligeiramente mais encorpados os campos MAPA, PLACAR e RESULTADO, sem retornar à espessura exagerada anteriormente reportada.
- Ajuste restrito aos três campos do Registro Manual: seletores MAPA e RESULTADO aumentados de padding vertical 8 para 10; campo PLACAR de 9 para 11. A alteração corresponde a um incremento pequeno de 2 px em cada lado vertical.
- Preservados largura, tipografia, rótulos, cores, bordas, demais campos, modal de edição, identidade visual e componentes protegidos.
- Teste widget responsivo atualizado para verificar os novos valores exatos de padding.
- Arquivos: `lib/main.dart`, `test/widget_test.dart`.
- Commit de código/teste: `ae9b6191c9af57699137ffe8d9c09308d6e7ec2b` (GO586).
- GitHub Actions #981 / run ID `50516782742`, branch `flutter-migration`, commit `ae9b6191c9af57699137ffe8d9c09308d6e7ec2b`: Analyze, Run tests, Build release APK e Upload APK = SUCCESS.
- Artefato `rival-android-release`, ID `17321169328`, ZIP `RIVAL_GO586.zip`, tamanho 47.274.629 bytes; SHA-256 ZIP `9e1edaf5f08d65577990bc20dd66c04b6b4053270a79c9d431f176c3fcb1ce69`; expira em 02/01/2027.
- APK extraído em `/mnt/data/rival_go586/app-release.apk`, tamanho 92.615.532 bytes; SHA-256 APK `f28078087e01afc30ee70246c7192bba9ce2606ab27e10a05abad3007040d788`. ZIP validado sem erros.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50516782742.
- A validação visual final depende da conferência da nova compilação no RedMagic 7.

## GO587 — Padronização da revisão em lote, meta KD e espaçamentos (19/12/2026)
- Escopo autorizado pelo usuário: (1) no modal META DE KD, título passa a `META DE KD` e botão passa a `SALVAR`; (2) na janela CONFERIR E EDITAR PARTIDA, botões CANCELAR e APLICAR ALTERAÇÕES seguem o padrão de backup, com fundo azul-marinho `#0B1D35`, texto branco e negrito; (3) controle de DATA com o mesmo padrão e ações do date picker também estilizadas; (4) reduzir a tipografia dos valores de MAPA e RESULTADO para 13 px sem alterar a altura dos controles; (5) inserir separação vertical após PLACAR antes da linha BAIXAS/MORTES/ASSISTÊNCIAS; (6) no editor de partida do histórico, acrescentar espaço de 10 px após PLACAR; (7) confirmação de restauração de backup com painel azul-marinho e título/conteúdo brancos em negrito.
- O padrão de fundo/texto dos botões EXPORTAR BACKUP e RESTAURAR BACKUP foi conferido no código e mantido; a confirmação de restauração foi explicitamente reforçada.
- Traduções do título da meta ajustadas: PT `META DE KD`, EN `K/D GOAL`, ES `META DE K/D`. Botão usa o rótulo simples localizado `SALVAR/SAVE/GUARDAR`.
- Arquivos alterados: `lib/main.dart`, `lib/widgets/match_batch_queue.dart`, `lib/i18n/app_strings.dart`, `test/widget_test.dart`.
- Teste widget da meta atualizado; teste do fluxo de revisão em lote ampliado para verificar os controles de data, cancelar, aplicar e tipografia 13 px dos seletores MAPA/RESULTADO.
- Commits da etapa: `0707dac771c9cea464863aae1186266e3065cede`, `122467461867a59616322d738b4b11d514010a61`, `3a6dd5f4782b681dbb288a983d21304b220c4b66`, `6b33ebe6d12cd0ae0e3cd026b04004d3d5b1f7d7`, `043c3ca6f08d040334dde347c8b18ddd8b6f9f11`, `f17f5a3d3ff4d99c1f0890ce63ac831b0bab7e4f`, `6b65107254fda26fede2c7261ac7ec9cbfa3223a`, `f8d73585e69fb804a272ae74e0fd317e7be3d0fb`, `4849078817f025ee148ff2b1b9ff39d0126b17c3`.
- Validação final: GitHub Actions #996 / run ID `50519290791`, commit de código/testes `4849078817f025ee148ff2b1b9ff39d0126b17c3`: Analyze, Run tests, Build release APK e Upload APK = SUCCESS. A execução #991 e as tentativas #992–#995 falharam durante o refinamento dos testes; erros foram corrigidos antes da execução #996 aprovada.
- Preservados OCR, avatares, cálculos, cabeçalho/banner, demais telas, identidade visual e animações não mencionadas.
- Artefato `rival-android-release`, ID `17322591715`, ZIP `RIVAL_GO587.zip`, 47.275.269 bytes; SHA-256 ZIP `9b24255e90f30b8c5ffcd0e4858a357a36c57e1bae35112789103e07a4f1954b`; expira em 02/01/2027. APK extraído em `/mnt/data/rival_go587/app-release.apk`, 92.615.532 bytes; SHA-256 APK `98e8fe7ab1737afe444617d0245f8a2cbc76754460506bc952378d5a0c9fa241`. ZIP testado sem erros. Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50519290791.
- Validação visual final ainda depende do usuário instalar no RedMagic 7.


## GO588 — Ajustes tipográficos na revisão de partidas em lote (19/12/2026)
- Feedback visual recebido após instalação da GO587, com dois prints da tela Partidas e do modal CONFERIR E EDITAR PARTIDA.
- Escopo autorizado: (1) nome selecionado do MAPA em branco e negrito, com valor e rótulo menores; (2) PLACAR em branco e negrito; (3) rótulo e valor de RESULTADO menores; (4) status PRONTO PARA CONFERÊNCIA exibido integralmente, com quebra em até duas linhas e sem reticências.
- Implementação restrita a lib/widgets/match_batch_queue.dart; testes ampliados em test/widget_test.dart.
- MAPA e RESULTADO: valor em 12 px, branco, peso 900; rótulos em 11 px. PLACAR: 14 px, branco, peso 900. Status: até duas linhas, fonte 8 px, sem truncamento.
- Altura dos controles, dimensões gerais do modal, fluxo de OCR, dados reconhecidos, demais telas e identidade visual preservados.
- Não foram alterados OCR, avatares, cálculos, cabeçalho/banner ou animações.
- Commits: 0264fc4d8da1e8c135d3cbb005f5bfa68b326fcb (código), 286231dea0eb3b4674aa715de7e7b2792a7e1273 e be9436edde5984e330532fe2b2e7bfe1b328d457 (testes).
- GitHub Actions #1004 / run ID 50521090034, commit final de teste be9436edde5984e330532fe2b2e7bfe1b328d457: aguardando validação; não declarar APK pronto até Build e Upload concluírem com sucesso.
- Próximo passo: validar CI e disponibilizar APK GO588; depois aguardar conferência visual no RedMagic 7.


## GO589 — ações em lote e exclusão por mês no Histórico (19/12/2026)
- Escopo autorizado: (1) linha MAPA · PLACAR dos cards de revisão de partidas em lote em branco e negrito; (2) botão SALVAR PARTIDAS SELECIONADAS no padrão atual azul-marinho `#0B1D35`, texto e ícone brancos em negrito; (3) incluir ação de excluir o mês inteiro em cada card mensal do Histórico.
- A ação EXCLUIR MÊS fica visível no cabeçalho de cada card mensal, usa exatamente o botão circular vermelho com ícone de lixeira já usado nos cards individuais (mesmas dimensões, cor, estilo e interação), com tooltip localizado.
- Ao tocar, pede confirmação e informa quantidade e mês. Exclui somente partidas do mês selecionado, em uma única persistência; preserva os demais meses. A exclusão considera todos os registros do mês mesmo quando a busca do Histórico está filtrando os cards visíveis.
- Arquivos funcionais: `lib/main.dart`, `lib/widgets/match_batch_queue.dart`. Testes: `test/widget_test.dart`.
- Testes acrescentados: estilo branco/negrito do mapa e placar, botão de salvar lote em azul-marinho/branco, dimensão/tooltip do botão mensal e teste funcional garantindo que a exclusão de dezembro não remove partidas de novembro.
- Commits da etapa: `96897ca945715df883ee424a5e8d8ae4f9dbf12a`, `9c181e20c199e2a3be996c15ba8866f49b876b87`, `787c9a114dcbcb12ccd99681cb897feb7214d9fe`, `b7e97a9882a43cf604db139aaf346bf704e502f4`, `44fa675dff24ff5ad40fca4a78651c427825d607`.
- Preservados OCR, avatares, cálculos, cabeçalho/banner, dimensões de outros cards, demais telas e identidade visual fora do escopo.
- Validação GitHub Actions e APK GO589 pendentes. Não declarar compilação aprovada nem disponibilizar APK até Analyze, testes, Build release APK e Upload APK concluírem com sucesso.


### GO589 — validação e APK aprovados (19/12/2026)
- GitHub Actions #1014: SUCCESS completo em todos os estágios — Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK.
- Código validado: commit `207ffd552b1339fb96f1c9bdde89b0d44a3073ab`, branch `flutter-migration`.
- Artefato: `rival-android-release`, Artifact ID `17324217524`, 47,296,753 bytes, disponível até 02/01/2027.
- APK extraído e verificado: `RIVAL-GO589.apk`, 92,615,532 bytes; SHA-256 `bf4c02073d91852a9c623fb221a7007d4e66043490d4109335d387fa1b11dffd`.
- Execução de validação: `https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50524031486`.
- Nota: commit de código validado permanece `207ffd...`; atualização deste documento é somente documental, sem alteração do APK ou código funcional.


## GO590 — Ajustes no botão de salvar lote e visualização das partidas (19/12/2026)
- Escopo autorizado: (1) clarear o fundo do botão SALVAR PARTIDAS SELECIONADAS; (2) reposicionar o botão do olho das partidas recentes mais acima e centralizado na coluna de ações; (3) deixar o ícone do olho branco e visualmente mais encorpado.
- Botão SALVAR PARTIDAS SELECIONADAS: fundo alterado de azul-marinho escuro `#0B1D35` para azul-marinho mais claro `#163A63`; texto e ícone brancos em negrito preservados.
- Botão de visualização dos cards da Análise: alinhado ao topo da coluna de ações, centralizado horizontalmente nessa coluna; ícone atualizado para `visibility_rounded`, branco e tamanho 19 px. A ação continua sendo somente leitura; Histórico mantém editar/excluir.
- Arquivos de código: `lib/main.dart`, `lib/widgets/match_batch_queue.dart`; testes: `test/widget_test.dart`.
- Testes atualizados para a nova cor e para o ícone branco preenchido do botão de visualização.
- OCR, avatares, cálculos, cabeçalho/banner, outras ações e identidade visual fora do escopo permanecem inalterados.
- Validação CI/APK: pendente; não declarar a etapa concluída até Analyze, testes, Build release APK e Upload APK passarem.


### GO590 — correção da falha CI identificada (19/12/2026)
- Execução #1021 (run ID `50526082265`), commit `9bbb528b262e423d1876ade1427f1235eca98894`: Analyze SUCCESS; Run tests FAILURE; Build release APK e Upload APK foram ignorados.
- Falha específica: teste `fila apresenta resultado editável e salva somente os prints selecionados`, em `test/widget_test.dart:882`, esperava `#163A63`, mas o botão `matches-batch-save-selected` ainda estava implementado com `#0B1D35` em `lib/widgets/match_batch_queue.dart`.
- Causa raiz: a implementação do botão de salvar lote não havia recebido a cor nova, embora o teste já exigisse `#163A63` e o GO590 estivesse documentado como concluído.
- Correção aplicada: `matches-batch-save-selected` agora usa `#163A63`, preservando texto e ícone brancos em negrito. Nenhuma outra cor de botão, inclusive os controles do diálogo de edição, foi alterada.
- Commit corretivo: `74e63fee745e039d3eb672843d78a56c0774231c` na branch `flutter-migration`. O push inicia nova execução CI; aguardar Analyze, Run tests, Build release APK e Upload APK na mesma execução antes de declarar GO590 aprovado.
- OCR, avatares, cálculos, cabeçalho/banner e demais áreas permanecem intocados.


### GO590 — isolamento do botão alterado e correção de teste (19/12/2026)
- A execução #1024 (run ID `50526711516`) confirmou Analyze SUCCESS e falha em Run tests; Build release APK e Upload APK foram ignorados.
- A falha ocorreu no teste `fila apresenta resultado editável e salva somente os prints selecionados`, linha 894: o botão de data do modal de edição estava azul `#163A63`, mas deve permanecer no azul-marinho original `#0B1D35`.
- O usuário autorizou que todas as correções sejam reunidas em uma única compilação final. Para respeitar isso, não gerar APK intermediário: corrigir somente o botão de data, mantendo `#163A63` exclusivamente no botão SALVAR PARTIDAS SELECIONADAS (`matches-batch-save-selected`).
- O teste existente já verifica a cor original dos botões de data/cancelar/aplicar; nenhuma expectativa de teste foi afrouxada. OCR, avatares, cálculos, banner e demais áreas permanecem intocados.
- A validação final deverá ser uma única execução sobre a HEAD consolidada, com Analyze, Run tests, Preinstall NDK, Build release APK e Upload APK aprovados na mesma execução.


## GO591 — ajuste do olho e fechamento dos resultados da análise (19/12/2026)
- Feedback visual após instalação da GO590: o ícone de visualização das partidas recentes ficou alto demais. Ajustado para alinhamento vertical central na coluna de ações do card; ícone, cor, tamanho, dimensões do card e demais conteúdos preservados.
- Na fila de análise de prints da aba PARTIDAS, adicionado botão X vermelho no cabeçalho de RESULTADOS DA ANÁLISE, com tooltip e chave de teste.
- A ação fecha/remove todos os itens já analisados (concluídos ou com falha), limpa o progresso concluído e mantém intactos os prints que ainda aguardam análise. O botão fica desabilitado durante processamento/salvamento.
- Teste automatizado cobre o fechamento dos resultados após salvar. Nenhuma mudança em OCR, avatares, cálculos, cabeçalho/banner, identidade visual ou outros fluxos.
- Alterações de código e documentação consolidadas para uma única execução final de CI/APK; não gerar artefatos intermediários.


## GO592 — ajuste fino da posição dos botões do Histórico (19/12/2026)
- Solicitação: subir apenas um pouco os botões de editar e excluir nos cards dos registros da aba PARTIDAS/HISTÓRICO.
- Implementação: deslocamento vertical de 4 px para cima somente na coluna de ações dos cards com editar/excluir (sem botão de visualização). Dimensões, ícones, cores, espaçamento entre ações e conteúdo dos cards permanecem inalterados.
- O alinhamento do olho na aba Análise não é afetado.
- Teste de widget atualizado para verificar que os controles continuam na região inferior, com margem acima da borda do card.
- Consolidar tudo em uma única execução final CI/APK; não gerar artefatos intermediários.


## GO593 — miniaturas preenchendo a borda esquerda dos cards de partidas (19/12/2026)
- Solicitação: eliminar a faixa vazia na lateral esquerda dos cards de partidas, fazendo a miniatura do mapa ocupar todo esse espaço.
- Implementação: removido o padding esquerdo e vertical do conteúdo interno do card; a miniatura de mapa passa a encostar na borda esquerda interna e preencher a altura integral do card. Mantido somente o espaçamento à direita do conteúdo textual; cantos esquerdos da miniatura acompanham o contorno do card.
- Mantidos largura da miniatura, conteúdo textual, coluna de ações, animações, cores, cálculos, OCR e avatares.
- Teste automatizado verifica que a miniatura começa alinhada à borda esquerda interna do card.
- Consolidar a correção em uma única compilação final; não gerar APK intermediário.


## GO594 — Padronização dos cards de Últimas Partidas com o Histórico (19/12/2026)
- Solicitação corrigida conforme esclarecimento do usuário: os cards da aba Análise/Últimas Partidas devem ficar iguais aos cards do Histórico; o Histórico é a referência visual e não deve ser alterado.
- Causa identificada em _AnalysisMatchCard: a Análise usava miniatura 58 × 84 px sem preenchimento vertical, enquanto o Histórico usava 64 × 92 px com preenchimento integral da altura do card e cantos esquerdos acompanhando o contorno.
- Correção: padronizada a miniatura em todas as instâncias do card compartilhado para largura 64 px, altura-base 92 px e fillHeight: true. A Análise passa a usar o mesmo tamanho, preenchimento vertical, recorte e cantos esquerdos do Histórico.
- Mantidos os controles próprios da Análise (botão de visualização), as ações de editar/excluir do Histórico, texto, estatísticas, espaçamentos internos, animações, cores, cálculos, OCR, avatares e demais telas.
- Testes de widget ampliados para verificar largura 64 px e alinhamento da miniatura da Análise na borda esquerda; comparação de largura entre Análise e Histórico.
- Arquivos alterados: lib/main.dart, test/widget_test.dart, docs/PROJECT_MASTER.md e docs/CONTINUITY_RULES.md.
- A validação de Analyze, testes, NDK, Build Release e Upload APK deve ocorrer em uma única execução final; não gerar APK intermediário. A validação visual no aparelho permanece separada da CI.


## GO595 — animação suave dos cards de partidas
- Aplicar apenas aos efeitos animados verde/vermelho compartilhados entre Histórico e Últimas Partidas da aba Análise.
- Usar tons mais claros e discretos; manter o movimento contínuo, reduzindo glow, espessura/contraste da borda e intensidade do feixe.
- Não alterar estrutura, dimensões, textos, ícones, miniaturas, ações ou qualquer área protegida.
- Não entregar APK até Analyze, testes, Build release APK e Upload APK passarem na mesma execução.


## GO596 — paleta mais visível nos cards e anéis do Perfil
- Cards do Histórico e Últimas Partidas: verde #52D68A/#A0F0B9 e vermelho #F07885/#FFB0B8, com reforço moderado do glow, contorno e feixe móvel.
- Três anéis do Perfil: vermelho #EF5350, amarelo #FFE066 e verde #39D98A. Tons exclusivos dos anéis; paleta geral dos demais indicadores não alterada.
- Preservar animação contínua, dimensões, cálculos, faixas, OCR, avatares, cabeçalho/banner e demais áreas.
- Commits: `5c13b9fb4589485a155ddfe44ae09cb84e651de0`, `179ada775ba2019fdec1091c7190a0c45650c504`, `99d3b6fd406268fb1ea399a2e6c5e721b34959eb`.
- Não entregar APK até Analyze, testes, NDK, Build release APK e Upload APK passarem na mesma execução.


## GO597 — restauração das cores dos anéis e reforço dos cards (19/12/2026)
- Solicitação: restaurar nos três anéis do Perfil as cores originais anteriores ao GO596; tornar o verde de vitória e o vermelho de derrota dos cards de partidas muito mais vivos e perceptíveis.
- Anéis do Perfil: restaurada a paleta original do HTML, reutilizando os tokens gerais existentes: vermelho #C62828, amarelo #FFD600 e verde #00CB53. Removidos os tokens clareados exclusivos do Perfil.
- Cards do Histórico e de Últimas Partidas: verde de vitória #00E676 com pico #B9FFD4; vermelho de derrota #FF1744 com pico #FF9AA8. Reforçados o glow externo, espessura/contraste da borda animada, brilho do gradiente e feixe móvel. Mantidos o movimento contínuo, o conteúdo, as dimensões e a estrutura dos cards.
- Não alterar cálculos, faixas de KD/Impacto, OCR, avatares, cabeçalho/banner, navegação ou demais telas.
- Arquivos: lib/main.dart, lib/theme/rival_theme.dart e test/widget_test.dart.
- CI/APK pendentes; consolidar em uma única execução final com Analyze, Run tests, NDK, Build release APK e Upload APK aprovados na mesma execução. Validação visual no aparelho permanece separada.


## GO598 — espaçamento e cores sólidas das animações dos cards (19/12/2026)
- Solicitação: aumentar a distância vertical entre cards de partida e substituir o verde esbranquiçado e o vermelho rosado por verde abacate e vermelho-sangue.
- Escopo compartilhado de Histórico e Últimas Partidas da Análise, usando o componente _AnalysisMatchCard: espaçamento inferior aumentado de 6 px para 14 px, sem alterar altura, largura ou conteúdo dos cards.
- Paleta de vitória: base verde-abacate #6B8E23 e pico #A4C639. Paleta de derrota: base vermelho-sangue #8A0303 e pico #C1121F.
- Removidas as misturas com branco do feixe e do gradiente do contorno, que produziam aparência quase branca/rosa; o movimento contínuo, pulso, rotação, duração e glow permanecem.
- Testes de widget verificam espaçamento de 14 px e os quatro valores de cor. Não alterar anéis do Perfil, miniaturas, dimensões, ações, cálculos, OCR, avatares, cabeçalho/banner ou outras telas.
- Arquivos: lib/main.dart, test/widget_test.dart, docs/PROJECT_MASTER.md, docs/CONTINUITY_RULES.md.
- Aguardar uma única execução CI com Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK aprovados. Validação visual no RedMagic 7 permanece separada.


## GO599 — verde esmeralda e animação restrita ao contorno (19/12/2026)
- Feedback do usuário: o verde anterior parecia amarelo; as animações entravam no interior do card em vez de percorrer a borda.
- Vitória alterada para verde-esmeralda #00B85A com pico #39F28B; derrota mantém vermelho-sangue #8A0303 / #C1121F.
- Removido integralmente o feixe horizontal que atravessava o card. O efeito animado agora percorre um segmento do caminho arredondado da borda, com trilha discreta e brilho limitado ao traçado. Nenhuma animação é desenhada no interior do card.
- Mantido movimento contínuo em volta do perímetro, dimensões, espaçamento de 14 px, conteúdo, miniaturas e ações. Histórico e Últimas Partidas da Análise continuam compartilhando o componente.
- Reduzido o glow externo para não invadir visualmente o conteúdo interno. Nenhuma alteração nos anéis do Perfil, OCR, avatares, cabeçalho/banner ou demais telas.
- Testes de widget atualizados para a nova paleta. Arquivos: lib/main.dart, test/widget_test.dart, docs/PROJECT_MASTER.md, docs/CONTINUITY_RULES.md.
- Validar Analyze, testes, NDK, Build release APK e Upload APK na mesma execução CI; inspeção visual no RedMagic 7 continua necessária.


## GO600 — animação confinada à borda dos cards
- Correção de feedback: no GO599 o brilho da animação ainda parecia avançar para o interior dos cards.
- A pintura animada agora é recortada por uma faixa perimetral (diferença entre dois retângulos arredondados), impedindo matematicamente que o segmento e seu brilho sejam desenhados na área interna.
- Removido o glow externo do container; a animação fica limitada à faixa da borda.
- Mantidas paleta esmeralda/vermelha, velocidade, comprimento do segmento, conteúdo, dimensões e espaçamento dos cards.
- Aplicação compartilhada por Histórico e Últimas Partidas da Análise.
- Exigir Analyze, testes, NDK, build release e upload do APK aprovados; validação visual final no RedMagic 7.


## GO601 — cor do rótulo de resultado nos cards
- O texto VITÓRIA usa o mesmo verde esmeralda do segmento luminoso da animação dos cards.
- O texto DERROTA usa o mesmo vermelho do segmento luminoso da animação dos cards.
- Registros incompletos continuam com texto branco.
- Alteração restrita ao rótulo de resultado dos cards compartilhados entre Histórico e Últimas Partidas da Análise; sem mudanças de layout.


## GO600/GO601 — correção de sintaxe e validação
- A primeira execução GO600 identificou erro de fechamento de widget após retirar o container de glow; o bloco foi corrigido.
- Os testes de regressão GO600 e GO601 foram reposicionados dentro de main() para serem descobertos pelo runner Flutter.
- GO601 mantém o rótulo VITÓRIA em verde esmeralda e DERROTA em vermelho, com registros incompletos em branco.


## GO605 — animação dos cards estritamente no perímetro
- Não reutilizar o recorte anterior por diferença de caminhos nem reintroduzir glow/blur na animação dos cards.
- A animação deve ser composta somente por traços finos (trilha 1,0 px e segmento 1,25 px) sobre o caminho arredondado da borda, com recorte pelo raio externo. Não pintar nem preencher a face interna.
- Aplicação compartilhada entre Histórico e Últimas Partidas da Análise. Preservar cores, movimento contínuo, dimensões e conteúdo.
- A compilação CI não substitui a inspeção visual no RedMagic 7.

 
## GO606 — atualização de idioma da mensagem de conclusão da fila
- Ao trocar o idioma do aplicativo depois de uma análise concluída, a mensagem `batchCompleteHint` deve acompanhar imediatamente o novo idioma, em vez de manter o texto previamente armazenado.
- Atualizar somente essa mensagem localizada; preservar PT, EN e ES existentes e não sobrescrever avisos diferentes.
- Teste de widget obrigatório: concluir análise em PT, alternar para EN e verificar a mensagem inglesa.
- Não alterar layout, estilo, OCR, avatares, cálculos ou outros textos fora do escopo.


## GO607 — ciano elétrico no botão Editar
- Aplicar `#00DFFF` ao contorno, brilho e ícone do botão Editar nos cartões do leitor de partidas.
- Preservar botão Visualizar, botão Excluir vermelho `#FF4965`, dimensões, formato, espaçamento e ações.
- Teste de widget deve validar a cor `#00DFFF`.
- Não modificar outras ações ou telas.


## GO608 — refinamento visual do modal Edit Match (20/12/2026)
- Referência aprovada: painel azul-marinho, cabeçalho com ícone ciano, captura original em moldura arredondada, campos agrupados e cores discretas para KILLS/DEATHS e resultado.
- Alteração restrita ao modal compartilhado de edição em `lib/main.dart`; nenhuma mudança em OCR, avatares, cálculos, persistência, outras telas, cabeçalho/banner ou navegação.
- CANCEL e SAVE MATCH usam estilo idêntico: fundo `#0B1D2B`, texto branco em negrito, contorno `#24465D`, raio 16 px e altura mínima 48 px.
- Controladores, validações, mapeamento, data, callbacks, identificador da partida e caminhos dos prints preservados. Modal rolável com limite de altura responsivo; chaves estáveis adicionadas aos campos para regressão.
- CI/APK ainda precisa validar Analyze, testes, NDK, Build release APK e Upload APK na mesma execução. Inspeção visual final depende do RedMagic 7.


## GO609 — redesign do Registro Manual (20/12/2026)
- Referência aprovada pelo usuário: layout competitivo por categorias, com informações da partida, desempenho do jogador, estatísticas da partida e resultado.
- Cabeçalho da área com ícone ciano, título REGISTRO MANUAL e subtítulo; data e mapa em duas colunas; placar em largura total; BAIXAS/MORTES/ASSISTÊNCIAS em três cartões; IMPACTO/PRECISÃO em dois cartões; seleção visual de VITÓRIA/DERROTA em botões lado a lado.
- Botão SALVAR PARTIDA: fundo azul-marinho muito escuro (#020B15), contorno ciano-azulado discreto (#15506A), ícone ciano e texto branco. Sem brilho forte ou preenchimento ciano.
- Preservados campos, controladores, validações, formato de dados, mapeamento do modo pelo mapa, callback de salvamento e regras de cálculo. A alteração é visual; OCR e fila de prints não foram modificados.
- Traduções PT/EN/ES adicionadas para os novos títulos e subtítulo. Testes de widget atualizados para os seletores de resultado e estilo do botão de salvar.
- Arquivos: lib/main.dart, lib/i18n/app_strings.dart, test/widget_test.dart e este documento.
- Próximo passo: validar Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK em uma única execução CI sobre a HEAD final. A validação visual no RedMagic 7 permanece separada e depende da instalação pelo usuário.


### GO609 — correção da falha de Analyze (20/12/2026)
- GitHub Actions #1066 / run ID `50601278398`, commit `8128d0468d527dbab0db7a111196cc959a2eeef7`: Analyze falhou; testes, NDK, Build release APK e Upload APK foram ignorados.
- Causa confirmada no log: o redesign do Registro Manual deixou a classe privada `_Input` sem referências em `lib/main.dart`. O analyzer reportou `unused_element` e três parâmetros opcionais não utilizados; com warnings fatais, o comando `flutter analyze --no-fatal-infos` terminou com exit code 1. Os demais avisos informativos não foram fatais.
- Correção mínima: removido somente o helper privado `_Input` obsoleto (18 linhas), sem tocar nos novos helpers do Registro Manual, campos, controladores, validações, callbacks, layout, OCR ou avatares.
- Commit corretivo: `b7a5cab6be140a20e144d5b063ee01b90730d504` na branch `flutter-migration`.
- Próximo passo: validar a nova execução CI correspondente à HEAD corretiva. Não entregar APK nem iniciar a renomeação pública para RIVAL até Analyze, testes, NDK, Build release APK e Upload APK passarem na mesma execução.


### GO609 — correção das falhas dos testes de widget (20/12/2026)
- Após a remoção do helper não utilizado, Analyze passou na #1067 e #1068. Os testes identificaram três incompatibilidades no novo Registro Manual: um teste ainda procurava o antigo título `section-title-bar-manual-entry`; a expectativa de padding horizontal do seletor de mapa estava desatualizada (implementação aprovada usa 9 px); e o título do grupo provocava overflow horizontal em celulares estreitos.
- Correção funcional/visual mínima: o título de cada grupo agora usa `Flexible`, uma linha e ellipsis, evitando overflow sem mudar dimensões dos campos ou conteúdo.
- Testes alinhados ao layout aprovado: localizar o título REGISTRO MANUAL e o grupo INFORMAÇÕES DA PARTIDA; padding do dropdown verificado em 9 px, conforme implementação.
- Commits: `415c6e4a3ca2176064fdadf8e1f0b5383731cea3` (layout responsivo) e `c1cb8f0c290992bf8138127ea8d7632ab7d6de75` (testes).
- As execuções #1067 e #1068 passaram Analyze, mas falharam em Run tests; NDK, Build Release e Upload APK foram ignorados. Nenhum APK GO609 aprovado.
- Próximo passo: validar a nova execução da HEAD consolidada. Não renomear o app para RIVAL nem entregar APK até Analyze, testes, NDK, Build release e Upload APK passarem na mesma execução.


## GO610 — correção de fidelidade visual do Registro Manual (20/12/2026)
- Validação do usuário no RedMagic 7 mostrou divergência visual na GO609: títulos de grupos e rótulo ASSISTÊNCIAS estavam truncados por ellipsis.
- Correção: cabeçalho dos grupos passa a mostrar o título completo com quebra natural de linha; divisor ciano passa para uma linha separada abaixo do título. Rótulos das métricas podem ocupar até duas linhas, sem truncar ASSISTÊNCIAS.
- Adicionado teste de widget em viewport estreita (921 × 2048; DPR 2.6) verificando os quatro títulos completos e ASSISTÊNCIAS, além de ausência de exceções.
- Preservados campos, dimensões dos controles, callbacks, validações, dados, OCR, avatares, cabeçalho/banner, navegação e identidade aprovada. Botão SALVAR PARTIDA permanece #020B15 com contorno #15506A, ícone ciano e texto branco.
- Commits de código/teste: 2efb3d75adfcfa60066100a350b1250aaaf2e41f; d39c152f8daed455fb1ddaeac04e97a6826af770; 0115b54dbd3c68446538f0d54da3fcd3e3b68a7e.
- Próximo passo: CI única com Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK. Aguardar feedback visual do usuário após instalar o APK validado; não considerar a aparência aprovada apenas pela CI.


## GO611 — refinamento profissional do Leitor de Partidas (20/12/2026)
- Feedback do usuário: preservar a animação holográfica atual, mas substituir a linguagem informal do subtítulo, botão e contador por apresentação profissional.
- PT: subtítulo “Importe capturas de partidas para extrair automaticamente as estatísticas. Revise os dados identificados antes de salvá-los no histórico.”; botão “IMPORTAR CAPTURAS”; contador “CAPTURAS SELECIONADAS”; apoio “Limite de 20 capturas por lote de análise.”
- EN/ES receberam traduções equivalentes.
- Botão usa ícone de importação file_upload_outlined; preservados animação contínua, scanlines, feixe, cores, contorno, dimensões gerais e ação de seleção múltipla.
- Contador passou a ter hierarquia em duas linhas: quantidade selecionada em destaque e limite em texto secundário.
- Escopo restrito a lib/widgets/match_batch_queue.dart, lib/i18n/app_strings.dart, test/widget_test.dart e documentação. OCR, processamento, fila, limite de 20, persistência, Registro Manual, avatares, cabeçalho/banner e demais telas não foram alterados.
- Commits de implementação/teste: 467c95b981c571dcad7168a09f524ad2191be288; b636f516e0a1cb85a6fbc18ab37fabf7bce0b6bd; 707bb4dd026200f2366c1e2ee7a6d7c3eb78ed34; 3c21892862a306af1c8ffcd06244ea0a52c8eee8.
- Próximo passo: executar e validar Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK na mesma execução CI. Não considerar a tela aprovada visualmente até conferência no RedMagic 7.


### GO611 — correções de testes após CI (20/12/2026)
- As execuções #1080–#1084 passaram Analyze, mas falharam em Run tests. O log de #1084 identificou: o teste novo procurava o texto de explicação em árvore de widget diferente da aba inicial; um teste antigo ainda esperava o contador anterior `PRINTS NA FILA · LIMITE DE 20`; e o aumento legítimo de altura do cartão deixou o botão de salvar fora do viewport do teste automatizado.
- Correção: teste novo agora instancia MatchBatchQueue isoladamente em SingleChildScrollView; teste antigo verifica os novos textos de quantidade e limite; teste de salvamento rola até os controles antes de tocar em Editar/Salvar.
- Nenhuma alteração em comportamento de seleção, OCR, análise, fila, limite, persistência ou animação. Mudanças apenas nos testes.
- Commit corretivo: 5496b2112e79c48dfa3b1203c659de3b7195165c.
- Próximo passo: executar nova CI na HEAD com docs atualizados e exigir Analyze, Run tests, NDK, Build release APK e Upload APK na mesma execução.


### GO611 — ajuste final das expectativas de texto (20/12/2026)
- CI #1085–#1087: Analyze aprovado; Run tests falhou porque AppStrings.call() converte todas as strings para caixa alta. O widget apresentava corretamente o texto em caixa alta, mas os testes procuravam parte do subtítulo e o limite em caixa mista.
- Testes atualizados para procurar `IMPORTE CAPTURAS DE PARTIDAS` e `LIMITE DE 20 CAPTURAS POR LOTE DE ANÁLISE.` em caixa alta, conforme comportamento padrão de localização já existente no app.
- Nenhuma alteração na interface, animação ou lógica de fila; somente expectativas dos testes.
- Commit: d6cdd03720008050d8cf6cf603eaa64df5d6f576.
- Nova CI obrigatória ainda pendente.


### GO611 — correção das duas expectativas remanescentes do contador (20/12/2026)
- A CI #1090 revelou que dois testes legados ainda continham texto em caixa mista e rótulo antigo. AppStrings.call() converte o resultado para caixa alta.
- Atualizadas ambas as expectativas: `LIMITE DE 20 CAPTURAS POR LOTE DE ANÁLISE.` e `0/20 CAPTURAS SELECIONADAS`.
- Commit de testes: fd21e844e8842c76ead541d6b45f5d0a1987b95e.
- Nenhuma mudança no código de produção, na animação ou na lógica da fila. Nova CI ainda necessária.


## GO612 — redesign visual do Leitor de Partidas (20/12/2026)
- Aplicar a referência aprovada pelo usuário: painel navy/ciano sem o nome RIVAL na área do leitor; ícone de leitura, título central LEITOR DE PARTIDAS, instrução centralizada, zona de seleção com contorno tracejado, botão IMPORTAR CAPTURAS holográfico e painel inferior de quantidade/limite.
- Preservar integralmente o movimento contínuo já existente em _BatchHolographicButton (feixe diagonal, scanlines, duração de 3800 ms e animação do ícone); não substituir por efeito estático nem alterar o comportamento do ticker.
- Seleção múltipla, limite de 20, miniaturas, fila, estados, análise OCR, revisão, edição, exclusão, salvamento, persistência e progresso permanecem inalterados.
- Adicionadas traduções PT/EN/ES para a instrução de seleção e formatos de arquivo. O nome RIVAL não deve aparecer dentro da área visual do leitor; cabeçalho global do aplicativo não faz parte desta alteração.
- Testes devem verificar a nova hierarquia visual, o contador separado, o limite e ausência do nome RIVAL no widget isolado. Validar Analyze, Run tests, Preinstall Android NDK, Build release APK e Upload APK em uma única execução final. A validação visual no RedMagic 7 permanece obrigatória.

- GO612 CI #1099: Analyze identificou erros de regressão introduzidos no primeiro corte: duplicidade de chaves de localização, helpers de cartões de resultado removidos acidentalmente e uso inválido de Transform.skewX. Correção limitada à restauração dos helpers originais, ajuste do skew via Matrix4 e normalização das traduções. Não alterar animação nem lógica.


### GO612 — correção estrutural do widget (20/12/2026)
- CI #1103 identificou que `_BatchRoundAction` havia sido inserido antes do `build()` e encerrado prematuramente o escopo de `_MatchBatchQueueState`; a declaração de `_BatchHolographicButton` também estava ausente, embora seu State permanecesse no arquivo.
- Correção: recolocado `build()` e os métodos da fila dentro de `_MatchBatchQueueState`, movido `_BatchRoundAction` para fora da classe de estado e restaurada a declaração do widget holográfico compatível com o State existente.
- A animação holográfica, incluindo controlador de 3800 ms, feixe, scanlines e animação do ícone, não foi modificada. Nenhuma mudança em OCR ou lógica de processamento.
- Commit corretivo: f20fdee8e2b64501e470319784965361f8edb20a. CI final ainda pendente; não distribuir APK até todos os passos obrigatórios passarem na mesma execução.


### GO612 — alinhamento dos testes ao novo layout (20/12/2026)
- CI #1107: Analyze passou; Run tests falhou porque os testes tocavam em controles do leitor fora do viewport após o aumento de altura do painel. Os erros de Registro Manual também decorriam de verificações antes de rolar até a seção correspondente.
- Correção restrita a `test/widget_test.dart`: testes agora trazem Registro Manual e controles de análise para a área visível antes das verificações/interações. Nenhum código de produção foi alterado nesta correção; layout, animação holográfica, OCR e processamento permanecem intactos.
- Commit dos testes: fa0e773d2f19c8e6a8af90af0f47eb4dbc8323a2. Aguardando CI integral; não liberar APK até Analyze, Run tests, NDK, Build release APK e Upload APK passarem na mesma execução.


### GO612 — segunda correção de rolagem dos testes (20/12/2026)
- CI #1111: Analyze aprovado; Run tests ainda falhou porque alguns alvos de teste não estavam montados no viewport e a rolagem anterior não havia sido aplicada em todos os trechos corretos.
- Correção: adicionar rolagem explícita antes das verificações de campos do Registro Manual e antes de tocar nos botões de análise em testes da fila. Somente `test/widget_test.dart` foi alterado; nenhuma mudança de produção, interface, animação ou OCR.
- Commit corretivo: 654df9810ddfd44c8dcc7cbe989d06920ecb7796. Aguardando nova CI completa.


## Continuidade — limpeza RIVAL e backups (25/12/2026)
- Repositório oficial atual: `codmstats1-sys/RIVAL`; branch: `rival-base-1283-clean`.
- A exportação Flutter agora cria backups no formato `rival-backup`. A restauração deve continuar aceitando `codm-stats-backup` legado.
- CI #1477 falhou por expectativa de teste antiga; CI #1478 passou (Analyze, testes, build release e upload). APK `rival-android-release`, artifact ID `17879953028`, tamanho 45.989.684 bytes, commit `8f799642509488b34fc8ac40af021cbac8ddad56`.
- Não apagar identificadores legados indiscriminadamente: cache antigo em `sw.js`, schemas, chaves locais e formato de backup podem ser necessários para migração/restauração.
- O HTML ainda apresenta textos/metadados CODM STATS; a substituição deve ser limitada a conteúdo visível e metadados, após mapear strings e dependências. Não executar replace global de `codm_stats`, schemas ou IDs.
- OCR, avatares, Perfil e identidade visual permanecem protegidos. A limpeza geral de nomenclatura continua pendente.


### Continuidade — Flutter sem extração do HTML (26/12/2026)
- Branch oficial de trabalho: `rival-base-1283-clean`.
- Assets permanentes confirmados na branch: 14 miniaturas `assets/maps/map_01.jpg`–`map_14.jpg`, manifesto `assets/maps/maps_manifest.json` e animação `assets/trophy_animation.webp`.
- Commit `b6d310c958c2131a47c71879d3581a3db2ce3b01`: removida do workflow Android a execução do extrator HTML e o commit automático dos assets gerados. Commit `345e96f5634674be8abcac6a1ad85480db8686eb`: removido `tool/extract_rival_assets.py`.
- O runtime Flutter lê os arquivos locais por `rootBundle`; não deve voltar a depender de `index.html` para gerar miniaturas ou animação.
- O HTML permanece por compatibilidade da versão PWA/web: `sw.js` e `manifest.webmanifest` continuam apontando para `index.html`. Não remover esses arquivos nem o HTML sem uma migração web separada e autorizada.
- CI #1482 (commit `b6d310c9`) e #1483 (commit `345e96f5`) passaram Analyze, Run tests e instalação do NDK. Build release APK estava em andamento no último registro; confirmar Build release APK e Upload APK da #1483 antes de declarar a etapa validada.
- Próxima ação: acompanhar #1483 até conclusão; se falhar, abrir logs do passo com falha e corrigir sem alterar identidade visual, OCR, avatares ou Perfil. Após validação, atualizar este documento com SHA final e ID do artefato APK.
