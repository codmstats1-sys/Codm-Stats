# CODM STATS — Documento Mestre do Projeto

> Documento vivo de continuidade. Atualizar ao final de cada etapa concluída e antes de encerrar uma conversa longa.
> Última atualização: 2026-12-07.

## 1. Identificação e fonte oficial
- Repositório: https://github.com/codmstats1-sys/Codm-Stats
- Branch de trabalho: `flutter-migration`
- Aplicativo: CODM STATS, migração nativa para Flutter/Android.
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
- Workflow: `.github/workflows/android-ci.yml` — **CODM STATS - Flutter Android**.
- Dispara em push para `flutter-migration` e por `workflow_dispatch`.
- O workflow executa `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test` e `flutter build apk --release`, e publica o APK como artefato.
- Execução de referência anterior: #221, run ID `47899413194` (commit `5530e119`), sucesso.\n- Correção visual seguinte publicada em `6577fe9d712a15352792c8c1867a3ddf66ac1624`; build dessa revisão ainda precisa ser confirmado.
- Commit associado: `e649c496aa77d190fe1227a61e0e9f1319e804f4`.
- Resultado: sucesso; `flutter analyze`, `flutter test`, `flutter build apk --release` e upload do artefato concluídos.
- Artefato `codm-stats-android-release`: 45.950.163 bytes (ZIP), não expirado na verificação.
- APK extraído e conferido: `app-release.apk`, 90.045.184 bytes.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/47869102401

### Análise
- Alteração das miniaturas na área Análise foi publicada, conforme estado confirmado na execução #160.

### Perfil e avatares
- A auditoria estrutural do Perfil foi concluída; a validação visual no aparelho continua pendente.
- O Perfil Flutter contém três indicadores circulares (vitórias, KD normal e KD de impacto), quatro métricas principais, três métricas complementares, painel de explicação dos indicadores e painel competitivo com meta, tendência, sequências e cinco resultados recentes.
- O elenco oficial confirmado pelo usuário contém **nove avatares**, não dez: Urban Tracker, Artery, Manta Ray, Vivian Harris, Kestrel, Alias, Outrider, Scylla e Siren.
- O código atual em `lib/main.dart` contém os IDs 1–9 e carrega `assets/avatars/<id>.jpg`; os nove arquivos correspondentes foram conferidos no repositório.
- A comparação dos vídeos enviados em 2026-12-07 confirmou uma divergência no cartão de métricas principais: o Flutter mostrava quatro cartões em uma única linha, enquanto o HTML oficial, na largura de referência do aparelho, apresenta duas colunas por duas linhas.
- Correção publicada na branch `flutter-migration`: `lib/main.dart` agora organiza vitórias/derrotas na primeira linha e baixas/mortes na segunda, com espaçamento, padding, raio e tipografia aproximados aos estilos oficiais do HTML.
- Teste de widget atualizado em `test/widget_test.dart` para exigir as duas linhas e impedir regressão para quatro cartões em uma única linha.
- Commits desta correção: `6c5b97bf8686ef8dd00f7deae96f21b6073d57a5` (código) e `f664dbac822e7058a3add8c4c6d94d3877fa68b1` (teste).
- A execução #222 (run ID `47900868031`) foi iniciada para o commit `6577fe9d`, mas terminou como `startup_failure` antes de criar qualquer job; não validou o APK nem a correção desta etapa.
- Os commits da correção atual estão na branch, mas ainda não há execução associada aos commits `f664dbac` ou `35a01709`. O workflow está ativo; é necessário iniciar `workflow_dispatch` manualmente na branch `flutter-migration` ou realizar um push normal que dispare o workflow. Não declarar APK novo até verificar execução e artefato.
- A execução #221 (run ID `47899413194`) foi verificada como sucesso para o commit `5530e119`, mas antecede a correção visual mais recente. Seu artefato não deve ser confundido com o APK da revisão atual.

## 5. Próximas etapas — ordem de execução
1. Confirmar que o GitHub Actions executou para o commit `f664dbac822e7058a3add8c4c6d94d3877fa68b1` e que `flutter analyze`, `flutter test`, `flutter build apk --release` e upload terminaram com sucesso.
2. Baixar e disponibilizar o APK dessa revisão (não reutilizar o APK #221 como se contivesse a correção).
3. Instalar o APK no RedMagic 7 e comparar novamente o Perfil completo com o HTML oficial, incluindo painel competitivo.
4. Confirmar em teste funcional os nove avatares, os três indicadores circulares e o painel competitivo.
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
“Continue o CODM STATS usando o Documento Mestre em `docs/PROJECT_MASTER.md` e as regras em `docs/CONTINUITY_RULES.md`. Leia o estado atual da branch `flutter-migration`, preserve as decisões aprovadas e continue pela próxima etapa pendente. Não suponha que o estado do documento substitui a verificação do repositório.”
