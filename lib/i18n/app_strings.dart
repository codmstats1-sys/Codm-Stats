class AppStrings {
  AppStrings(this.language);

  final String language;

  static const supported = ['pt', 'en', 'es'];

  static const _values = <String, Map<String, String>>{
    'pt': {
      'avatarTitle':'ESCOLHER AVATAR','winRate':'TAXA DE VITÓRIAS','understandIndicators':'ENTENDA CADA INDICADOR','normalKdHelp':'Mostra sua relação entre eliminações e mortes, considerando também as assistências. Cálculo: (baixas + assistências) ÷ mortes.','impactKdHelp':'Mede seu impacto médio registrado nas partidas, independentemente de baixas, mortes, assistências ou K/D normal. Média dos Impactos preenchidos ÷ 100. Partidas sem Impacto são excluídas.','winRateHelp':'Vitórias ÷ partidas completas × 100. O anel fica verde acima de 50% e amarelo em 50% ou menos.','competitiveGoal':'OBJETIVO COMPETITIVO','completeMatchesCount':'PARTIDAS COMPLETAS CONSIDERADAS: ',
      'matches':'PARTIDAS','profile':'PERFIL','analysis':'ANÁLISE','backups':'BACKUPS','about':'SOBRE',
      'save':'SALVAR PARTIDA','saved':'PARTIDA SALVA','history':'HISTÓRICO','date':'DATA DA PARTIDA','chooseDate':'ESCOLHER DATA','unknownMap':'MAPA NÃO IDENTIFICADO','mode':'MODO','map':'MAPA',
      'score':'PLACAR','kills':'BAIXAS','deaths':'MORTES','assists':'ASSISTÊNCIAS','accuracy':'PRECISÃO (%)',
      'impact':'IMPACTO','result':'RESULTADO','win':'VITÓRIA','loss':'DERROTA','incomplete':'INCOMPLETA',
      'complete':'COMPLETA','noMatches':'NENHUMA PARTIDA REGISTRADA','player':'JOGADOR','editName':'NOME DO JOGADOR',
      'language':'IDIOMA','kd':'K/D NORMAL','impactKd':'KD DE IMPACTO','wins':'VITÓRIAS','losses':'DERROTAS',
      'totalKills':'BAIXAS TOTAIS','totalDeaths':'MORTES TOTAIS','totalAssists':'ASSISTÊNCIAS TOTAIS',
      'maps':'DESEMPENHO POR MAPAS','objective':'TEMPO/OBJ','points':'PONTUAÇÃO','saveError':'NÃO FOI POSSÍVEL SALVAR A PARTIDA.','invalidScore':'PLACAR INVÁLIDO PARA O MODO DESTE MAPA.',
      'required':'PREENCHA OS CAMPOS PARA INCLUIR A PARTIDA NOS CÁLCULOS.','backupDescription':'Exporte o backup para copiar o conteúdo JSON. Para restaurar, cole o conteúdo de um backup CODM STATS válido. A restauração substitui os dados atuais.', 'exportBackup':'COPIAR BACKUP', 'restoreBackup':'RESTAURAR BACKUP', 'pasteBackup':'COLE AQUI O CONTEÚDO DO BACKUP JSON', 'cancel':'CANCELAR', 'restore':'RESTAURAR', 'backupCopied':'BACKUP COPIADO PARA A ÁREA DE TRANSFERÊNCIA.', 'backupRestored':'BACKUP RESTAURADO COM SUCESSO.', 'backupInvalid':'BACKUP INVÁLIDO OU INCOMPATÍVEL.','backupConfirm':'A restauração substituirá os dados locais correspondentes. Deseja continuar?', 'online':'ESTE APLICATIVO EXIGE CONEXÃO COM A INTERNET.',
      'independence':'Este aplicativo é um projeto independente e não oficial. Não possui vínculo com Activision, Tencent ou TiMi Studios.',
    },
    'en': {
      'avatarTitle':'CHOOSE AVATAR','winRate':'WIN RATE','understandIndicators':'UNDERSTAND EACH METRIC','normalKdHelp':'Shows your ratio of kills to deaths, also counting assists. Formula: (kills + assists) ÷ deaths.','impactKdHelp':'Measures your average recorded impact per match, independently of kills, deaths, assists, or normal K/D. Average of entered Impact values ÷ 100. Matches without Impact are excluded.','winRateHelp':'Wins ÷ complete matches × 100. The ring is green above 50% and yellow at 50% or below.','competitiveGoal':'COMPETITIVE GOAL','completeMatchesCount':'COMPLETE MATCHES CONSIDERED: ',
      'matches':'MATCHES','profile':'PROFILE','analysis':'ANALYSIS','backups':'BACKUPS','about':'ABOUT',
      'save':'SAVE MATCH','saved':'MATCH SAVED','history':'HISTORY','date':'MATCH DATE','chooseDate':'CHOOSE DATE','unknownMap':'UNKNOWN MAP','mode':'MODE','map':'MAP',
      'score':'SCORE','kills':'KILLS','deaths':'DEATHS','assists':'ASSISTS','accuracy':'ACCURACY (%)',
      'impact':'IMPACT','result':'RESULT','win':'WIN','loss':'LOSS','incomplete':'INCOMPLETE',
      'complete':'COMPLETE','noMatches':'NO MATCHES RECORDED','player':'PLAYER','editName':'PLAYER NAME',
      'language':'LANGUAGE','kd':'NORMAL K/D','impactKd':'IMPACT K/D','wins':'WINS','losses':'LOSSES',
      'totalKills':'TOTAL KILLS','totalDeaths':'TOTAL DEATHS','totalAssists':'TOTAL ASSISTS',
      'maps':'MAP PERFORMANCE','objective':'OBJECTIVE TIME','points':'POINTS','saveError':'COULD NOT SAVE THE MATCH.','invalidScore':'INVALID SCORE FOR THIS MAP MODE.',
      'required':'COMPLETE THE FIELDS TO INCLUDE THIS MATCH IN CALCULATIONS.','backupDescription':'Export your backup by copying the JSON. To restore, paste a valid CODM STATS backup. Restoring replaces the current data.', 'exportBackup':'COPY BACKUP', 'restoreBackup':'RESTORE BACKUP', 'pasteBackup':'PASTE THE BACKUP JSON CONTENT HERE', 'cancel':'CANCEL', 'restore':'RESTORE', 'backupCopied':'BACKUP COPIED TO CLIPBOARD.', 'backupRestored':'BACKUP RESTORED SUCCESSFULLY.', 'backupInvalid':'INVALID OR INCOMPATIBLE BACKUP.','backupConfirm':'Restoring will replace the corresponding local data. Do you want to continue?', 'online':'THIS APP REQUIRES AN INTERNET CONNECTION.',
      'independence':'This is an independent, unofficial app. It is not affiliated with Activision, Tencent or TiMi Studios.',
    },
    'es': {
      'avatarTitle':'ELEGIR AVATAR','winRate':'TASA DE VICTORIAS','understandIndicators':'ENTIENDE CADA INDICADOR','normalKdHelp':'Muestra tu relación entre bajas y muertes, contando también las asistencias. Fórmula: (bajas + asistencias) ÷ muertes.','impactKdHelp':'Mide tu impacto promedio registrado por partida, independientemente de bajas, muertes, asistencias o K/D normal. Promedio de los valores de Impacto registrados ÷ 100. Se excluyen las partidas sin Impacto.','winRateHelp':'Victorias ÷ partidas completas × 100. El anillo es verde por encima del 50% y amarillo en 50% o menos.','competitiveGoal':'OBJETIVO COMPETITIVO','completeMatchesCount':'PARTIDAS COMPLETAS CONSIDERADAS: ',
      'matches':'PARTIDAS','profile':'PERFIL','analysis':'ANÁLISIS','backups':'COPIAS','about':'ACERCA DE',
      'save':'GUARDAR PARTIDA','saved':'PARTIDA GUARDADA','history':'HISTORIAL','date':'FECHA DE LA PARTIDA','chooseDate':'ELEGIR FECHA','unknownMap':'MAPA DESCONOCIDO','mode':'MODO','map':'MAPA',
      'score':'MARCADOR','kills':'BAJAS','deaths':'MUERTES','assists':'ASISTENCIAS','accuracy':'PRECISIÓN (%)',
      'impact':'IMPACTO','result':'RESULTADO','win':'VICTORIA','loss':'DERROTA','incomplete':'INCOMPLETA',
      'complete':'COMPLETA','noMatches':'NO HAY PARTIDAS REGISTRADAS','player':'JUGADOR','editName':'NOMBRE DEL JUGADOR',
      'language':'IDIOMA','kd':'K/D NORMAL','impactKd':'K/D DE IMPACTO','wins':'VICTORIAS','losses':'DERROTAS',
      'totalKills':'BAJAS TOTALES','totalDeaths':'MUERTES TOTALES','totalAssists':'ASISTENCIAS TOTALES',
      'maps':'RENDIMIENTO POR MAPAS','objective':'TIEMPO/OBJ','points':'PUNTOS','saveError':'NO SE PUDO GUARDAR LA PARTIDA.','invalidScore':'MARCADOR NO VÁLIDO PARA EL MODO DE ESTE MAPA.',
      'required':'COMPLETA LOS CAMPOS PARA INCLUIR LA PARTIDA EN LOS CÁLCULOS.','backupDescription':'Exporta tu copia copiando el JSON. Para restaurar, pega el contenido de una copia válida de CODM STATS. La restauración reemplaza los datos actuales.', 'exportBackup':'COPIAR COPIA', 'restoreBackup':'RESTAURAR COPIA', 'pasteBackup':'PEGA AQUÍ EL CONTENIDO JSON DE LA COPIA', 'cancel':'CANCELAR', 'restore':'RESTAURAR', 'backupCopied':'COPIA COPIADA AL PORTAPAPELES.', 'backupRestored':'COPIA RESTAURADA CORRECTAMENTE.', 'backupInvalid':'COPIA NO VÁLIDA O INCOMPATIBLE.','backupConfirm':'La restauración reemplazará los datos locales correspondientes. ¿Quieres continuar?', 'online':'ESTA APLICACIÓN REQUIERE CONEXIÓN A INTERNET.',
      'independence':'Esta es una aplicación independiente y no oficial. No está afiliada a Activision, Tencent ni TiMi Studios.',
    },
  };

  String call(String key) =>
      _values[language]?[key] ?? _values['pt']![key] ?? key;
}
