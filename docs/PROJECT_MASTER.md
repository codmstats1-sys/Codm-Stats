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
- Execução verificada: #160, run ID `47864264958`.
- Commit associado à execução: `b5b8f7c16c7626b135b056cbb590c4c3569dc149`.
- Resultado informado/verificado: compilação concluída com sucesso.
- Artefato `codm-stats-android-release`: 45.950.163 bytes; expira em 2026-12-21.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/47864264958

### Análise
- Alteração das miniaturas na área Análise foi publicada, conforme estado confirmado na execução #160.

### Perfil e avatares
- A auditoria do Perfil foi concluída, mas a fidelidade visual no aparelho ainda está pendente.
- O código atual em `lib/main.dart` contém uma lista de **nove** avatares: Urban Tracker, Artery, Manta Ray, Vivian Harris, Kestrel, Alias, Outrider, Scylla e Siren.
- O seletor procura arquivos `assets/avatars/1.jpg` até `assets/avatars/9.jpg`.
- O décimo avatar Ghost (Stealth/Caveira) ainda não está implementado na lista atual.
- Há imagens de nove avatares em arquivos de referência na biblioteca da conversa, mas não assumir que estão incorporadas ao repositório Flutter até verificar os arquivos binários no GitHub.
- A substituição dos avatares foi bloqueada anteriormente pela transferência dos arquivos binários.
- O usuário enviou imagens de referência nesta sequência de conversas; localizar/reutilizar a imagem original do Ghost, sem inventar substituto.
- Depois de obter o arquivo original: preparar o asset, adicionar ao repositório, atualizar a lista e validar caminho, formato, dimensão e carregamento no app.

## 5. Próximas etapas — ordem de execução
1. Recuperar/identificar a imagem original Ghost (Stealth/Caveira), sem recriá-la nem substituí-la por outro personagem.
2. Publicar os assets binários necessários em `assets/avatars/` no repositório.
3. Atualizar `lib/main.dart` para incluir o avatar 10 e garantir compatibilidade dos IDs já salvos.
4. Conferir todos os dez avatares e os caminhos dos assets.
5. Rodar análise e testes; disparar GitHub Actions na branch `flutter-migration`.
6. Disponibilizar o APK gerado e relatório da execução.
7. Instalar/testar no aparelho do usuário e comparar visualmente o Perfil com as referências aprovadas.
8. Só então marcar a reconstrução visual do Perfil como concluída.

## 6. Regras e decisões de produto a preservar
- KD normal: 0,00–1,49 vermelho; 1,50–1,69 amarelo; 1,70 ou mais verde.
- KD normal é calculado apenas como (baixas + assistências) ÷ mortes, conforme regra aprovada.
- Impacto: 1–159 ruim/vermelho; 160–179 médio/amarelo; 180–200 bom/verde.
- Círculo/seta do indicador de meta: versão aprovada com seta reduzida a 18 px.
- Miniaturas de mapas Coastal e Crossroads devem permanecer corrigidas.
- Em regras de mapas: exatamente 13 mapas selecionáveis; usar CROSSROADS, nunca CROSSROADS STRIKE; TAKEOFF somente em Zona de Conflito.
- Preservar OCR já validado como funcionando corretamente; mudanças futuras não devem regredir leitura do jogador destacado, placar, mapa e demais campos.
- Traduções suportadas: português, inglês e espanhol; não alterar português aprovado ao adicionar traduções.
- Não preencher automaticamente Pontuação ou Impacto via OCR quando a regra aprovada exigir campos em branco.

## 7. Relatório obrigatório ao final de cada GO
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

## 8. Como retomar em uma nova conversa
Começar com:
“Continue o CODM STATS usando o Documento Mestre em `docs/PROJECT_MASTER.md` e as regras em `docs/CONTINUITY_RULES.md`. Leia o estado atual da branch `flutter-migration`, preserve as decisões aprovadas e continue pela próxima etapa pendente. Não suponha que o estado do documento substitui a verificação do repositório.”
