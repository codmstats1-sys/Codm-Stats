# RIVAL — Regras de Continuidade para Assistentes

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


## GO 382 — Ajustes finais do cabeçalho e indicadores de KD
- Solicitação visual aprovada pelo usuário: manter o banner exatamente como estava; descer o Instagram e o seletor de idioma dentro do banner; quando a meta atingir 100%, o texto deve ser preto em negrito; engrossar os anéis de KD normal, KD de Impacto e o anel da meta.
- `lib/main.dart`: controles do cabeçalho reposicionados de top 6 px para top 16 px, sem alterar altura/arte do banner (64 px mobile / 100 px desktop).
- `lib/main.dart`: anéis de Perfil (incluindo KD normal e KD de Impacto) aumentados de 4,5 px para 5,5 px; anel de meta aumentado de 4,0 px para 5,0 px.
- `lib/main.dart`: texto percentual da meta usa preto #000000 e peso w900 inclusive quando chega a 100%; LED ciano de conclusão e demais cores/efeitos permanecem.
- `test/widget_test.dart`: atualizado teste dos anéis de Perfil; adicionado teste para posição dos controles, 100% preto/negrito e espessura de 5 px do anel de meta.
- Commits sequenciais: `ea87b7e441946098030e0cd9af742a386ea97bd4` (código), `667f321483a74948d374019ec5c630c15aba8ecf` e `d463c854dbef6935f39d936e7386d6230b4d09b0` (testes). A validação CI desta revisão ainda precisa ser confirmada.
- Banner, avatares, OCR, cálculos, navegação, traduções e demais componentes fora do escopo foram preservados.
- Validação visual no aparelho permanece pendente até o usuário instalar e conferir o novo APK.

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


- GO 397 (correções solicitadas após GO 396): manter o banner/cabeçalho fixo fora da área rolável; selo do painel competitivo passa a exibir `INFO`; na seção Participação no Combate, rótulos passam a `BAIXAS`, `MORTES` e `ASSISTÊNCIAS` (com traduções equivalentes em inglês/espanhol), sem a palavra “totais”. Avatares, OCR e cálculos permanecem intocados.


## GO 516 — Restrição absoluta do cabeçalho/banner
- Não alterar o cabeçalho nem o banner: arte, conteúdo, dimensões, posição interna dos controles, cores, efeitos ou animações.
- A única finalidade autorizada nessa área é manter o cabeçalho/banner fixo enquanto o conteúdo da tela rola.
- A implementação atual usa `Scaffold.appBar` fora de `Scaffold.body`; preservar essa separação e o teste de regressão de rolagem.
- Não introduzir SliverAppBar, não mover o banner para dentro de ListView/SingleChildScrollView e não fazer redesenho. Se houver relato de falha, reproduzir e diagnosticar antes de editar.


## GO 517 — Animação neon das barras de mapas
- Único escopo: reproduzir nas barras da aba Análise o brilho neon pulsante do HTML de referência; manter a animação de crescimento existente.
- Não alterar valores, alturas proporcionais, fórmulas, cores-base, cartões, layout ou conteúdo.
- Cabeçalho/banner absolutamente fora do escopo; não modificar arte, dimensões, controles ou animações dessa área.
- Avatares e OCR permanecem protegidos. Exigir Analyze, testes, Build Release e Upload APK na mesma execução antes de declarar a etapa compilada.


## GO 518 — Comportamento atualizado do cabeçalho e navegação
- A instrução mais recente do usuário revoga a restrição GO 516 de cabeçalho fixo: o banner/cabeçalho deve rolar para fora da tela junto com o conteúdo e reaparecer ao retornar ao topo.
- Preservar arte, dimensões e composição visual do cabeçalho; alterar somente seu comportamento de rolagem.
- Manter as cinco abas originais. Não aplicar brilho/halo/pulso de fundo aos ícones; usar ícones estáticos com indicação simples da aba selecionada.
- Não alterar avatares, OCR, cálculos, dados ou o limite de conteúdo do Perfil no cartão da Fase Competitiva.
- Exigir Analyze, testes, Build Release e Upload APK aprovados na mesma execução antes de entregar APK como validado.


## GO 519 — Fundo quadrado da navegação inferior
- Remover apenas o fundo quadrado/retangular de interação atrás do ícone da aba.
- Preservar o brilho ciano; não alterar ícones, textos, dimensões, indicador inferior, cores, ordem, destinos ou comportamento das cinco abas.
- Não aplicar alterações adicionais à navegação sem autorização explícita.


## GO 520 — Fila de prints em lote
- Preservar limite de 20 imagens e 15 MB por arquivo conforme HTML de referência.
- Manter seleção incremental e resultados já processados quando novos prints forem adicionados.
- Processar imagens sequencialmente e exibir progresso geral e identificação do print atual.
- Reutilizar CodmOcrService; não alterar regras, zonas, heurísticas ou contrato OCR.
- Não implementar cartões de conferência, edição, exclusão ou salvamento em lote antes do GO 521.
- Avatares, demais abas, cabeçalho/banner, navegação e identidade visual aprovada permanecem fora do escopo.


## GO 521 — Conferência e salvamento seletivo da fila
- Cada imagem da fila deve manter cartão/estado individual, prévia ampliada, campos de resultado reconhecidos, indicação de dados faltantes, edição e exclusão individual com confirmação.
- O usuário pode selecionar individualmente quais resultados prontos serão salvos; não salvar automaticamente todos os prints.
- Reutilizar o serviço OCR existente sem alterar OCR, zonas, heurísticas, regras ou contrato.
- Testes que usam imagens de amostra devem evitar I/O temporário real quando não for necessário; para `XFile.fromData`, fornecer `Uint8List` (por exemplo, `Uint8List.fromList([...])`).
- CI de referência aprovada: #577 / run ID `48883085314`, commit `69d8f1a853eae038f9889934f93021637f1eab8a`; Analyze, Run tests, Build release APK e Upload APK SUCCESS.
- APK gerado: artifact ID `16573246545`; SHA-256 do APK `67d59683c3e919efccecb0895a96951b50cf6b37d4b4b1998c99a2baa87a6604`.
- A CI aprovada não substitui a instalação e conferência visual/funcional no aparelho. Avatares, OCR, Perfil, cabeçalho/banner e navegação continuam protegidos contra alterações fora de autorização específica.


## GO 522 — Salvamento em lote e persistência de prints
- Salvar os resultados selecionados da fila em uma única operação de lote; não retornar ao salvamento individual sequencial da GO 521.
- Preservar os prints no armazenamento interno do app, em match_prints, e manter referências dos arquivos nos registros salvos.
- Em falha de persistência, reverter os arquivos copiados e manter os itens selecionados na fila para nova tentativa.
- Preservar ordem, limite oficial de 20 partidas/imagens, inclusão incremental e prevenção de duplicações.
- Não alterar OCR: reutilizar CodmOcrService sem tocar em regras, zonas, heurísticas ou contrato.
- CI aprovada: #588 / run ID 48886474132, commit d8ec44ff26e6c1cc548c20372654701d485f1a86; Analyze, Run tests, NDK, Build release APK e Upload APK SUCCESS.
- Artefato: rival-android-release, artifact ID 16574982835; SHA-256 ZIP 487412208e39fa6cbf8648b9d453459b36f417039c14dd4ee2ba38285c814992.
- APK extraído: /mnt/data/rival_go522/app-release.apk; SHA-256 APK bc5c253f3ac674de716df5f2a3d070999e58e41989562b5c26dec3fbe4da63f9.
- A aprovação da CI não substitui a validação no aparelho. Aguardar o usuário instalar e conferir salvamento em lote, persistência após reinício e ausência de duplicações.


## GO 523 — Diagnóstico e correção da fila
- A gravação de 11/12/2026 às 19:42 não testou a fila em lote: contador 0/20 e uso posterior do botão separado de leitura automática.
- TAKEOFF já é reconhecido pelo serviço OCR, mas deve ser mapeado por MatchRecord.modeForMap para ZONA DE CONFLITO. Essa associação não autoriza alterar o OCR.
- Teste widget adicionado para dois prints simulados, análise sequencial e salvamento em lote com TAKEOFF.
- Commits de código/teste: 20cbc76ca7dcb82dc5962a8f03132e3f176f17fa e 983499d5e61504897cd1d9e81130331cddcb7def.
- Aguardando GitHub Actions completa para o commit final; sem APK GO 523 até Analyze, testes, Build Release e Upload aprovados. Validação no aparelho deve incluir selecionar pelo menos dois itens na galeria e reiniciar o app para confirmar persistência dos prints.
- OCR, avatares, Perfil, cabeçalho/banner, navegação e identidade visual permanecem protegidos.


## GO 524 — Auditoria de estatísticas por mapa
- Confirmado: KD por mapa = baixas ÷ mortes (denominador mínimo 1), sem assistências; agrupamento não separa por modo.
- HTML inclui mapas existentes apenas em partidas incompletas e exibe o contador de incompletas; Flutter ainda não inclui esses mapas nem mostra esse contador.
- HTML oferece painel expansível com vitórias, derrotas, taxa de vitória, médias K/D/A por partida, KD acumulado e últimas cinco partidas; cartão da Análise Flutter ainda não reproduz todos esses detalhes.
- Ordenação/recência exige conferir a ordem efetiva do MatchRepository antes de qualquer ajuste.
- GO 524 foi auditoria somente leitura; nenhum código de produção/OCR alterado.
- Próxima etapa proposta: GO 525 para paridade do painel detalhado e contagem de partidas incompletas, sem alterar fórmula de KD, filtros, pesquisa, paginação, miniaturas ou animações já existentes.


## GO 530 — Cartões de Desempenho por Mapas
- Referência: HTML oficial enviado em 12/12/2026. Cartões recolhidos em coluna única, largura total, 90 px de altura, miniatura full-bleed, título no topo, KD/partidas na base, cinco barras KD e seta de expansão.
- Barras KD: <1,30 vermelho; 1,30–1,59 amarelo; >=1,60 verde; sem partidas completas cinza. Manter a animação neon e as miniaturas originais versionadas em `assets/maps/`; Flutter carrega `assets/maps/maps_manifest.json` e os arquivos de imagem diretamente, sem extrair de `index.html`.
- Não alterar cálculos, filtros, ordenação, paginação ou detalhes expansíveis. OCR, avatares, Perfil, cabeçalho/banner e navegação permanecem protegidos.
- CI #636 / run ID `49038504416`, commit `13217643dfe57d0bee38f1348beee7fd02485227`: Analyze, testes, NDK, Build Release e Upload APK SUCCESS. Artifact ID `16644501163`; SHA-256 APK `5b36be4031ed36e9c393bde6124df4a0ce9068ad2ef2c7d7dc8b7ab8616dbf1f`.
- APK gerado e conferido; a validação visual no aparelho permanece separada e depende da instalação/confirmação do usuário.


## GO 531 — REGRA GLOBAL DE CAIXA ALTA
- Todo texto apresentado ao usuário no aplicativo deve ser renderizado em LETRAS MAIÚSCULAS nos idiomas português, inglês e espanhol.
- Aplicar a regra a rótulos, títulos, botões, descrições, confirmações, mensagens de estado/erro, nomes de mapas e textos dinâmicos.
- Não alterar o conteúdo original persistido apenas para atender à apresentação; transformar os textos no momento de exibição.
- Não alterar OCR, avatares, cálculos, identidade visual, Perfil, cabeçalho/banner ou navegação como consequência desta regra.
- Incluir testes de regressão para garantir que novas traduções permaneçam em maiúsculas.


## GO 531 — STATUS DE ENTREGA
- Regra global de caixa alta implementada no código e coberta por testes nos três idiomas.
- CI #646 / run ID `49043358245`, commit de código `562a5becab2cbdf43e5a23eb3c86d87cec13b130`: Analyze, testes, NDK, Build Release e Upload APK SUCCESS.
- Artifact ID `16646565849`; SHA-256 APK `3405e120f56d498bbe582c03d632819930f3936a7102122aa47e3cc11dc092a8`.
- APK disponibilizado como RIVAL_GO531.apk. A validação visual no dispositivo permanece pendente.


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


## GO 533 — RENOMEAÇÃO DO LEITOR
- Título apresentado: `LEITOR DE PARTIDAS` (PT), `MATCH READER` (EN), `LECTOR DE PARTIDAS` (ES).
- Manter o leitor em lote com limite de 20 prints, revisão e salvamento. Não alterar OCR, calibrações, regras de extração nem fluxo funcional.
- Teste de widget atualizado para o novo título.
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



## GO 535 — FIDELIDADE DAS ABAS BACKUPS E SOBRE
- Objetivo: garantir conteúdo e estrutura das abas BACKUPS e SOBRE equivalentes ao HTML oficial, sem alterar identidade visual ou textos aprovados.
- As alterações nesta etapa foram restritas ao teste `test/widget_test.dart`; não houve mudança no OCR, avatares, Perfil, banner, navegação ou conteúdo de produção.
- O teste evita rolagem aninhada frágil e confere os textos longos diretamente nas strings oficiais de `AppStrings`; comparação de privacidade alinhada à caixa alta renderizada.
- Commits de teste: `44347db0d228deb2446e5ed3d903b7eac86a3f04`, `e89ca90f5044123ddfdd0f6156a455db5ec65bdb`, `e18c86d49127533a03f2c215fdbd0b5889631fcb`, `554e7137e476c3358a5acc5e8b662efb3255a6d1`.
- CI #681 / run ID `49053328489`: SUCCESS integral — Analyze, testes, NDK, Build release APK e Upload APK.
- Artifact `rival-android-release`, ID `16649948481`; ZIP 47.021.663 bytes; SHA-256 ZIP `7690f1416fd1518f79da78037504be0d7b2077e00fcf571cf7cbcee9485dabb4`; expiração em 27/12/2026.
- APK gerado e publicado como artifact. Instalação/conferência visual no dispositivo permanece pendente de confirmação do usuário.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49053328489.
- Não iniciar nova alteração sem escopo explícito do usuário.


## GO 536 — BACKUPS / SOBRE (13/12/2026)
- Falha confirmada pelo usuário: exportação de backup. Corrigida para diálogo nativo de criação de documento Android via `public_file_saver`; preservar formato JSON oficial e fluxo de restauração.
- SOBRE: títulos, indicadores/setas e bordas dos três painéis usam paleta ciano do app; não alterar textos ou estrutura.
- Commits: `a896941477928fdbcae4efcd1391813dda440728`, `4a8e7cf2481d75b4516ff626cd6e0f27871aa18a`, `202bac59ef91b7bb97e39fa0a026eed4c3ff752b`.
- CI #686 / run ID `49054654041`: SUCCESS integral — Analyze, Run tests, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `16651077830`, ZIP 47.045.766 bytes, SHA-256 `045a5f18c9c373217417b02e5f25515be933fdb799d847d5e5a240a83118a0a8`; expira 27/12/2026.
- APK: 92.054.817 bytes, SHA-256 `1ecba9ecdc98ea051dbbcfa8c936b8247cd09accbc4a4422c8c510e437815930`.
- Link CI: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49054654041.
- Pendente: usuário validar exportação de JSON no aparelho Android. Não afirmar validação em dispositivo antes da confirmação.


## GO 537 — BACKUPS / SOBRE (13/12/2026)
- Corrigido export para salvar diretamente em Downloads/RIVAL usando `PublicFileSaver().save(...)`; mostrar confirmação/erro; manter JSON oficial e restauração.
- Setas da aba SOBRE corrigidas nos dois estados via `iconColor` e `collapsedIconColor` = `CodmColors.accent` (ciano).
- Commit: `7ca6aad2c52f3a0c1e4f092b7e7f5bc0350ea2aa`.
- CI #689 / run ID `49056019693`: SUCCESS integral — Analyze, testes, NDK, Build release APK e Upload APK.
- Artefato ID `16652285209`; ZIP 47.048.591 bytes; SHA-256 `c76965e5444308f2a2ab267935d1647b63104d1ff76ee9d088c3d3f54c07246b`.
- APK: 92.087.585 bytes; SHA-256 `a896631685e942147377abb86a3676e9aaaa6e6a6000fd1d6525801de6b7439a`.
- Pendente: validação do usuário no aparelho para exportação e cor das setas. Não declarar teste físico concluído.
- CI: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49056019693.


## GO 538 — Espaçamento KD acumulado (13/12/2026)
- Adicionado espaçamento vertical de 8 px entre os chips de estatísticas por mapa e o texto KD ACUMULADO. Nenhuma outra propriedade visual ou lógica alterada.
- Commit: `7210a19ebeb5479a2dd94047cf07abe72b08adf6`.
- CI #692 / run ID `49057546810`: SUCCESS integral — Analyze, testes, NDK, Build release APK e Upload APK.
- Artefato ID `16652582243`; ZIP 47.048.653 bytes; SHA-256 ZIP `02b9a64eda899b3d6224510838dac24636e8e4fbcb80c00c499b20f71ee928a2`.
- APK 92.087.585 bytes; SHA-256 `c0edc491ea9deaefcae285d0ed9af6e30855ca646488e8c2efd8a00c691fd995`.
- CI: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49057546810.
- Aguardar confirmação visual do usuário no aparelho.


## GO 539 — Leitor holográfico em lote (13/12/2026)
- Restaurado o visual holográfico no leitor atual em lote: degradê navy, borda/glow ciano, scanlines, feixe animado e botões holográficos. Não reintroduzir leitor individual.
- Preservados fluxo de até 20 prints, fila, miniaturas, revisão, edição, exclusão, salvamento e OCR.
- Commit final: `93e98aa18b21399a9472954cbb19b23d712885ad`. CI #695 falhou por import ausente; corrigido com import de foundation.
- CI #696 / run ID `49087707258`: SUCCESS integral — Analyze, testes, NDK, Build release APK e Upload APK.
- Artefato ID `16664899114`, ZIP 47.047.042 bytes, SHA-256 `eb53bc555d33aabee2f5803d76d258d32f10876364f4959f61c03bc94c86bade`.
- APK 92.087.585 bytes, SHA-256 `3adfe45ab7616e51261fdae53e621313529e70595a96d4879e90b49bfae0b67d`.
- Link CI: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/49087707258.
- Aguardar validação visual no aparelho.


## GO 540 — Formatação global de KD (15/12/2026)
- Regra obrigatória: todo valor exibido como KD usa ponto decimal em PT/EN/ES; nunca converter KD para vírgula.
- Usar `RivalStatsCalculator.formatKd` para novos locais de exibição de KD.
- Inclui KD normal, KD de Impacto, meta, tendência, histórico, partidas, mapas, KD acumulado e análises.
- Não alterar cálculos, classificações, cores, dados armazenados nem a formatação de outros números.
- Implementação concluída nos commits `c8d6718e2532eb424977b16cbfe60760767588c9`, `6991af05173ba3ca72dd4df84086afe727dd1950`, `af89da37e5c2c6f59c5aa3ca91fc28f0a54d6aaf` e testes finais `1cb3e699631aaf6418d87ba552dca61b7658c904`.
- CI #706 / run ID `49500203323`: SUCCESS integral; APK artifact ID `16859633522`; SHA-256 APK `7baa60284f33822b7aefda1e0aadf76033d44382e438a4a68362dc8967f041ef`.
- Validação visual no aparelho ainda pendente; ver relatório completo no Documento Mestre.


## GO 542 — Regras específicas de continuidade
- Referência visual aprovada: captura HTML dos cards VITÓRIA/DERROTA enviada em 16/12/2026. A aba Análise deve reproduzir estrutura e conteúdo completos: miniatura do print/mapa, resultado, mapa, modo, placar, baixas, mortes, assistências, KD com ponto, precisão, data, Impacto e ação EDITAR; vitória verde e derrota vermelha.
- Análise: permitir visualização ampliada do print e edição usando o mesmo fluxo central do Histórico. Não exibir ação EXCLUIR na Análise.
- Histórico/Partidas: manter edição e exclusão com confirmação e permitir ver o print ampliado. Editor deve exibir o print atual e preservar sua referência quando salvar.
- Não considerar miniatura de mapa equivalente ao print original. Usar printPartida; recorrer a printIncompleto quando aplicável. Se arquivo não estiver acessível, sinalizar ausência sem quebrar o card.
- Atualização de um registro deve refletir no Histórico, Análise e cálculos derivados. Avatares, OCR, cabeçalho/banner, Backups e Sobre são áreas protegidas.
- GO 542 ainda depende da validação da GitHub Actions para o commit final e de conferência visual/funcional no aparelho.


## GO542 — status de execução atualizado (16/12/2026)
- Commit final: `a7bb02a209c3765ac340951abc10eddfc4d6f4ae`.
- GitHub Actions #718 / run ID `49829075786`: SUCCESS integral, incluindo Analyze, testes, NDK, Build release APK e Upload APK.
- Artefato `rival-android-release`, ID `17013594124`; SHA-256 ZIP `1f58e07e001abd68bb55648704131d6720335ca2a0ad64c3a487b29f0e85da5b`; expira em 30/12/2026.
- CI não substitui validação no dispositivo. Confirmar prévia de prints locais e persistência de edição/exclusão.
- Preservar como pendência: edição de registros incompletos ainda não reproduz integralmente o comportamento HTML; não declarar paridade total até corrigir e testar.


- GO 543: compactar somente os cards de partidas da aba Análise, preservando métricas, miniaturas, cores, edição e identidade. Commit de código `6aa3d2890e15691329e411d573d5cab4c07714f1`; dimensões e espaçamentos estão documentados em `docs/PROJECT_MASTER.md`. OCR, avatares e outras abas permanecem fora do escopo.


## GO 544 — Regra de continuidade
- Feedback do usuário: compactação GO 543 ainda deixou os cards de partidas da Análise gigantes no aparelho.
- A GO 544 reduz novamente miniatura, tipografia, espaçamentos e botão EDITAR exclusivamente em `_AnalysisMatchCard`; manter todas as métricas, preview, edição, cores e conteúdo. Não alterar OCR, avatares ou outras abas.
- Commit de código: `e17faae23f4eb58add5b8d59ba1f742b80596544`. Validar CI e aguardar confirmação visual no aparelho antes de aprovar a compactação.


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


## GO 546 — Regras de timestamp e tradução de mapas
- `mapAddedAt` representa a primeira inclusão local do mapa no histórico; não confundir com a data da partida.
- Todos os registros do mesmo mapa devem compartilhar o timestamp mais antigo disponível. Partidas novas, lotes e edição não podem redefinir a idade do mapa.
- Históricos antigos sem `mapAddedAt` recebem um timestamp de primeira observação na migração. Não inferir o momento real de cadastro a partir da data da partida.
- Preservar o timestamp nos formatos de persistência e backup.
- Mostrar a idade do mapa nos cards de Perfil e Análise em PT/EN/ES, com unidades de segundos, minutos, horas, dias, meses e anos e pluralização correta.
- Traduzir todos os rótulos de quantidade de partidas/incompletas nos cards de mapas. Português deve permanecer inalterado.


### GO 546 — resultado da validação e artefato
- Código final validado no commit `c42d5b1fb54d0f4b36ebebcf646086285e1d0db8`.
- GitHub Actions #746 / run ID `50245340583`: sucesso integral; Analyze, testes, NDK, Build Release e Upload APK aprovados.
- Artefato: `rival-android-release`, ID `17204480433`; APK `app-release.apk`, 92.203.177 bytes; SHA-256 `0bbdc9f4a146c0d30593b0ffa6ae64a165f5c6a168e6f29a195885c62c0b25a8`.
- CI não substitui teste no aparelho; aguardar confirmação visual/funcional do usuário no RedMagic 7.


## GO 547 — Regras de apresentação de partidas e editores
- Não exibir K/D/A (baixas, mortes e assistências) nos cards compactos de partidas recentes do Perfil e da Análise; preservar os dados no registro e no editor.
- O texto de KD acumulado em detalhes de mapa deve usar a chave localizada accumulatedKd em PT/EN/ES.
- A idade desde a inclusão do mapa deve aparecer nos cards de partidas recentes e no histórico da Análise, não nos cards de desempenho por mapa.
- Na revisão manual de prints em lote, o mapa deve ser selecionado por dropdown com a lista reconhecida; não substituir por campo de texto livre. Manter campos de mapa e resultado compactos nos editores.
- Validação final: GitHub Actions #753 / run ID 50248094375, commit c0da1cad29829ebf6e74ae7b03a2ff56602182ec, sucesso integral em Analyze, testes, NDK, Release APK e Upload.
- Artefato rival-android-release, ID 17204699076; APK app-release.apk, 92.202.541 bytes. A validação em aparelho permanece pendente.


## GO 548 — Cards de partidas e layout dos campos
- Reexibir K/D/A nos cards recentes da aba Análise.
- Histórico usa o card completo compartilhado: miniatura do mapa, placar, KD, precisão, K/D/A, resultado/estado de completude, data e ações de editar/excluir. Análise mantém edição sem exclusão; Histórico mantém edição e exclusão.
- Campo de mapa e placar no registro manual com altura/padding mais confortáveis.
- OCR, avatares, cálculos e identidade visual global permanecem protegidos e inalterados.
- Testes automatizados cobrem K/D/A na Análise, card completo do Histórico e layout dos campos; registro incompleto é identificado como INCOMPLETA.
- Commit final: `fb5712b28274857364fabaf7814206c2ab4e2fc2`; CI #767 / run ID `50264064926`: Analyze, testes, NDK, Build Release APK e Upload SUCCESS.
- APK extraído: `/mnt/data/rival_release_767/app-release.apk`, 92.186.389 bytes. SHA-256 ZIP: `ed5923a7ecc5b82f968d789bab072c7bcb32498b083c70778a878014225c3782`; artefato ID `17211558046`.
- A validação no aparelho ainda depende de instalação e confirmação do usuário. Não confundir CI com aprovação visual/funcional.


## GO549 — regras específicas de Histórico e Últimas Partidas
- Últimas Partidas são somente leitura: não exibir botões de editar nem excluir.
- Histórico mantém ações individuais de editar e excluir em cada registro.
- A exclusão de todos os registros do Histórico deve exigir confirmação explícita e limpar somente os registros de partidas, preservando dados do perfil e preferências.
- O Histórico deve manter o card compacto aprovado; não substituir por card expandido sem autorização.
- O modal de edição deve manter rótulos e valores dentro dos limites dos campos, sem sobreposição ou corte.


### GO549 — encerramento da etapa (18/12/2026)
- Estado final de código validado no commit `1af0a15271b561056fa03baf256aaafc73498ce7`; execução GitHub Actions #779 / run ID `50286044730` aprovada integralmente.
- Analyze, Run tests, Android NDK, Build release APK e Upload APK: SUCCESS.
- APK Release: artefato `17222071578`, arquivo `app-release.apk`, 92.202.861 bytes, SHA-256 `ddd5215bc34b21b504c61d35674731e8b91c3cd8ecda1fde41aabbcc02d572fc`.
- A falha anterior da execução #775 foi corrigida no teste de widget, adicionando o callback obrigatório `onDeleteAll`; não foi necessário alterar a implementação do app para resolver essa falha.
- Histórico compacto restaurado, Últimas Partidas sem edição, exclusão total do histórico com confirmação e ajuste de dimensões do editor permanecem como escopo GO549.
- Não alterar OCR, avatares, Sobre, Backups ou identidade visual sem autorização. A aprovação de CI não substitui teste visual/funcional no aparelho; aguardar feedback do usuário.


## GO550 — Correção dos cards e integridade do arquivo principal
- A branch continha lib/main.dart com bloco do Histórico truncado e declarações duplicadas no final. Não corrigir por exclusões parciais no arquivo corrompido.
- Recuperar a partir da base estável #781 e reaplicar apenas a implementação necessária, preservando GO549.
- Histórico: card completo compartilhado com Últimas Partidas, com ações editar/excluir e exclusão total confirmada.
- Últimas Partidas na aba Análise: card compartilhado somente leitura, ação única de olho para abrir detalhes completos, incluindo tempo desde o registro do mapa.
- Não alterar Perfil recente, OCR, avatares, cálculos, banner/cabeçalho, Sobre, Backups ou demais áreas sem autorização.
- Exigir Analyze, testes, Build Release e Upload APK aprovados na mesma execução. Separar CI aprovada de validação no aparelho.


## GO561 — cards de partidas: animação e refinamento (18/12/2026)
- Aplicar as mudanças somente ao componente compartilhado `_AnalysisMatchCard` (Histórico e Análise > Últimas Partidas).
- Preservar entrada HUD do HTML via `_HudIntro`; feedback de toque escala suavemente para 0,99 e retorna ao estado normal, sem bloquear os botões de ação.
- Miniatura deve preencher a altura total disponível no card com `IntrinsicHeight`/stretch; manter largura 64 dp, `BoxFit.cover`, recorte proporcional e fallback de mapa desconhecido.
- K/D: rótulo 10 px, valor 11 px, negrito e ciano. Impacto: ícone 10 px, gap 3 px.
- Histórico continua editável/excluível; Últimas Partidas permanece somente leitura, com ação de visualizar.
- Não tocar em OCR, avatares, cálculos, Perfil, cabeçalho/banner, Sobre ou Backups.
- Não declarar concluído sem Analyze, testes, NDK, Build Release e Upload APK aprovados no mesmo workflow. CI não substitui validação visual no RedMagic 7.


- GO561: a validação CI #825 falhou em Analyze por parêntese ausente no retorno de `_AnalysisMatchCard`; correção restrita publicada no commit `accbc5718d6ebfc70746eab26c388a2b59d6928a`. Exigir nova execução integral antes de fornecer APK; validação física continua pendente.


- GO561 validada por GitHub Actions #827 (run ID `50371811307`): Analyze, testes, NDK, Build Release e Upload APK aprovados. APK verificado (92.254.940 bytes; SHA-256 `83a291e46e6977bd39efa6f566da12a2fd5a30e9ce2927e0c9f3c252218a3d8a`). A validação visual no RedMagic 7 ainda depende da instalação e confirmação do usuário.


## GO562 — Compactação do Registro Manual e ações do Histórico (18/12/2026)
- No Registro Manual, os seletores Mapa e Resultado passam a usar decoração densa e padding vertical de 8 px; a lista de mapas, valores, validação e comportamento permanecem inalterados. O seletor de Resultado recebe chave estável para teste.
- No Histórico, as ações individuais Editar e Excluir foram refinadas como botões compactos com superfície escura translúcida, borda e brilho discretos, cantos arredondados e ícones ciano/vermelho. A área de ações mantém dimensões compactas e callbacks existentes.
- Últimas Partidas na aba Análise continua somente leitura, sem botão de edição ou exclusão; a ação de visualizar permanece preservada.
- Testes atualizados para exigir os dois seletores densos com padding de 8 px e dimensões dos novos controles do Histórico.
- Alterações restritas a `lib/main.dart` e `test/widget_test.dart`. OCR, avatares, cálculos, Perfil, cabeçalho/banner, navegação, Backups e Sobre não foram alterados.
- Commit de implementação: `89712c8a8361de28b53da841556e97fdb1164961`; commit de testes: `d81cb2214dd42dad4c559e2833c156cfd3013a8f`.
- GitHub Actions, APK e validação visual no RedMagic 7: pendentes. Não considerar a etapa concluída até Analyze, testes, NDK, Build Release e Upload APK aprovados na mesma execução; depois, aguardar conferência do usuário no aparelho.


## GO568 — Estado de continuidade (18/12/2026)
- Implementação publicada em lib/main.dart: brilho do KD reduzido e animação HUD dos cards alinhada aos keyframes codmHudEnter do HTML, com replay ao reentrar nas abas Partidas e Análise sem recriar telas.
- Commit final de código: 98bca96874bf67c39fc4406d02a72c0c9e7e8f52.
- GitHub Actions #882 / run ID 50420912913: SUCCESS em Analyze, Run tests, Android NDK, Build release APK e Upload APK.
- APK verificado: 92.271.436 bytes; SHA-256 c978798f7a5e0f600a8b3558b769000d3bba5c01c4a4a3770c71a3d4d11edb1b. Artefato ID 17282310287; SHA-256 ZIP 8146020d38b91f751f6a990792595a390b48ba972ab5b38278d9bd039af91a8a.
- Documento Mestre contém relatório completo GO568. Validação visual/funcional no RedMagic 7 continua pendente da instalação e confirmação do usuário.



## GO569 — Continuidade (19/12/2026)
- Animação: Últimas Partidas 420 ms com stagger 65 ms; Histórico 400 ms com stagger 45 ms nos primeiros oito cards, mantendo todos os registros; Desempenho por Mapas usa animação de painel em 480 ms.
- _HudIntro cancela o Timer de atraso no reinício e no dispose. A correção remove a falha de teste causada por timer pendente após descarte de widget.
- Corrigido workflow para redirecionar o Gradle wrapper ao host oficial downloads.gradle.org, preservando o nome/versão da distribuição. Commit final e02786f084b266836035a5b11787db611dc1b86f.
- GitHub Actions #889 / run ID 50442136421: SUCCESS em Analyze, Run tests, Android NDK, Build release APK e Upload APK.
- APK validado: 92.271.436 bytes; SHA-256 e7d8e4c3fa65537d21d6c8ffe40e90f95f5d3aa9863391492cf4aeee363412cb. Artefato ID 17291042758; ZIP SHA-256 1ef5f23e13cce9b41c541621643caba8cfc11f695ae2a48c31408c888b668be7.
- Próxima ação: instalar GO569 no RedMagic 7 e comparar visualmente as animações com o HTML final. Não modificar OCR, avatares, Perfil, banner ou outras áreas protegidas.


## GO570 — Continuidade (19/12/2026)
- `_HudIntro` alinhado aos estágios de `codmHudEnter` do HTML (.62→1 opacity; translateY 9→-1→0; scale .992→1.002→1; brightness .88→1.06→1; sequência 65%/35%).
- Replay controla timers/controllers e observa mudança de versão; pulso neon dos cards de mapa anima borda #087DA5↔#27EAFF e glow em ciclo de 3200 ms.
- Workflow inclui `mavenCentral()` em `pluginManagement.repositories` no Android settings gerado pelo Flutter.
- Commit final: `66e1ba55346bb5d4f264dcdb845aef970583dbb5`.
- GitHub Actions #894 / run ID `50472241707`: SUCCESS integral, incluindo Analyze, testes, NDK, Build release e Upload APK.
- APK GO570 validado: 92.271.436 bytes; SHA-256 `c1811c9a6d9b02e9979051520b8afe651eaf9cf654e6c30d2f1fcfcc43d3fd28`; artefato ID `17303393084`, ZIP SHA-256 `8f27e92014036c83f8469bc921f30eb1349befdf47745369c91d8b52d7faa3a6`.
- Link: `sandbox:/mnt/data/rival_go570_894/app-release.apk`.
- Validação visual no RedMagic 7 continua pendente. GO569 havia sido reprovado visualmente pelo usuário; não presumir que GO570 corrigiu sem nova conferência.
- Preservar OCR, avatares, Perfil, banner e demais áreas protegidas.


## GO572 — Estado de continuidade (19/12/2026)
- Commit de código: `7e581213d7b9d599b81d0e7755398c3b4bcb8b8a`.
- GitHub Actions #899 / run ID `50476610741`: SUCCESS integral; Analyze, testes, Android NDK, Build release APK e Upload APK aprovados.
- APK: `/mnt/data/rival_go572_899/app-release.apk`; SHA-256 `d17cf9f981e1f3d9ad1b6576431630d522bdf8350fb068b2714412bda63a0e34`.
- Animações reforçadas em Últimas Partidas, Histórico (primeiros oito cards) e cards individuais de Desempenho por Mapas. A validação visual no RedMagic 7 ainda está pendente.
- Próximo passo: usuário instalar GO572 e avaliar se a entrada HUD agora está claramente perceptível; ajustar somente se houver feedback visual concreto.
- Não alterar OCR, avatares, Perfil, cabeçalho/banner ou áreas protegidas.

## Estado corrente — GO587 (19/12/2026)
- Etapa em execução na branch `flutter-migration`, HEAD de código `043c3ca6f08d040334dde347c8b18ddd8b6f9f11`.
- Ajustes: título/meta KD simplificados para META DE KD + SALVAR; modal de conferência em lote com ações e data azul-marinho/branco, tipografia MAPA/RESULTADO 13 px; espaçamento após PLACAR; confirmação de restauração reforçada em azul-marinho/branco.
- Arquivos: `lib/main.dart`, `lib/widgets/match_batch_queue.dart`, `lib/i18n/app_strings.dart`, `test/widget_test.dart`.
- CI/ APK ainda não confirmados. Não afirmar compilação ou entregar APK até verificar o workflow e artefato.
- Consultar a seção GO587 no Documento Mestre antes de continuar.

### Atualização de validação — GO587
- GitHub Actions #996, run ID `50519290791`: Analyze SUCCESS; Run tests SUCCESS; Build release APK ainda IN_PROGRESS; Upload APK pendente.
- HEAD consultado antes desta atualização: `4849078817f025ee148ff2b1b9ff39d0126b17c3`.
- Nenhum APK pode ser compartilhado até o workflow terminar com sucesso e o artefato ser confirmado.

## GO587 — concluída por CI (19/12/2026)
- Commit de código/testes: `4849078817f025ee148ff2b1b9ff39d0126b17c3`.
- GitHub Actions #996 / run ID `50519290791`: Analyze, Run tests, Build release APK e Upload APK = SUCCESS.
- APK: `/mnt/data/rival_go587/app-release.apk`; SHA-256 `98e8fe7ab1737afe444617d0245f8a2cbc76754460506bc952378d5a0c9fa241`; artefato ID `17322591715`.
- Escopo: modal de conferência em lote, ações/data em azul-marinho e branco, texto MAPA/RESULTADO 13 px, espaçamento pós-PLACAR, título META DE KD + botão SALVAR e confirmação de backup.
- Validação visual no RedMagic 7 ainda depende da instalação pelo usuário.


### GO587 — confirmação final do artefato (19/12/2026)
- GitHub Actions #996 / run ID `50519290791`, branch `flutter-migration`, commit `4849078817f025ee148ff2b1b9ff39d0126b17c3`: workflow concluído com `success`; Analyze, Run tests, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17322591715`, não expirado no momento da verificação; ZIP de 47.275.269 bytes.
- APK extraído e validado: `/mnt/data/rival_apk/app-release.apk`, 92.615.532 bytes; SHA-256 `98e8fe7ab1737afe444617d0245f8a2cbc76754460506bc952378d5a0c9fa241`. Arquivo ZIP passou no teste de integridade.
- Link da execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50519290791.
- APK entregue ao usuário. Validação visual e funcional no RedMagic 7 permanece pendente até instalação e feedback do usuário.
- Próxima etapa deve aguardar novo comando explícito do usuário; preservar todas as áreas protegidas e decisões aprovadas.


## GO588 — Estado e continuidade (19/12/2026)
- Ajustes solicitados nos prints: MAPA branco/negrito e menor; PLACAR branco/negrito; rótulo e valor RESULTADO menores; texto PRONTO PARA CONFERÊNCIA completo em até duas linhas.
- Implementação em lib/widgets/match_batch_queue.dart; testes em test/widget_test.dart.
- MAPA/RESULTADO 12 px, branco, peso 900; rótulos 11 px; PLACAR 14 px, branco, peso 900; status com duas linhas, sem ellipsis. Altura dos controles preservada.
- Commits de código/testes: 0264fc4d8da1e8c135d3cbb005f5bfa68b326fcb, 286231dea0eb3b4674aa715de7e7b2792a7e1273, be9436edde5984e330532fe2b2e7bfe1b328d457.
- Actions #1004 / run ID 50521090034 ainda aguardando; verificar Analyze, testes, Build release APK, Upload APK antes de entregar.
- Não alterar OCR, avatares, cálculos, banner, identidade visual ou áreas fora do escopo.
- Após CI, fornecer APK GO588 e aguardar validação no RedMagic 7.


## GO588 — validação final e artefato (19/12/2026)
- Ajustes solicitados a partir dos prints da tela Partidas: valores de MAPA e RESULTADO com tipografia reduzida, branca e em negrito; rótulos MAPA/RESULTADO reduzidos; valor do PLACAR branco e em negrito; status `PRONTO PARA CONFERÊNCIA` sem truncamento, com quebra de linha quando necessário. Altura dos controles preservada.
- GitHub Actions #1004 / run ID `50521090034`, branch `flutter-migration`, commit `be9436edde5984e330532fe2b2e7bfe1b328d457`: workflow concluído com `success`; Analyze, Run tests, Build release APK e Upload APK aprovados.
- Artefato `rival-android-release`, ID `17323068279`, ZIP de 47.276.650 bytes, não expirado no momento da verificação.
- ZIP validado sem erros; APK extraído em `/mnt/data/rival_go588/app-release.apk`, 92.615.532 bytes; SHA-256 `f860f4cb22873d9fe5dd05bb486a8d29d730a70f851ba810c9cb754fa3b0713e`.
- Execução: https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50521090034.
- APK GO588 entregue. Validação visual no RedMagic 7 permanece pendente de instalação e retorno do usuário.


## GO589 — estado da etapa (19/12/2026)
- Implementado na branch `flutter-migration`: mapa/placar dos cards de revisão em lote brancos e em negrito; botão SALVAR PARTIDAS SELECIONADAS em azul-marinho `#0B1D35`, branco e negrito.
- Cada card mensal do Histórico agora mostra no cabeçalho o botão EXCLUIR MÊS com o mesmo botão circular vermelho de lixeira usado nos cards de partidas. Ação pede confirmação e remove todos e somente os registros daquele mês, mesmo com filtro de busca ativo.
- Persistência mensal em operação única; demais meses são preservados.
- Arquivos: `lib/main.dart`, `lib/widgets/match_batch_queue.dart`, `test/widget_test.dart`.
- Commits de código/testes: `96897ca945715df883ee424a5e8d8ae4f9dbf12a`, `9c181e20c199e2a3be996c15ba8866f49b876b87`, `787c9a114dcbcb12ccd99681cb897feb7214d9fe`, `b7e97a9882a43cf604db139aaf346bf704e502f4`, `44fa675dff24ff5ad40fca4a78651c427825d607`.
- CI/ APK pendentes. Confirmar Analyze, testes, Build release APK e Upload APK antes de entregar.
- Não alterar OCR, avatares, cálculos, banner ou áreas protegidas.


### GO589 — compilação e artefato confirmados
- GitHub Actions #1014 concluída com SUCCESS; Analyze, Run tests, Build release APK e Upload APK aprovados.
- Commit de código validado: `207ffd552b1339fb96f1c9bdde89b0d44a3073ab`.
- Artifact ID: `17324217524`, nome `rival-android-release`.
- APK entregue como `RIVAL-GO589.apk`; SHA-256 `bf4c02073d91852a9c623fb221a7007d4e66043490d4109335d387fa1b11dffd`.
- Workflow: `https://github.com/codmstats1-sys/Codm-Stats/actions/runs/50524031486`.
- A alteração documental posterior não modifica o binário validado.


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


## GO595 — suavização das animações dos cards de partidas (19/12/2026)
- Escopo autorizado: suavizar o efeito contínuo verde/vermelho dos cards do Histórico e de Últimas Partidas da aba Análise, mantendo o mesmo tipo de animação.
- Paleta alterada para verde claro suave (#75CFA2 / #9BE2BC) e vermelho claro suave (#E59AA8 / #F0B2BC).
- Reduzida a intensidade do brilho externo, a espessura/contraste do contorno animado e a opacidade/altura do feixe móvel. Movimento contínuo e diferenciação entre vitória/derrota preservados.
- Não alterar dimensões, conteúdo, miniaturas, controles, ações, cálculos, OCR, avatares, cabeçalho/banner ou outras telas.
- Código em lib/main.dart. Validação de Analyze, testes, NDK, Build Release APK e Upload APK pendente em uma única execução final; não gerar APK intermediário.
- Validação visual no aparelho permanece separada da CI.


## GO596 — reforço das cores das animações e dos três anéis do Perfil (19/12/2026)
- Solicitação: tornar o verde de vitória e o vermelho de derrota dos cards do Histórico/Últimas Partidas mais visíveis; clarear vermelho, amarelo e verde dos três anéis do Perfil (KD, KD de Impacto e Taxa de Vitórias).
- Cards: paleta atualizada para verde #52D68A / #A0F0B9 e vermelho #F07885 / #FFB0B8. Glow externo, contorno animado e feixe móvel receberam reforço moderado; animação contínua e distinção vitória/derrota preservadas.
- Anéis do Perfil: novas cores exclusivas #EF5350, #FFE066 e #39D98A. As cores gerais dos demais indicadores permanecem inalteradas.
- Mantidos dimensões, espessuras, estrutura, textos, miniaturas, controles, cálculos, faixas de classificação, OCR, avatares, cabeçalho/banner e demais telas.
- Arquivos: lib/main.dart, lib/theme/rival_theme.dart e test/widget_test.dart. Teste automatizado registra a nova paleta dos três anéis.
- Commits: tema `5c13b9fb4589485a155ddfe44ae09cb84e651de0`; código `179ada775ba2019fdec1091c7190a0c45650c504`; teste `99d3b6fd406268fb1ea399a2e6c5e721b34959eb`.
- Aguardar uma única execução final de Analyze, Run tests, Preinstall NDK, Build release APK e Upload APK. Não entregar APK intermediário; validação visual no aparelho permanece separada.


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


## GO605 — remover invasão visual da animação no interior dos cards (19/12/2026)
- Feedback: mesmo após o recorte perimetral da GO600, o efeito ainda aparentava entrar na face interna dos cards.
- Causa técnica tratada: a pintura anterior combinava recorte por diferença de caminhos com traço de brilho de 2,2 px e segmento de 1,5 px. O brilho e a espessura tornavam o efeito visualmente largo junto à borda.
- Correção: removidos completamente o glow e a camada de brilho. A animação passa a desenhar somente uma trilha de 1,0 px e um segmento móvel de 1,25 px, diretamente sobre o caminho arredondado do perímetro, com recorte pelo raio externo do card. Não há preenchimento, shader, blur ou pintura da face interna.
- Mantidos movimento contínuo, comprimento do segmento, paleta aprovada, dimensões, espaçamento, textos, miniaturas e ações.
- Escopo compartilhado: Histórico da aba PARTIDAS e Últimas Partidas da aba ANÁLISE. Nenhuma alteração em OCR, avatares, cálculos, cabeçalho/banner ou outras telas.
- Arquivos: lib/main.dart, docs/PROJECT_MASTER.md e docs/CONTINUITY_RULES.md. Validação CI/APK obrigatória; teste visual no RedMagic 7 continua necessário.

## GO606 — atualizar a mensagem de conclusão ao trocar idioma
- Corrige o caso em que a fila de análise mantém uma mensagem de conclusão já traduzida no idioma anterior, mesmo depois de o usuário alterar o idioma do aplicativo.
- `MatchBatchQueue.didUpdateWidget` detecta a troca de idioma e atualiza somente a mensagem `batchCompleteHint` quando ela está sendo exibida; outros avisos e estados não são sobrescritos.
- Traduções PT/EN/ES já existentes foram preservadas. Nenhum texto ou regra de OCR foi alterado.
- Teste de widget reproduz a análise em português, troca o idioma para inglês e confirma a atualização imediata da mensagem.
- Escopo: `lib/widgets/match_batch_queue.dart` e `test/widget_test.dart`; documentação atualizada. Layout, estilo, animações, OCR, avatares, cálculos e demais telas permanecem inalterados.
- Validar Analyze, testes, NDK, Build release APK e Upload APK na mesma execução CI. A compilação não substitui a inspeção visual no aparelho.



## GO607 — cor do botão Editar na fila de análise
- Cor do contorno e ícone do botão Editar ajustada de `#20DFFF` para ciano elétrico `#00DFFF`, alinhado à recomendação visual aprovada pelo usuário.
- Botões Visualizar e Excluir preservados; Excluir continua vermelho `#FF4965`.
- Nenhuma alteração de tamanho, forma, espaçamento, interação ou layout.
- Teste de widget verifica a cor do ícone Editar.
- Escopo restrito ao botão Editar dos cartões de resultado do leitor de partidas.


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


## GO — Padronização dimensional dos campos do registro manual
- Mantida a organização original: Baixas, Mortes e Assistências na primeira linha; Impacto e Precisão na segunda.
- Impacto e Precisão passam a ter a mesma largura individual dos campos da primeira linha, centralizados nas respectivas metades da segunda linha. A disposição de duas colunas permanece.
- A altura interna dos cinco campos já era compartilhada pelo mesmo componente (`_manualMetricField`, campo de 46 px); não foi alterada.
- Aba Perfil, cálculos, OCR, avatares, banner, navegação e dados do registro permanecem fora do escopo e inalterados.
- Aguardando validação CI e geração do APK; validação visual no aparelho é separada.


## Correção — dimensões dos campos do registro manual (25/12/2026)
- Revertida a alteração incorreta que estreitava e centralizava Impacto e Precisão. Restaurada a distribuição original de largura: três campos na primeira linha e dois campos preenchendo a segunda linha.
- Redução uniforme nos cinco campos do registro manual: altura do campo de entrada de 46 px para 38 px, padding vertical externo de 6 px para 4 px, padding interno vertical de 10 px para 6 px e fonte do valor de 18 px para 16 px.
- Não foram alterados os títulos, ícones, cores, ordem, estrutura das linhas, lógica de salvamento ou validações.
- A aba Perfil não foi modificada.
- Aguardando CI e APK; inspeção visual em aparelho necessária para confirmar a proporção.


## Implementação dos cinco ícones universais — 25/12/2026
- Incorporados no código Flutter os cinco ícones ciano de referência em PNG com transparência, codificados no componente reutilizável `_MetricIcon`: mira (Baixas), pessoa com X (Mortes), aperto de mãos (Assistências), raio (Impacto) e alvo concêntrico (Precisão).
- Fora dos cards o ícone é exibido no ciano neon original; dentro dos cards o mesmo PNG recebe filtro branco, preservando a transparência e o brilho.
- Atualizados: campos do Registro Manual; estatísticas dos cards de partidas; estatísticas de análise ofensiva; chips de desempenho por mapa. Os cinco campos do Registro Manual permanecem na disposição existente, com altura compacta.
- A aba Perfil permanece excluída: as áreas `_ProfileRing`, `_ProfileNumber`, `_ProfileMini` e `ProfileRecentMatches` não foram editadas. A busca confirmou que `ProfileRecentMatches` não reutiliza o card alterado.
- O componente de ícone usa bytes PNG embutidos em Dart, sem adicionar dependências ou alterar a lista de assets.
- CI e APK ainda precisam ser verificados; a validação visual no aparelho continua pendente.


## Padronização técnica da marca RIVAL — 25/12/2026

A nomenclatura técnica ativa do aplicativo foi padronizada para RIVAL: pacote Flutter `rival`, classe `RivalStatsCalculator`, classe raiz `RivalApp`, serviço `rival_ocr_service.dart`, calculadora `rival_stats_calculator.dart`, tema `rival_theme.dart` e cache `rival-cache-`. Os registros históricos de execuções e URLs anteriores foram preservados como histórico do repositório.


## Atualização — limpeza da marca e backups (25/12/2026)
- Repositório oficial: https://github.com/codmstats1-sys/RIVAL. Branch de trabalho: `rival-base-1283-clean`.
- Novos backups Flutter são exportados com `rival-backup`; a restauração mantém suporte ao formato legado `codm-stats-backup` para preservar compatibilidade.
- Teste de exportação atualizado para exigir `rival-backup`; fixture de restauração legada mantida.
- CI #1477 falhou porque uma expectativa de teste ainda exigia `codm-stats-backup`. CI #1478 passou integralmente e gerou `rival-android-release` (45.989.684 bytes), artifact ID `17879953028`, commit `8f799642509488b34fc8ac40af021cbac8ddad56`.
- Referências antigas em `sw.js` e chaves/formatos do HTML foram identificadas como compatibilidade ou contratos de dados; não remover em substituição global. O HTML ainda contém textos visíveis e metadados CODM STATS e requer uma etapa de migração controlada, separada dos identificadores persistidos.
- Os documentos históricos ainda contêm URLs de execuções antigas com o slug anterior do repositório. O registro histórico foi preservado; a URL canônica atual deve usar `codmstats1-sys/RIVAL`.
- A limpeza global de marca ainda não está concluída. Não houve alteração visual, OCR, avatares ou Perfil nesta etapa.


## Migração de assets Flutter para independência do HTML — 26/12/2026
- Recursos extraídos uma única vez da referência legada e versionados na branch `rival-base-1283-clean`: 14 miniaturas (`assets/maps/map_01.jpg` a `map_14.jpg`), `assets/maps/maps_manifest.json` e `assets/trophy_animation.webp`.
- O runtime Flutter já carrega esses recursos por `rootBundle`; a etapa de build-time que executava `tool/extract_rival_assets.py` foi removida de `.github/workflows/android-ci.yml` (commit `b6d310c958c2131a47c71879d3581a3db2ce3b01`). O extrator foi excluído (commit `345e96f5634674be8abcac6a1ad85480db8686eb`).
- O arquivo `index.html` permanece no repositório para a estrutura PWA legada: `sw.js` e `manifest.webmanifest` ainda o referenciam. A remoção física do HTML não faz parte desta etapa.
- CI #1482 e #1483, executadas com o workflow sem extração HTML: Analyze, testes e pré-instalação do NDK aprovados em ambas; build release APK ainda em andamento no momento deste registro. Não declarar independência validada nem distribuir APK até o Build e Upload passarem na execução #1483.
- Nenhuma alteração visual, OCR, avatares ou Perfil foi feita nesta migração.


## Integração seletiva sobre a compilação final #1504
- Base imutável de referência: commit `d207b66485c14ec79e65f2ce7b8b32509a5b61c3` (GitHub Actions #1504, run ID `51890251646`, concluída com sucesso).
- Branch isolada de integração: `rival-final-1504-integrations`. A branch `flutter-migration` e o commit-base #1504 não são sobrescritos.
- Escopo autorizado: widget Android 4×2 com marca RIVAL, últimas cinco partidas completas, KD consolidado e variação contra as cinco partidas completas anteriores; adaptação de largura para tablets acima de 600 dp.
- A adaptação para tablets preserva a composição mobile até 600 dp e não envolve a aba Perfil no enquadramento de largura adaptativa.
- O widget usa o idioma do dispositivo (pt/en/es), exibe KD global pela fórmula (baixas + assistências) ÷ mortes e só calcula tendência quando há pelo menos dez partidas completas.
- Sincronização do widget após abertura do app, alteração do histórico, restauração de backup e mudança de idioma. O launcher/Android controla a frequência efetiva de atualização.
- Elementos protegidos da #1504: tela de carregamento e ícone oficiais, banner, Perfil, OCR e avatares. Não importar o `main.dart` completo das compilações posteriores, pois a comparação identificou referências antigas de inicialização/tema e configuração divergente de assets.
- A CI mantém as etapas de instalação e verificação por hash dos assets oficiais da #1504 e acrescenta apenas a instalação dos recursos nativos do widget.
- Estado: implementação inicial portada; pendente validação por GitHub Actions (Analyze, testes, Build Release e Upload APK) e conferência do conteúdo do APK. Não declarar entrega final antes da CI aprovada.


## Widget correction — 2026-12-26
- User reported Android launcher error: widget displays “Não é possível carregar o widget” on the RedMagic launcher.
- Investigation of build #1531 confirmed the CI generated the provider for namespace `com.example.rival` and compiled the APK successfully; this does not prove runtime RemoteViews compatibility.
- Corrective change: replaced the generic `<View>` divider in `rival_home_widget.xml` with a `TextView` divider, retaining the same 1dp width, 54dp height, margins and color, to avoid unsupported RemoteViews view inflation.
- Correction commit: `de0bf8adb8f3933280619237d97b2cb5565178b5`.
- Pending: build a new APK and verify widget rendering on the physical device. Do not mark widget integration complete until device validation.


## GO — compactação do widget da tela inicial (26/12/2026)
- Feedback visual no RedMagic 7: widget ocupava altura excessiva, deixava grande área vazia, truncava o título e mostrava a marca espremida; somente três resultados ficavam visíveis apesar de haver cinco slots.
- Ajuste restrito aos recursos nativos do widget na branch isolada `rival-final-1504-integrations`: formato compacto horizontal 4×1, altura mínima 66dp, largura mínima 260dp, sem redimensionamento vertical; marca reduzida para 58×34dp, espaçamentos e separador compactados, KD reduzido para 40dp e cinco resultados dimensionados para 22×24dp.
- Arquivos alterados: `platform/android/app/src/main/res/layout/rival_home_widget.xml`, `platform/android/app/src/main/res/xml/rival_home_widget_info.xml`, `platform/android/app/src/main/res/values/rival_widget_styles.xml`.
- Preservados dados exibidos, cálculo de KD, tendência, cores de vitória/derrota, idioma e integração Flutter. Não alterar branch `flutter-migration), base #1504, Perfil, OCR, avatares, ícone, banner ou tela de carregamento.
- Commits de layout: `729b51db6a056f0984fc0671c8e95e8371b30e3e`, `ff34775ddb4f65ecc8c52035557df573aef7404d`, `368bf3e2fc7b778c817f69c1c47da961d4ec367d`.
- Aguardando CI completa (Analyze, testes, Build Release e Upload APK). Depois, validar tamanho e distribuição no RedMagic 7; launcher pode impor limites próprios de células/dimensões.


## GO — correção de dados ausentes no widget e refinamento da marca (26/12/2026)
- Após instalar a #1536, usuário confirmou que o widget ficou mais compacto, porém os cinco resultados e o KD continuaram como traços apesar de existir histórico salvo.
- Diagnóstico do código: `RivalHomeWidgetService.buildSnapshot` filtrava exclusivamente por `MatchRecord.isComplete`. Esse getter também depende do catálogo atual de mapas/modos e da validação de placar; partidas históricas válidas podem ser excluídas quando o catálogo evolui. O widget agora seleciona registros persistidos com campos obrigatórios não pendentes, data válida, mapa/placar preenchidos e resultado reconhecido, sem reaplicar a validação do catálogo de placares. Cálculo de KD, ordenação por data, idioma, limite das cinco partidas e comparação das cinco anteriores foram mantidos.
- Teste de regressão adicionado para partida salva em mapa fora do catálogo atual, demonstrando que a partida entra no widget mesmo quando `MatchRecord.isComplete` rejeita a regra de placar.
- Arquivos: `lib/services/rival_home_widget_service.dart` e `test/rival_home_widget_service_test.dart`.
- Commits: serviço `68c5503b4f097033916526c9df1bc3ef487e4896`; teste `92b18e5e5c36a4e4dee78fa62e4ac3d58e44e0a2`.
- Pendente: CI completa e validação no RedMagic 7. Se os registros reais tiverem campos pendentes ou resultado fora dos valores reconhecidos, a elegibilidade ainda deve ser verificada com amostra anonimizada do histórico. Não afirmar correção no aparelho até novo teste.
