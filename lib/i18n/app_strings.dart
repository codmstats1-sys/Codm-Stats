class AppStrings {
  AppStrings(this.language);

  final String language;

  static const supported = ['pt', 'en', 'es'];

  static const _values = <String, Map<String, String>>{
    'pt': {
      'startupPerformance':'PERFORMANCE','startupData':'DADOS','startupAccuracy':'PRECISÃO',
      'chooseLanguage':'ESCOLHER IDIOMA',
      'backupHint':"Exporte seus registros para um arquivo ou restaure um backup anterior.",
      'backupExport':"EXPORTAR BACKUP",
      'backupRestore':"RESTAURAR BACKUP",
      'backupExported':"BACKUP EXPORTADO.",
      'backupExportCancelled':"EXPORTAÇÃO CANCELADA.",
      'backupFailed':"NÃO FOI POSSÍVEL RESTAURAR O BACKUP.",
      'backupConfirm':"RESTAURAR ESTE BACKUP SUBSTITUIRÁ OS DADOS LOCAIS CORRESPONDENTES. DESEJA CONTINUAR?",
      'backupCancel':"CANCELAR",
      'backupInvalid':"ARQUIVO DE BACKUP INVÁLIDO OU INCOMPATÍVEL.",
      'backupRestored':"BACKUP RESTAURADO.",
      'legalTitle':"AVISO DE INDEPENDÊNCIA",
      'legalP1':"Este aplicativo é um projeto <b>independente e não oficial</b>. Ele <b>não é afiliado, associado, autorizado, patrocinado ou endossado</b> pela Activision Publishing, Inc., Activision Blizzard, Inc., Tencent Holdings, TiMi Studios, ou por qualquer de suas subsidiárias ou afiliadas.",
      'legalP2':"Call of Duty, Call of Duty Mobile, Warzone, Modern Warfare e todos os nomes, marcas, logotipos, personagens, imagens e elementos relacionados são marcas registradas ou marcas comerciais de seus respectivos proprietários. O uso desses nomes neste aplicativo é apenas para fins de identificação e descrição, sem intenção de violar direitos autorais ou marcas.",
      'legalP3':"Este aplicativo <b>não coleta dados de jogo diretamente</b>, não se conecta aos servidores do jogo e não oferece qualquer vantagem competitiva, item, moeda ou recurso dentro do jogo. Ele apenas organiza informações que o próprio usuário fornece.",
      'legalP4':"Estatísticas de partida são estimativas obtidas por leitura automática de imagens e podem conter erros. O usuário é responsável por conferir os dados antes de salvá-los.",
      'privacyTitle':"PRIVACIDADE E USO DE DADOS",
      'privacyP1':"Os prints de partida são processados <b>no próprio aparelho</b>. Nenhuma imagem é enviada para servidores externos e nenhuma API de terceiros é utilizada na leitura.",
      'privacyP2':"As partidas salvas ficam <b>apenas no seu aparelho</b>, na memória local do aplicativo. Desinstalar o aplicativo remove esses dados.",
      'connectionTitle':"CONEXÃO COM A INTERNET",
      'connectionP1':"Este aplicativo <b>exige conexão com a internet para funcionar</b>. Sem acesso à rede, as telas não carregam e o aplicativo não pode ser utilizado.",
      'connectionP2':"A leitura automática das estatísticas, por sua vez, é feita localmente. A internet é necessária para o carregamento e funcionamento do aplicativo como um todo.",
      'appVersionTitle':"VERSÃO DO APLICATIVO",
      'appNameInfo':"NOME: <b>RIVAL</b>",
      'appVersionInfo':"VERSÃO: <b>1.0.0</b>",
      'deleteAll':'EXCLUIR TUDO','deleteAllTitle':'EXCLUIR TODAS AS PARTIDAS?','deleteAllWarning':'Isso excluirá permanentemente todas as partidas do histórico. Essa ação não pode ser desfeita.',
      'recentMatches':'ÚLTIMAS PARTIDAS','noRecentMatches':'NENHUMA PARTIDA COMPLETA REGISTRADA','edit':'EDITAR','delete':'EXCLUIR','editMatch':'EDITAR PARTIDA','confirmDelete':'EXCLUIR ESTA PARTIDA?','deleteWarning':'Esta partida será removida dos seus registros e estatísticas. Esta ação não pode ser desfeita.','matchUpdated':'PARTIDA ATUALIZADA.','matchDeleted':'PARTIDA EXCLUÍDA.','editValidationError':'CONFIRA OS CAMPOS E O PLACAR ANTES DE SALVAR.',
      'showAll':'VER TODOS','showLess':'VER MENOS','noMapData':'Registre partidas completas para ver o desempenho por mapa.','lastMatchesKd':'KD DAS ÚLTIMAS PARTIDAS',
      'premiumInfoTitle':'RIVAL INFORMAÇÕES',
      'premiumInfoDescription':'Conheça os recursos disponíveis no RIVAL.',
      'premiumInfoFeature1':'Registre e acompanhe suas partidas.',
      'premiumInfoFeature2':'Consulte estatísticas, KD, mapas e evolução.',
      'premiumInfoFeature3':'Use os recursos de análise e organização disponíveis no aplicativo.',
      'premiumInfoNote':'Acompanhe seu desempenho e organize seus registros em um só lugar.',
      'premiumInfoClose':'FECHAR',
      'avatarTitle':'ESCOLHER AVATAR','avatarSubtitle':'ESCOLHA UM DOS 9 AVATARES DISPONÍVEIS','closeAvatar':'FECHAR','winRate':'TAXA DE VITÓRIAS','understandIndicators':'ENTENDA CADA INDICADOR','normalKdHelp':'Mostra sua relação entre eliminações e mortes, considerando também as assistências. Cálculo: (baixas + assistências) ÷ mortes. Quanto maior, melhor sua produção em relação às mortes.','impactKdHelp':'Mede seu impacto médio registrado nas partidas, sem depender de baixas, mortes, assistências ou do K/D normal. Cálculo: média dos valores de Impacto preenchidos ÷ 100. Partidas sem Impacto preenchido não entram na média.','winRateHelp':'Mostra a porcentagem de partidas vencidas sobre o total de partidas registradas. Cálculo: vitórias ÷ partidas × 100. O anel fica verde acima de 50% e amarelo em 50% ou menos.','competitiveGoal':'OBJETIVO COMPETITIVO','premiumTitle':'FASE COMPETITIVA','premiumBadge':'PREMIUM','goalPrefix':'Manter KD acima de ','currentKd':'KD ATUAL','target':'META','recentAvailable':' partidas disponíveis','premiumFootnote':'Indicadores calculados somente com as partidas salvas neste aplicativo.','completeMatchesCount':'PARTIDAS COMPLETAS CONSIDERADAS: ',
      'batchClosedPreserved':'ANÁLISE ENCERRADA. AS CAPTURAS QUE AGUARDAM ANÁLISE FORAM MANTIDAS.','batchSelectError':'Não foi possível selecionar as capturas','batchSaveError':'Não foi possível salvar o lote. As partidas continuam selecionadas para uma nova tentativa.','batchCloseAnalyzed':'FECHAR PARTIDAS ANALISADAS','batchReadError':'Não foi possível ler esta captura. Confira a imagem e tente novamente.','batchPreparing':'Preparando o leitor de partidas...','batchAnalyzingPrint':'Analisando captura {current} de {total}...','batchProgressCount':'Progresso geral: {completed} de {total} capturas concluídas.','batchNoImages':'Não há imagens aguardando análise.','batchOneImageAdded':'1 imagem adicionada à fila.','batchImagesAdded':'{count} capturas adicionadas à fila.','batchImagesAddedWithSkipped':'{added} imagens adicionadas; {skipped} ignoradas. Limite: 20 imagens de até 15 MB.','batchTitle':'LEITOR DE PARTIDAS','batchSubtitle':'Importe capturas de partidas para extrair automaticamente as estatísticas. Revise os dados identificados antes de salvá-los no histórico.','batchSelect':'IMPORTAR CAPTURAS','batchSelectPrompt':'SELECIONE AS CAPTURAS','batchFormats':'JPG, PNG · MÚLTIPLA SELEÇÃO','batchAdd':'ADICIONAR CAPTURAS','batchQueueCount':'CAPTURAS SELECIONADAS','batchQueueLimit':'Limite de 20 capturas por lote de análise.','batchAnalyze':'ANALISAR CAPTURAS SELECIONADAS','batchProcessing':'ANALISANDO CAPTURAS...','batchCurrent':'CAPTURA ATUAL','batchFinished':'ANÁLISE CONCLUÍDA','batchCompleteHint':'Análise concluída · 100%. Confira cada partida antes de salvar.','batchQueueEmpty':'Nenhuma imagem na fila.','batchProgress':'PROGRESSO GERAL',
      'batchWaiting':'AGUARDANDO','batchAnalyzing':'ANALISANDO','batchReady':'PRONTO PARA CONFERÊNCIA','batchFailed':'FALHA NA LEITURA','batchEditTitle':'CONFERIR E EDITAR PARTIDA','batchApply':'APLICAR ALTERAÇÕES','batchDeleteTitle':'REMOVER CAPTURA','batchDeleteConfirm':'Esta captura e os dados identificados serão removidos da fila.','batchRemoved':'Captura removida da fila.','batchSaving':'SALVANDO PARTIDAS SELECIONADAS...','batchSavedCount':'partidas salvas','batchReviewTitle':'CONFERIR RESULTADOS','batchSelected':'selecionada(s)','batchSaveSelected':'SALVAR PARTIDAS SELECIONADAS','batchPrint':'CAPTURA','batchSaved':'SALVA','batchMissing':'Campos pendentes','batchViewPrint':'AMPLIAR CAPTURA',
      'manualEntryTitle':'REGISTRO MANUAL','manualEntrySubtitle':'ADICIONE UMA PARTIDA MANUALMENTE','matchInformation':'INFORMAÇÕES DA PARTIDA','playerPerformance':'DESEMPENHO DO JOGADOR','matchStatistics':'ESTATÍSTICAS DA PARTIDA','matches':'PARTIDAS','profile':'PERFIL','analysis':'ANÁLISE','backups':'BACKUPS','about':'SOBRE',
      'save':'SALVAR PARTIDA','saveGoal':'SALVAR META','saveName':'SALVAR','saved':'PARTIDA SALVA','history':'HISTÓRICO','date':'DATA DA PARTIDA','chooseDate':'ESCOLHER DATA','unknownMap':'NÃO IDENTIFICADO','offlineHeading1':'SEM CONEXÃO','offlineHeading2':'COM A INTERNET','offlineMessage':'Não foi possível conectar ao servidor.\nVerifique sua conexão com a internet\ne tente novamente.','offlineRetry':'TENTAR NOVAMENTE','loading':'CARREGANDO','mode':'MODO','map':'MAPA',
      'accumulatedKd':'KD ACUMULADO',
      'score':'PLACAR','kills':'BAIXAS','deaths':'MORTES','assists':'ASSISTÊNCIAS','accuracy':'PRECISÃO',
      'impact':'IMPACTO','result':'RESULTADO','win':'VITÓRIA','loss':'DERROTA','winShort':'V','lossShort':'D','incomplete':'INCOMPLETA',
      'complete':'COMPLETA','noMatches':'NENHUMA PARTIDA REGISTRADA','player':'JOGADOR','editName':'NOME DO JOGADOR','editProfile':'EDITAR PERFIL',
      'language':'IDIOMA','kd':'K/D NORMAL','impactKd':'KD DE IMPACTO','wins':'VITÓRIAS','losses':'DERROTAS',
      'totalKills':'BAIXAS','totalDeaths':'MORTES','totalAssists':'ASSISTÊNCIAS',
      'maps':'DESEMPENHO POR MAPAS','objective':'TEMPO/OBJ','points':'PONTUAÇÃO','saveError':'NÃO FOI POSSÍVEL SALVAR A PARTIDA.','invalidScore':'PLACAR INVÁLIDO PARA O MODO DESTE MAPA.',
      'required':'PREENCHA OS CAMPOS PARA INCLUIR A PARTIDA NOS CÁLCULOS.','backupDescription':'Exporte o backup para copiar o conteúdo JSON. Para restaurar, cole o conteúdo de um backup RIVAL válido. A restauração substitui os dados atuais.', 'exportBackup':'COPIAR BACKUP', 'restoreBackup':'RESTAURAR BACKUP','selectBackupFile':'SELECIONAR ARQUIVO JSON','backupFileReadError':'NÃO FOI POSSÍVEL LER O ARQUIVO JSON.', 'pasteBackup':'COLE AQUI O CONTEÚDO DO BACKUP JSON', 'cancel':'CANCELAR', 'restore':'RESTAURAR', 'backupCopied':'BACKUP COPIADO PARA A ÁREA DE TRANSFERÊNCIA.', 'legacyBackupRestored':'BACKUP RESTAURADO COM SUCESSO.', 'legacyBackupInvalid':'BACKUP INVÁLIDO OU INCOMPATÍVEL.','legacyBackupConfirm':'A restauração substituirá os dados locais correspondentes. Deseja continuar?', 'online':'ESTE APLICATIVO EXIGE CONEXÃO COM A INTERNET.',
      'independence':'Este aplicativo é um projeto independente e não oficial. Não possui vínculo com Activision, Tencent ou TiMi Studios.',
      'editKdGoal':'META DE KD',
      'editGoal':'EDITAR META',
      'recentKd':'KD RECENTE',
      'recentDelta':'VARIAÇÃO DO KD',
      'lastFiveVsPrevious':'5 RECENTES VS. 5 ANTERIORES',
      'currentStreak':'SEQUÊNCIA ATUAL',
      'bestStreak':'MELHOR SEQUÊNCIA',
      'winStreak':'VITÓRIAS SEGUIDAS',
      'lossStreak':'DERROTAS SEGUIDAS',
      'noStreak':'SEM SEQUÊNCIA',
      'bestWinStreak':'MELHOR SEQUÊNCIA DE VITÓRIAS',
      'noBestWinStreak':'SEM VITÓRIAS REGISTRADAS',
      'trend':'TENDÊNCIA',
      'upTrend':'EM ALTA',
      'downTrend':'EM BAIXA',
      'stableTrend':'ESTÁVEL',
      'deltaComparison':'DE KD',
      'recordMore':'REGISTRE MAIS PARTIDAS',
      'goalTarget':'META DE KD:',
      'goalEmpty':'REGISTRE PARTIDAS COMPLETAS PARA ACOMPANHAR A META.',
      'goalAchieved':'META ATINGIDA!',
      'goalGap':'FALTAM',
      'goalReachedSuffix':'DE KD PARA ATINGIR A META.',
      'lastFive':'ÚLTIMAS 5 PARTIDAS','viewAllMatches':'VER TODAS',
      'originalMatchPrint':'PRINT ORIGINAL DA PARTIDA · TOQUE PARA AMPLIAR',
      'incompleteMatches':'INCOMPLETA(S)',
    },
    'en': {
      'startupPerformance':'PERFORMANCE','startupData':'DADOS','startupAccuracy':'ACCURACY',
      'chooseLanguage':'CHOOSE LANGUAGE',
      'backupHint':"Export your records to a file or restore a previous backup.",
      'backupExport':"EXPORT BACKUP",
      'backupRestore':"RESTORE BACKUP",
      'backupExported':"BACKUP EXPORTED.",
      'backupExportCancelled':"EXPORT CANCELLED.",
      'backupFailed':"COULD NOT RESTORE THE BACKUP.",
      'backupConfirm':"RESTORING THIS BACKUP WILL REPLACE THE CORRESPONDING LOCAL DATA. CONTINUE?",
      'backupCancel':"CANCEL",
      'backupInvalid':"THE BACKUP FILE IS INVALID OR INCOMPATIBLE.",
      'backupRestored':"BACKUP RESTORED.",
      'legalTitle':"INDEPENDENCE NOTICE",
      'legalP1':"This app is an <b>independent, unofficial project</b>. It is <b>not affiliated with, associated with, authorized, sponsored or endorsed</b> by Activision Publishing, Inc., Activision Blizzard, Inc., Tencent Holdings, TiMi Studios, or any of their subsidiaries or affiliates.",
      'legalP2':"Call of Duty, Call of Duty Mobile, Warzone, Modern Warfare and all related names, trademarks, logos, characters, images and elements are registered trademarks or trademarks of their respective owners. The use of these names in this app is for identification and description only, with no intent to infringe copyrights or trademarks.",
      'legalP3':"This app <b>does not collect game data directly</b>, does not connect to the game servers and offers no competitive advantage, item, currency or in-game resource. It only organizes information that the user provides.",
      'legalP4':"Match statistics are estimates obtained from automatic image reading and may contain errors. The user is responsible for checking the data before saving it.",
      'privacyTitle':"PRIVACY AND DATA USE",
      'privacyP1':"Match screenshots are processed <b>on your device</b>. No image is sent to external servers and no third-party API is used for reading.",
      'privacyP2':"Saved matches stay <b>only on your device</b>, in the app's local storage. Uninstalling the app removes that data.",
      'connectionTitle':"INTERNET CONNECTION",
      'connectionP1':"This app <b>requires an internet connection to work</b>. Without network access, the screens do not load and the app cannot be used.",
      'connectionP2':"Automatic stats reading is done locally. Internet is needed for the app to load and run as a whole.",
      'appVersionTitle':"APP VERSION",
      'appNameInfo':"NAME: <b>RIVAL</b>",
      'appVersionInfo':"VERSION: <b>1.0.0</b>",
      'deleteAll':'DELETE ALL','deleteAllTitle':'DELETE ALL MATCHES?','deleteAllWarning':'This will permanently delete every match in your history. This action cannot be undone.',
      'recentMatches':'RECENT MATCHES','noRecentMatches':'NO COMPLETE MATCHES RECORDED','edit':'EDIT','delete':'DELETE','editMatch':'EDIT MATCH','confirmDelete':'DELETE THIS MATCH?','deleteWarning':'This match will be removed from your records and statistics. This action cannot be undone.','matchUpdated':'MATCH UPDATED.','matchDeleted':'MATCH DELETED.','editValidationError':'CHECK THE FIELDS AND SCORE BEFORE SAVING.',
      'showAll':'VIEW ALL','showLess':'SHOW LESS','noMapData':'Record complete matches to view map performance.','lastMatchesKd':'LAST MATCHES K/D',
      'premiumInfoTitle':'RIVAL INFORMATION',
      'premiumInfoDescription':'Explore the features available in RIVAL.',
      'premiumInfoFeature1':'Record and track your matches.',
      'premiumInfoFeature2':'View statistics, KD, maps, and progress.',
      'premiumInfoFeature3':'Use the analysis and organization tools available in the app.',
      'premiumInfoNote':'Track your performance and organize your records in one place.',
      'premiumInfoClose':'CLOSE',
      'avatarTitle':'CHOOSE AVATAR','avatarSubtitle':'CHOOSE ONE OF THE 9 AVAILABLE AVATARS','closeAvatar':'CLOSE','winRate':'WIN RATE','understandIndicators':'UNDERSTAND EACH METRIC','normalKdHelp':'Shows your ratio of eliminations to deaths, also counting assists. Formula: (kills + assists) ÷ deaths. The higher the value, the better your output relative to your deaths.','impactKdHelp':'Measures your average recorded impact per match, independently of kills, deaths, assists, or normal K/D. Formula: average of entered Impact values ÷ 100. Matches without a recorded Impact value are excluded from the average.','winRateHelp':'Shows the percentage of matches won out of all recorded matches. Formula: wins ÷ matches × 100. The ring is green above 50% and yellow at 50% or below.','competitiveGoal':'COMPETITIVE GOAL','premiumTitle':'COMPETITIVE PHASE','premiumBadge':'PREMIUM','goalPrefix':'Keep K/D above ','currentKd':'CURRENT K/D','target':'GOAL','recentAvailable':' matches available','premiumFootnote':'Metrics are calculated only from matches saved in this app.','completeMatchesCount':'COMPLETE MATCHES CONSIDERED: ',
      'batchClosedPreserved':'ANALYSIS CLOSED. SCREENSHOTS WAITING TO BE ANALYZED WERE KEPT.','batchSelectError':'Could not select screenshots','batchSaveError':'Could not save the batch. Matches remain selected so you can try again.','batchCloseAnalyzed':'CLOSE ANALYZED MATCHES','batchReadError':'This screenshot could not be read. Check the image and try again.','batchPreparing':'Preparing the match reader...','batchAnalyzingPrint':'Analyzing screenshot {current} of {total}...','batchProgressCount':'Overall progress: {completed} of {total} screenshots completed.','batchNoImages':'There are no screenshots waiting for analysis.','batchOneImageAdded':'1 image added to the queue.','batchImagesAdded':'{count} screenshots added to the queue.','batchImagesAddedWithSkipped':'{added} images added; {skipped} skipped. Limit: 20 images up to 15 MB each.','batchTitle':'MATCH READER','batchSubtitle':'Import match screenshots to extract statistics automatically. Review the detected data before saving it to your history.','batchSelect':'IMPORT SCREENSHOTS','batchSelectPrompt':'SELECT SCREENSHOTS','batchFormats':'JPG, PNG · MULTIPLE SELECTION','batchAdd':'ADD SCREENSHOTS','batchQueueCount':'SCREENSHOTS SELECTED','batchQueueLimit':'Limit of 20 screenshots per analysis batch.','batchAnalyze':'ANALYZE SELECTED SCREENSHOTS','batchProcessing':'ANALYZING SCREENSHOTS...','batchCurrent':'CURRENT SCREENSHOT','batchFinished':'ANALYSIS COMPLETE','batchCompleteHint':'Analysis complete · 100%. Review each match before saving.','batchQueueEmpty':'No images in the queue.','batchProgress':'OVERALL PROGRESS',
      'batchWaiting':'WAITING','batchAnalyzing':'ANALYZING','batchReady':'READY FOR REVIEW','batchFailed':'READ FAILED','batchEditTitle':'REVIEW AND EDIT MATCH','batchApply':'APPLY CHANGES','batchDeleteTitle':'REMOVE SCREENSHOT','batchDeleteConfirm':'This screenshot and its result will be removed from the queue.','batchRemoved':'Screenshot removed from queue.','batchSaving':'SAVING SELECTED MATCHES...','batchSavedCount':'matches saved','batchReviewTitle':'REVIEW RESULTS','batchSelected':'selected','batchSaveSelected':'SAVE SELECTED MATCHES','batchPrint':'SCREENSHOT','batchSaved':'SAVED','batchMissing':'Pending fields','batchViewPrint':'ZOOM SCREENSHOT',
      'manualEntryTitle':'MANUAL ENTRY','manualEntrySubtitle':'ADD A MATCH MANUALLY','matchInformation':'MATCH INFORMATION','playerPerformance':'PLAYER PERFORMANCE','matchStatistics':'MATCH STATISTICS','matches':'MATCHES','profile':'PROFILE','analysis':'ANALYSIS','backups':'BACKUPS','about':'ABOUT',
      'save':'SAVE MATCH','saveGoal':'SAVE GOAL','saveName':'SAVE','saved':'MATCH SAVED','history':'HISTORY','date':'MATCH DATE','chooseDate':'CHOOSE DATE','unknownMap':'UNIDENTIFIED','offlineHeading1':'NO INTERNET','offlineHeading2':'CONNECTION','offlineMessage':'Unable to connect to the server.\nCheck your internet connection\nand try again.','offlineRetry':'TRY AGAIN','loading':'LOADING','mode':'MODE','map':'MAP',
      'accumulatedKd':'ACCUMULATED K/D',
      'score':'SCORE','kills':'KILLS','deaths':'DEATHS','assists':'ASSISTS','accuracy':'ACCURACY',
      'impact':'IMPACT','result':'RESULT','win':'WIN','loss':'LOSS','winShort':'W','lossShort':'L','incomplete':'INCOMPLETE',
      'complete':'COMPLETE','noMatches':'NO MATCHES RECORDED','player':'PLAYER','editName':'PLAYER NAME','editProfile':'EDIT PROFILE',
      'language':'LANGUAGE','kd':'NORMAL K/D','impactKd':'IMPACT K/D','wins':'WINS','losses':'LOSSES',
      'totalKills':'KILLS','totalDeaths':'DEATHS','totalAssists':'ASSISTS',
      'maps':'MAP PERFORMANCE','objective':'OBJECTIVE TIME','points':'POINTS','saveError':'COULD NOT SAVE THE MATCH.','invalidScore':'INVALID SCORE FOR THIS MAP MODE.',
      'required':'COMPLETE THE FIELDS TO INCLUDE THIS MATCH IN CALCULATIONS.','backupDescription':'Export your backup by copying the JSON. To restore, paste a valid RIVAL backup. Restoring replaces the current data.', 'exportBackup':'COPY BACKUP', 'restoreBackup':'RESTORE BACKUP','selectBackupFile':'SELECT JSON FILE','backupFileReadError':'COULD NOT READ THE JSON FILE.', 'pasteBackup':'PASTE THE BACKUP JSON CONTENT HERE', 'cancel':'CANCEL', 'restore':'RESTORE', 'backupCopied':'BACKUP COPIED TO CLIPBOARD.', 'legacyBackupRestored':'BACKUP RESTORED SUCCESSFULLY.', 'legacyBackupInvalid':'INVALID OR INCOMPATIBLE BACKUP.','legacyBackupConfirm':'Restoring will replace the corresponding local data. Do you want to continue?', 'online':'THIS APP REQUIRES AN INTERNET CONNECTION.',
      'independence':'This is an independent, unofficial app. It is not affiliated with Activision, Tencent or TiMi Studios.',
      'editKdGoal':'K/D GOAL',
      'editGoal':'EDIT GOAL',
      'recentKd':'RECENT K/D',
      'recentDelta':'K/D CHANGE',
      'lastFiveVsPrevious':'LAST 5 VS. PREVIOUS 5',
      'currentStreak':'CURRENT STREAK',
      'bestStreak':'BEST STREAK',
      'winStreak':'WIN STREAK',
      'lossStreak':'LOSS STREAK',
      'noStreak':'NO STREAK',
      'bestWinStreak':'BEST WIN STREAK',
      'noBestWinStreak':'NO WINS RECORDED',
      'trend':'TREND',
      'upTrend':'IMPROVING',
      'downTrend':'DECLINING',
      'stableTrend':'STABLE',
      'deltaComparison':'K/D',
      'recordMore':'RECORD MORE MATCHES',
      'goalTarget':'K/D GOAL:',
      'goalEmpty':'RECORD COMPLETE MATCHES TO TRACK YOUR GOAL.',
      'goalAchieved':'GOAL REACHED!',
      'goalGap':'YOU NEED',
      'goalReachedSuffix':'MORE K/D TO REACH YOUR GOAL.',
      'lastFive':'LAST 5 MATCHES','viewAllMatches':'VIEW ALL',
      'originalMatchPrint':'ORIGINAL MATCH SCREENSHOT · TAP TO ENLARGE',
      'incompleteMatches':'INCOMPLETE',
    },
    'es': {
      'startupPerformance':'RENDIMIENTO','startupData':'DATOS','startupAccuracy':'PRECISIÓN',
      'chooseLanguage':'ELEGIR IDIOMA',
      'backupHint':"Exporta tus registros a un archivo o restaura una copia anterior.",
      'backupExport':"EXPORTAR COPIA",
      'backupRestore':"RESTAURAR COPIA",
      'backupExported':"COPIA EXPORTADA.",
      'backupExportCancelled':"EXPORTACIÓN CANCELADA.",
      'backupFailed':"NO SE PUDO RESTAURAR LA COPIA.",
      'backupConfirm':"RESTAURAR ESTA COPIA REEMPLAZARÁ LOS DATOS LOCALES CORRESPONDIENTES. ¿DESEAS CONTINUAR?",
      'backupCancel':"CANCELAR",
      'backupInvalid':"EL ARCHIVO DE COPIA NO ES VÁLIDO O COMPATIBLE.",
      'backupRestored':"COPIA RESTAURADA.",
      'legalTitle':"AVISO DE INDEPENDENCIA",
      'legalP1':"Esta aplicación es un proyecto <b>independiente y no oficial</b>. <b>No está afiliada, asociada, autorizada, patrocinada ni respaldada</b> por Activision Publishing, Inc., Activision Blizzard, Inc., Tencent Holdings, TiMi Studios, ni por ninguna de sus subsidiarias o filiales.",
      'legalP2':"Call of Duty, Call of Duty Mobile, Warzone, Modern Warfare y todos los nombres, marcas, logotipos, personajes, imágenes y elementos relacionados son marcas registradas o marcas comerciales de sus respectivos propietarios. El uso de estos nombres en esta aplicación es solo para fines de identificación y descripción, sin intención de infringir derechos de autor o marcas.",
      'legalP3':"Esta aplicación <b>no recopila datos del juego directamente</b>, no se conecta a los servidores del juego y no ofrece ninguna ventaja competitiva, objeto, moneda o recurso dentro del juego. Solo organiza la información que el propio usuario proporciona.",
      'legalP4':"Las estadísticas de partida son estimaciones obtenidas por lectura automática de imágenes y pueden contener errores. El usuario es responsable de revisar los datos antes de guardarlos.",
      'privacyTitle':"PRIVACIDAD Y USO DE DATOS",
      'privacyP1':"Las capturas de partida se procesan <b>en el propio dispositivo</b>. Ninguna imagen se envía a servidores externos y no se utiliza ninguna API de terceros en la lectura.",
      'privacyP2':"Las partidas guardadas quedan <b>solo en tu dispositivo</b>, en la memoria local de la aplicación. Desinstalar la aplicación elimina esos datos.",
      'connectionTitle':"CONEXIÓN A INTERNET",
      'connectionP1':"Esta aplicación <b>exige conexión a internet para funcionar</b>. Sin acceso a la red, las pantallas no cargan y la aplicación no se puede usar.",
      'connectionP2':"La lectura automática de estadísticas se realiza localmente. Internet es necesaria para la carga y el funcionamiento general de la aplicación.",
      'appVersionTitle':"VERSIÓN DE LA APLICACIÓN",
      'appNameInfo':"NOMBRE: <b>RIVAL</b>",
      'appVersionInfo':"VERSIÓN: <b>1.0.0</b>",
      'deleteAll':'ELIMINAR TODO','deleteAllTitle':'¿ELIMINAR TODAS LAS PARTIDAS?','deleteAllWarning':'Esto eliminará permanentemente todas las partidas del historial. Esta acción no se puede deshacer.',
      'recentMatches':'ÚLTIMAS PARTIDAS','noRecentMatches':'NO HAY PARTIDAS COMPLETAS REGISTRADAS','edit':'EDITAR','delete':'ELIMINAR','editMatch':'EDITAR PARTIDA','confirmDelete':'¿ELIMINAR ESTA PARTIDA?','deleteWarning':'Esta partida se eliminará de tus registros y estadísticas. Esta acción no se puede deshacer.','matchUpdated':'PARTIDA ACTUALIZADA.','matchDeleted':'PARTIDA ELIMINADA.','editValidationError':'REVISA LOS CAMPOS Y EL MARCADOR ANTES DE GUARDAR.',
      'showAll':'VER TODOS','showLess':'VER MENOS','noMapData':'Registra partidas completas para ver el rendimiento por mapa.','lastMatchesKd':'K/D DE LAS ÚLTIMAS PARTIDAS',
      'premiumInfoTitle':'RIVAL INFORMACIÓN',
      'premiumInfoDescription':'Conoce las funciones disponibles en RIVAL.',
      'premiumInfoFeature1':'Registra y consulta tus partidas.',
      'premiumInfoFeature2':'Consulta estadísticas, KD, mapas y evolución.',
      'premiumInfoFeature3':'Usa las herramientas de análisis y organización disponibles en la aplicación.',
      'premiumInfoNote':'Sigue tu rendimiento y organiza tus registros en un solo lugar.',
      'premiumInfoClose':'CERRAR',
      'avatarTitle':'ELEGIR AVATAR','avatarSubtitle':'ELIGE UNO DE LOS 9 AVATARES DISPONIBLES','closeAvatar':'CERRAR','winRate':'TASA DE VICTORIAS','understandIndicators':'ENTIENDE CADA INDICADOR','normalKdHelp':'Muestra tu relación entre bajas y muertes, contando también las asistencias. Fórmula: (bajas + asistencias) ÷ muertes. Cuanto mayor sea el valor, mejor será tu producción en relación con tus muertes.','impactKdHelp':'Mide tu impacto promedio registrado en las partidas, sin depender de bajas, muertes, asistencias ni del K/D normal. Fórmula: promedio de los valores de Impacto registrados ÷ 100. Las partidas sin Impacto registrado no entran en el promedio.','winRateHelp':'Muestra el porcentaje de partidas ganadas sobre el total de partidas registradas. Fórmula: victorias ÷ partidas × 100. El anillo es verde por encima del 50% y amarillo en 50% o menos.','competitiveGoal':'OBJETIVO COMPETITIVO','premiumTitle':'FASE COMPETITIVA','premiumBadge':'PREMIUM','goalPrefix':'Mantener K/D por encima de ','currentKd':'K/D ACTUAL','target':'META','recentAvailable':' partidas disponibles','premiumFootnote':'Los indicadores se calculan solo con las partidas guardadas en esta aplicación.','completeMatchesCount':'PARTIDAS COMPLETAS CONSIDERADAS: ',
      'batchClosedPreserved':'ANÁLISIS CERRADO. SE CONSERVARON LAS CAPTURAS PENDIENTES DE ANÁLISIS.','batchSelectError':'No se pudieron seleccionar las capturas','batchSaveError':'No se pudo guardar el lote. Las partidas siguen seleccionadas para volver a intentarlo.','batchCloseAnalyzed':'CERRAR PARTIDAS ANALIZADAS','batchReadError':'No se pudo leer esta captura. Comprueba la imagen e inténtalo de nuevo.','batchPreparing':'Preparando el lector de partidas...','batchAnalyzingPrint':'Analizando captura {current} de {total}...','batchProgressCount':'Progreso general: {completed} de {total} capturas completadas.','batchNoImages':'No hay capturas esperando análisis.','batchOneImageAdded':'1 imagen añadida a la cola.','batchImagesAdded':'{count} capturas añadidas a la cola.','batchImagesAddedWithSkipped':'{added} imágenes añadidas; {skipped} omitidas. Límite: 20 imágenes de hasta 15 MB.','batchTitle':'LECTOR DE PARTIDAS','batchSubtitle':'Importa capturas de partidas para extraer automáticamente las estadísticas. Revisa los datos detectados antes de guardarlos en el historial.','batchSelect':'IMPORTAR CAPTURAS','batchSelectPrompt':'SELECCIONE LAS CAPTURAS','batchFormats':'JPG, PNG · SELECCIÓN MÚLTIPLE','batchAdd':'AÑADIR CAPTURAS','batchQueueCount':'CAPTURAS SELECCIONADAS','batchQueueLimit':'Límite de 20 capturas por lote de análisis.','batchAnalyze':'ANALIZAR CAPTURAS SELECCIONADAS','batchProcessing':'ANALIZANDO CAPTURAS...','batchCurrent':'CAPTURA ACTUAL','batchFinished':'ANÁLISIS COMPLETADO','batchCompleteHint':'Análisis completado · 100%. Revisa cada partida antes de guardar.','batchQueueEmpty':'No hay imágenes en la cola.','batchProgress':'PROGRESO GENERAL',
      'batchWaiting':'EN ESPERA','batchAnalyzing':'ANALIZANDO','batchReady':'LISTA PARA REVISIÓN','batchFailed':'ERROR DE LECTURA','batchEditTitle':'REVISAR Y EDITAR PARTIDA','batchApply':'APLICAR CAMBIOS','batchDeleteTitle':'ELIMINAR CAPTURA','batchDeleteConfirm':'Esta captura y su resultado se eliminarán de la cola.','batchRemoved':'Captura eliminada de la cola.','batchSaving':'GUARDANDO PARTIDAS SELECCIONADAS...','batchSavedCount':'partidas guardadas','batchReviewTitle':'REVISAR RESULTADOS','batchSelected':'seleccionada(s)','batchSaveSelected':'GUARDAR PARTIDAS SELECCIONADAS','batchPrint':'CAPTURA','batchSaved':'GUARDADA','batchMissing':'Campos pendientes','batchViewPrint':'AMPLIAR CAPTURA',
      'manualEntryTitle':'REGISTRO MANUAL','manualEntrySubtitle':'AGREGA UNA PARTIDA MANUALMENTE','matchInformation':'INFORMACIÓN DE LA PARTIDA','playerPerformance':'RENDIMIENTO DEL JUGADOR','matchStatistics':'ESTADÍSTICAS DE LA PARTIDA','matches':'PARTIDAS','profile':'PERFIL','analysis':'ANÁLISIS','backups':'COPIAS','about':'SOBRE',
      'save':'GUARDAR PARTIDA','saveGoal':'GUARDAR META','saveName':'GUARDAR','saved':'PARTIDA GUARDADA','history':'HISTORIAL','date':'FECHA DE LA PARTIDA','chooseDate':'ELEGIR FECHA','unknownMap':'NO IDENTIFICADO','offlineHeading1':'SIN CONEXIÓN','offlineHeading2':'A INTERNET','offlineMessage':'No fue posible conectar con el servidor.\nVerifica tu conexión a internet\ne inténtalo de nuevo.','offlineRetry':'INTENTAR DE NUEVO','loading':'CARGANDO','mode':'MODO','map':'MAPA',
      'accumulatedKd':'K/D ACUMULADO',
      'score':'MARCADOR','kills':'BAJAS','deaths':'MUERTES','assists':'ASISTENCIAS','accuracy':'PRECISIÓN',
      'impact':'IMPACTO','result':'RESULTADO','win':'VICTORIA','loss':'DERROTA','winShort':'V','lossShort':'D','incomplete':'INCOMPLETA',
      'complete':'COMPLETA','noMatches':'NO HAY PARTIDAS REGISTRADAS','player':'JUGADOR','editName':'NOMBRE DEL JUGADOR','editProfile':'EDITAR PERFIL',
      'language':'IDIOMA','kd':'K/D NORMAL','impactKd':'K/D DE IMPACTO','wins':'VICTORIAS','losses':'DERROTAS',
      'totalKills':'BAJAS','totalDeaths':'MUERTES','totalAssists':'ASISTENCIAS',
      'maps':'RENDIMIENTO POR MAPAS','objective':'TIEMPO/OBJ','points':'PUNTOS','saveError':'NO SE PUDO GUARDAR LA PARTIDA.','invalidScore':'MARCADOR NO VÁLIDO PARA EL MODO DE ESTE MAPA.',
      'required':'COMPLETA LOS CAMPOS PARA INCLUIR LA PARTIDA EN LOS CÁLCULOS.','backupDescription':'Exporta tu copia copiando el JSON. Para restaurar, pega el contenido de una copia válida de RIVAL. La restauración reemplaza los datos actuales.', 'exportBackup':'COPIAR COPIA', 'restoreBackup':'RESTAURAR COPIA','selectBackupFile':'SELECCIONAR ARCHIVO JSON','backupFileReadError':'NO SE PUDO LEER EL ARCHIVO JSON.', 'pasteBackup':'PEGA AQUÍ EL CONTENIDO JSON DE LA COPIA', 'cancel':'CANCELAR', 'restore':'RESTAURAR', 'backupCopied':'COPIA COPIADA AL PORTAPAPELES.', 'legacyBackupRestored':'COPIA RESTAURADA CORRECTAMENTE.', 'legacyBackupInvalid':'COPIA NO VÁLIDA O INCOMPATIBLE.','legacyBackupConfirm':'La restauración reemplazará los datos locales correspondientes. ¿Quieres continuar?', 'online':'ESTA APLICACIÓN REQUIERE CONEXIÓN A INTERNET.',
      'independence':'Esta es una aplicación independiente y no oficial. No está afiliada a Activision, Tencent ni TiMi Studios.',
      'editKdGoal':'META DE K/D',
      'editGoal':'EDITAR META',
      'recentKd':'K/D RECIENTE',
      'recentDelta':'CAMBIO DE K/D',
      'lastFiveVsPrevious':'5 RECIENTES VS. 5 ANTERIORES',
      'currentStreak':'RACHA ACTUAL',
      'bestStreak':'MEJOR RACHA',
      'winStreak':'RACHA DE VICTORIAS',
      'lossStreak':'RACHA DE DERROTAS',
      'noStreak':'SIN RACHA',
      'bestWinStreak':'MEJOR RACHA DE VICTORIAS',
      'noBestWinStreak':'SIN VICTORIAS REGISTRADAS',
      'trend':'TENDENCIA',
      'upTrend':'AL ALZA',
      'downTrend':'A LA BAJA',
      'stableTrend':'ESTABLE',
      'deltaComparison':'DE K/D',
      'recordMore':'REGISTRA MÁS PARTIDAS',
      'goalTarget':'META DE K/D:',
      'goalEmpty':'REGISTRA PARTIDAS COMPLETAS PARA SEGUIR TU META.',
      'goalAchieved':'¡META ALCANZADA!',
      'goalGap':'FALTAN',
      'goalReachedSuffix':'DE K/D PARA ALCANZAR TU META.',
      'lastFive':'ÚLTIMAS 5 PARTIDAS','viewAllMatches':'VER TODAS',
      'originalMatchPrint':'CAPTURA ORIGINAL DEL PARTIDO · TOCA PARA AMPLIAR',
      'incompleteMatches':'INCOMPLETA(S)',
    },
  };

  String mapDisplayName(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    const unknownAliases = {
      '', 'DESCONHECIDO', 'MAPA DESCONHECIDO', 'UNKNOWN',
      'MAPA NÃO IDENTIFICADO', 'NÃO IDENTIFICADO',
      'MAP NOT IDENTIFIED', 'UNIDENTIFIED', 'MAPA NO IDENTIFICADO',
      'NO IDENTIFICADO', 'DESCONOCIDO',
    };
    return unknownAliases.contains(normalized) ? call('unknownMap') : normalized;
  }

  String modeName(String value) {
    final normalized = value.trim().toUpperCase();
    const names = <String, Map<String, String>>{
      'ZONA DE CONFLITO': {
        'en': 'HARDPOINT',
        'es': 'PUNTO CALIENTE',
      },
      'LOCALIZAR E DESTRUIR': {
        'en': 'SEARCH & DESTROY',
        'es': 'BUSCAR Y DESTRUIR',
      },
      'CONTROLE': {
        'en': 'CONTROL',
        'es': 'CONTROL',
      },
      'DOMINAÇÃO': {
        'en': 'DOMINATION',
        'es': 'DOMINIO',
      },
      'PRIMEIRA LINHA': {
        'en': 'FRONTLINE',
        'es': 'PRIMERA LÍNEA',
      },
      'BAIXA CONFIRMADA': {
        'en': 'KILL CONFIRMED',
        'es': 'BAJA CONFIRMADA',
      },
    };
    if (language == 'pt') return value.toUpperCase();
    return names[normalized]?[language] ?? value.toUpperCase();
  }

  /// Localized elapsed time since a map first appeared in the history.
  String mapAddedLabel(DateTime addedAt, [DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final elapsed = now.difference(addedAt);
    final seconds = elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds;
    late final int value;
    late final String unit;
    if (seconds < 60) {
      value = seconds;
      unit = language == 'en' ? (value == 1 ? 'second' : 'seconds')
          : language == 'es' ? (value == 1 ? 'segundo' : 'segundos')
          : (value == 1 ? 'segundo' : 'segundos');
    } else if (seconds < 3600) {
      value = elapsed.inMinutes;
      unit = language == 'en' ? (value == 1 ? 'minute' : 'minutes')
          : language == 'es' ? (value == 1 ? 'minuto' : 'minutos')
          : (value == 1 ? 'minuto' : 'minutos');
    } else if (seconds < 86400) {
      value = elapsed.inHours;
      unit = language == 'en' ? (value == 1 ? 'hour' : 'hours')
          : language == 'es' ? (value == 1 ? 'hora' : 'horas')
          : (value == 1 ? 'hora' : 'horas');
    } else if (seconds < 2592000) {
      value = elapsed.inDays;
      unit = language == 'en' ? (value == 1 ? 'day' : 'days')
          : language == 'es' ? (value == 1 ? 'día' : 'días')
          : (value == 1 ? 'dia' : 'dias');
    } else if (seconds < 31536000) {
      value = (elapsed.inDays / 30).floor();
      unit = language == 'en' ? (value == 1 ? 'month' : 'months')
          : language == 'es' ? (value == 1 ? 'mes' : 'meses')
          : (value == 1 ? 'mês' : 'meses');
    } else {
      value = (elapsed.inDays / 365).floor();
      unit = language == 'en' ? (value == 1 ? 'year' : 'years')
          : language == 'es' ? (value == 1 ? 'año' : 'años')
          : (value == 1 ? 'ano' : 'anos');
    }
    if (language == 'en') return 'ADDED $value $unit AGO'.toUpperCase();
    if (language == 'es') return 'AÑADIDO HACE $value $unit'.toUpperCase();
    return 'ADICIONADO HÁ $value $unit'.toUpperCase();
  }

  String outcomeName(String value) {
    final normalized = value.trim().toUpperCase();
    if (normalized.contains('VITÓRIA') || normalized.contains('VITORIA') ||
        normalized == 'WIN' || normalized == 'VICTORY') {
      return call('win');
    }
    if (normalized.contains('DERROTA') || normalized == 'LOSS' ||
        normalized == 'DEFEAT') {
      return call('loss');
    }
    return normalized;
  }

  String call(String key) =>
      (_values[language]?[key] ?? _values['pt']![key] ?? key).toUpperCase();

  String format(String key, Map<String, String> values) {
    var text = call(key);
    for (final entry in values.entries) {
      text = text.replaceAll('{${entry.key}}'.toUpperCase(), entry.value);
    }
    return text;
  }
}
