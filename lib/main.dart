import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'i18n/app_strings.dart';
import 'models/match_record.dart';
import 'repositories/match_repository.dart';
import 'services/codm_stats_calculator.dart';
import 'services/codm_ocr_service.dart';
import 'theme/codm_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CodmStatsApp(preferences: await SharedPreferences.getInstance()));
}

class CodmStatsApp extends StatelessWidget {
  const CodmStatsApp({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CODM STATS',
        debugShowCheckedModeBanner: false,
        theme: CodmTheme.dark,
        home: CodmHomePage(repository: MatchRepository(preferences)),
      );
}

enum CodmSection {
  matches('Partidas', Icons.sports_esports_outlined),
  profile('Perfil', Icons.person_outline),
  analysis('Análise', Icons.analytics_outlined),
  backups('Backups', Icons.backup_outlined),
  about('Sobre', Icons.info_outline);

  const CodmSection(this.fallback, this.icon);
  final String fallback;
  final IconData icon;
}

class CodmHomePage extends StatefulWidget {
  const CodmHomePage({super.key, required this.repository});
  final MatchRepository repository;

  @override
  State<CodmHomePage> createState() => _CodmHomePageState();
}

class _CodmHomePageState extends State<CodmHomePage> {
  int _selectedIndex = 0;
  late String _language;
  late String _playerName;
  late List<MatchRecord> _records;

  @override
  void initState() {
    super.initState();
    _language = widget.repository.language;
    if (!AppStrings.supported.contains(_language)) _language = 'pt';
    _playerName = widget.repository.profileName;
    _records = widget.repository.getAll();
  }

  AppStrings get s => AppStrings(_language);

  Future<void> _refresh() async {
    setState(() => _records = widget.repository.getAll());
  }

  Future<void> _saveMatch(MatchRecord record) async {
    final ok = await widget.repository.save(record);
    if (!mounted) return;
    if (ok) await _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s('saved') : s('saveError'))),
    );
  }

  Future<void> _afterBackupRestore() async {
    if (!mounted) return;
    setState(() {
      _records = widget.repository.getAll();
      _playerName = widget.repository.profileName;
      _language = widget.repository.language;
      if (!AppStrings.supported.contains(_language)) _language = 'pt';
    });
  }

  Future<void> _setLanguage(String value) async {
    await widget.repository.saveLanguage(value);
    if (mounted) setState(() => _language = value);
  }

  Future<void> _setName(String value) async {
    await widget.repository.saveProfileName(value);
    if (mounted) setState(() => _playerName = value);
  }

  @override
  Widget build(BuildContext context) {
    final labels = [s('matches'), s('profile'), s('analysis'), s('backups'), s('about')];
    final pages = <Widget>[
      MatchEntryScreen(strings: s, records: _records, onSave: _saveMatch),
      ProfileScreen(strings: s, name: _playerName, records: _records,
          onNameChanged: _setName, language: _language, onLanguageChanged: _setLanguage),
      AnalysisScreen(strings: s, records: _records),
      BackupScreen(strings: s, repository: widget.repository, onRestored: _afterBackupRestore),
      AboutScreen(strings: s),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _CodmHeader(),
            Expanded(child: IndexedStack(index: _selectedIndex, children: pages)),
          ],
        ),
      ),
      bottomNavigationBar: _CodmBottomNavigation(
        selectedIndex: _selectedIndex,
        labels: labels,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _CodmHeader extends StatelessWidget {
  const _CodmHeader();

  @override
  Widget build(BuildContext context) => Container(
        height: 66,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [
            Color(0xFF0B2030), Color(0xFF071522), Color(0xFF030A11),
          ]),
          border: Border(bottom: BorderSide(color: CodmColors.line)),
        ),
        alignment: Alignment.centerLeft,
        child: const Text('CODM STATS', style: TextStyle(
          color: CodmColors.text, fontSize: 17, fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        )),
      );
}

class _CodmBottomNavigation extends StatelessWidget {
  const _CodmBottomNavigation({
    required this.selectedIndex, required this.labels, required this.onSelected,
  });
  final int selectedIndex;
  final List<String> labels;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
        height: 74,
        decoration: const BoxDecoration(
          color: CodmColors.background,
          border: Border(top: BorderSide(color: CodmColors.line)),
        ),
        child: Row(children: [
          for (var i = 0; i < CodmSection.values.length; i++)
            Expanded(child: InkWell(
              onTap: () => onSelected(i),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(CodmSection.values[i].icon, size: 22,
                    color: selectedIndex == i ? CodmColors.accent : CodmColors.text),
                const SizedBox(height: 4),
                Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                    color: selectedIndex == i ? CodmColors.accent : CodmColors.text)),
                const SizedBox(height: 3),
                Container(width: selectedIndex == i ? 18 : 0, height: 2,
                    color: CodmColors.accent),
              ]),
            )),
        ]),
      );
}

class MatchEntryScreen extends StatefulWidget {
  const MatchEntryScreen({super.key, required this.strings, required this.records, required this.onSave});
  final AppStrings strings;
  final List<MatchRecord> records;
  final ValueChanged<MatchRecord> onSave;

  @override
  State<MatchEntryScreen> createState() => _MatchEntryScreenState();
}

class _MatchEntryScreenState extends State<MatchEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _score = TextEditingController();
  final _points = TextEditingController();
  final _kills = TextEditingController();
  final _deaths = TextEditingController();
  final _assists = TextEditingController();
  final _accuracy = TextEditingController();
  final _impact = TextEditingController();
  final _objectiveTime = TextEditingController();
  final _imagePicker = ImagePicker();
  final _ocr = CodmOcrService();
  bool _readingScreenshot = false;
  String _map = '';
  String _outcome = '';
  DateTime? _date;

  static const _maps = [
    'DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS','MELTDOWN',
    'HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL','CROSSROADS STRIKE',
  ];

  @override
  void dispose() {
    _score.dispose(); _points.dispose(); _kills.dispose(); _deaths.dispose(); _assists.dispose();
    _accuracy.dispose(); _impact.dispose(); _objectiveTime.dispose(); _ocr.dispose(); super.dispose();
  }

  String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  String _modeForMap(String map) => MatchRecord.modeForMap(map);

  Future<void> _readScreenshot() async {
    if (_readingScreenshot) return;
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );
    if (image == null || !mounted) return;
    setState(() => _readingScreenshot = true);
    try {
      final result = await _ocr.recognizeFile(image.path);
      if (!mounted) return;
      final detectedMap = result.detectedMap;
      final detectedOutcome = result.detectedOutcome;
      final detectedScore = result.detectedScore;
      setState(() {
        if (detectedMap != null && _maps.contains(detectedMap)) {
          _map = detectedMap;
        }
        if (detectedOutcome != null) _outcome = detectedOutcome;
        if (detectedScore != null) _score.text = detectedScore;
        // Estatísticas só são aceitas quando a linha destacada do time azul
        // foi identificada com confiança. Nunca usar a tabela vermelha.
        if (result.rowDetectionConfident) {
          if (result.kills != null) _kills.text = result.kills.toString();
          if (result.deaths != null) _deaths.text = result.deaths.toString();
          if (result.assists != null) _assists.text = result.assists.toString();
          if (result.impact != null) _impact.text = result.impact.toString();
          if (result.accuracy != null) {
            _accuracy.text = result.accuracy!.toString().replaceAll('.', ',');
          }
        }
      });
      // Exibir e revisar exclusivamente os oito campos autorizados,
      // na mesma ordem definida para o preenchimento do formulário.
      final found = <String>[
        if (detectedMap != null) 'MAPA: $detectedMap',
        if (detectedScore != null) 'PLACAR: $detectedScore',
        if (result.kills != null) 'BAIXAS: ${result.kills}',
        if (result.deaths != null) 'MORTES: ${result.deaths}',
        if (result.assists != null) 'ASSISTÊNCIAS: ${result.assists}',
        if (result.accuracy != null) 'PRECISÃO: ${result.accuracy}%',
        if (result.impact != null) 'IMPACTO: ${result.impact}',
        if (detectedOutcome != null) 'RESULTADO: $detectedOutcome',
      ];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(!result.rowDetectionConfident
          ? 'Não foi possível confirmar o jogador destacado do time azul. Estatísticas não preenchidas; confira manualmente.'
          : found.isEmpty
            ? 'Não foi possível reconhecer os dados. Confira o print e preencha manualmente.'
            : 'Reconhecido: ${found.join(' · ')}')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao ler o print: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _readingScreenshot = false);
    }
  }

  void _save() {
    final missing = <String>[];
    if (_map.isEmpty || _map == 'DESCONHECIDO') missing.add('map');
    final mode = _modeForMap(_map);
    if (mode.isNotEmpty && !MatchRecord.isValidScoreForMap(_map, _score.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings('invalidScore'))),
      );
      return;
    }
    if (_score.text.trim().isEmpty) missing.add('score');
    if (_kills.text.trim().isEmpty) missing.add('k');
    if (_deaths.text.trim().isEmpty) missing.add('d');
    if (_assists.text.trim().isEmpty) missing.add('a');
    if (_accuracy.text.trim().isEmpty) missing.add('acc');
    if (_impact.text.trim().isEmpty) missing.add('impact');
    if (_outcome.isEmpty) missing.add('o');
    if (_date == null) missing.add('date');
    final record = MatchRecord(
      id: 'm${DateTime.now().microsecondsSinceEpoch}',
      date: _date ?? DateTime.now(),
      mode: mode,
      map: _map,
      score: _score.text.trim().isEmpty ? '-' : _score.text.trim(),
      points: int.tryParse(_points.text.trim()),
      objectiveTime: _objectiveTime.text.trim().isEmpty ? null : _objectiveTime.text.trim(),
      kills: int.tryParse(_kills.text) ?? 0,
      deaths: int.tryParse(_deaths.text) ?? 0,
      assists: int.tryParse(_assists.text) ?? 0,
      accuracy: double.tryParse(_accuracy.text.replaceAll(',', '.')),
      impact: int.tryParse(_impact.text),
      outcome: _outcome,
      missingFields: missing,
    );
    widget.onSave(record);
    _formKey.currentState?.reset();
    _score.clear(); _points.clear(); _kills.clear(); _deaths.clear(); _assists.clear();
    _accuracy.clear(); _impact.clear(); _objectiveTime.clear();
    setState(() { _map = ''; _outcome = ''; _date = null; });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return ListView(padding: const EdgeInsets.all(14), children: [
      _SectionTitle(s('matches')),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: _readingScreenshot ? null : _readScreenshot,
        icon: _readingScreenshot
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.document_scanner_outlined),
        label: Text(_readingScreenshot ? 'LENDO PRINT...' : 'LER PRINT AUTOMATICAMENTE'),
      ),
      const SizedBox(height: 12),
      _Panel(child: Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FieldLabel(s('date')),
          OutlinedButton.icon(
            onPressed: () async {
              final value = await showDatePicker(context: context, initialDate: _date ?? DateTime.now(),
                firstDate: DateTime(2018), lastDate: DateTime.now());
              if (value != null) setState(() => _date = value);
            },
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(_date == null ? s('chooseDate') : _dateText(_date!)),
          ),
          const SizedBox(height: 10),
          _FieldLabel(s('map')),
          DropdownButtonFormField<String>(
            initialValue: _map.isEmpty ? null : _map,
            dropdownColor: CodmColors.panel2,
            items: _maps.map((m) => DropdownMenuItem(value: m,
              child: Text(m == 'DESCONHECIDO' ? s('unknownMap') : m))).toList(),
            onChanged: (v) { if (v != null) setState(() => _map = v); },
          ),
          const SizedBox(height: 10),
          _Input(controller: _score, label: s('score'), hint: '250-200'),
          _Input(controller: _points, label: s('points'), numeric: true),
          Row(children: [
            Expanded(child: _Input(controller: _kills, label: s('kills'), numeric: true)),
            const SizedBox(width: 8),
            Expanded(child: _Input(controller: _deaths, label: s('deaths'), numeric: true)),
            const SizedBox(width: 8),
            Expanded(child: _Input(controller: _assists, label: s('assists'), numeric: true)),
          ]),
          _Input(controller: _objectiveTime, label: s('objective'), hint: '01:00'),
          Row(children: [
            Expanded(child: _Input(controller: _impact, label: s('impact'), numeric: true)),
            const SizedBox(width: 8),
            Expanded(child: _Input(controller: _accuracy, label: s('accuracy'), numeric: true, hint: '20.9')),
          ]),
          _FieldLabel(s('result')),
          DropdownButtonFormField<String>(
            initialValue: _outcome.isEmpty ? null : _outcome, dropdownColor: CodmColors.panel2,
            items: [DropdownMenuItem(value: 'VITÓRIA', child: Text(s('win'))),
              DropdownMenuItem(value: 'DERROTA', child: Text(s('loss')))],
            onChanged: (v) { if (v != null) setState(() => _outcome = v); },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: CodmColors.accent,
              foregroundColor: CodmColors.background, padding: const EdgeInsets.all(14)),
            onPressed: _save, icon: const Icon(Icons.save_outlined), label: Text(s('save')),
          ),
          const SizedBox(height: 8),
          Text(s('required'), style: const TextStyle(color: CodmColors.muted, fontSize: 10)),
        ],
      ))),
      const SizedBox(height: 18),
      _SectionTitle(s('history')),
      const SizedBox(height: 8),
      if (widget.records.isEmpty)
        _Panel(child: Text(s('noMatches'), style: const TextStyle(color: CodmColors.muted)))
      else
        ...widget.records.map((m) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _Panel(child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.map.isEmpty ? s('unknownMap') : m.map, style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800)),
              Text('${m.score}  ·  ${m.kills}/${m.deaths}/${m.assists}',
                style: const TextStyle(color: CodmColors.muted, fontSize: 12)),
              Text(m.missingFields.contains('date') ? '—' : _dateText(m.date),
                style: const TextStyle(color: CodmColors.muted, fontSize: 10)),
            ])),
            Text(m.isComplete ? s('complete') : s('incomplete'),
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold,
                color: m.isComplete ? CodmColors.good : CodmColors.medium)),
          ])),
        )),
    ]);
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.strings, required this.name,
    required this.records, required this.onNameChanged, required this.language,
    required this.onLanguageChanged});
  final AppStrings strings;
  final String name;
  final List<MatchRecord> records;
  final ValueChanged<String> onNameChanged;
  final String language;
  final ValueChanged<String> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final valid = records.where((r) => r.isComplete).toList();
    final kills = valid.fold<int>(0, (v, r) => v + r.kills);
    final deaths = valid.fold<int>(0, (v, r) => v + r.deaths);
    final assists = valid.fold<int>(0, (v, r) => v + r.assists);
    final kd = CodmStatsCalculator.normalKd(kills: kills, deaths: deaths, assists: assists);
    final impacts = valid.where((r) => r.impact != null && r.impact! > 0).map((r) => r.impact!).toList();
    final impactAverage = impacts.isEmpty ? null : impacts.reduce((a,b) => a+b) / impacts.length / 100;
    final wins = valid.where((r) => const ['WIN', 'VITÓRIA', 'VICTORIA', 'VICTORY'].contains(r.outcome.trim().toUpperCase())).length;
    final kdColor = _indicatorColor(CodmStatsCalculator.kdLevel(kd));
    final impactColor = _indicatorColor(impacts.isEmpty ? IndicatorLevel.noData : CodmStatsCalculator.impactLevel(impacts.reduce((a, b) => a + b) ~/ impacts.length));
    return ListView(padding: const EdgeInsets.all(14), children: [
      _SectionTitle(strings('profile')),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name.isEmpty ? strings('player') : name,
          style: const TextStyle(fontSize: 20, color: CodmColors.text, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        TextFormField(initialValue: name,
          decoration: InputDecoration(labelText: strings('editName')),
          onFieldSubmitted: onNameChanged),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: language, dropdownColor: CodmColors.panel2,
          decoration: InputDecoration(labelText: strings('language')),
          items: const [
            DropdownMenuItem(value:'pt', child:Text('PORTUGUÊS')),
            DropdownMenuItem(value:'en', child:Text('ENGLISH')),
            DropdownMenuItem(value:'es', child:Text('ESPAÑOL')),
          ],
          onChanged: (v) { if (v != null) onLanguageChanged(v); },
        ),
      ])),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _MetricCard(label: strings('kd'), value: kd?.toStringAsFixed(2) ?? '—', valueColor: kdColor)),
        const SizedBox(width: 8),
        Expanded(child: _MetricCard(label: strings('impactKd'), value: impactAverage?.toStringAsFixed(2) ?? '—', valueColor: impactColor)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: _MetricCard(label: strings('wins'), value: '$wins')),
        const SizedBox(width: 8),
        Expanded(child: _MetricCard(label: strings('matches'), value: '${valid.length}')),
      ]),
    ]);
  }
}

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key, required this.strings, required this.records});
  final AppStrings strings;
  final List<MatchRecord> records;

  @override
  Widget build(BuildContext context) {
    final complete = records.where((r) => r.isComplete).toList();
    final maps = CodmStatsCalculator.byMap(complete);
    return ListView(padding: const EdgeInsets.all(14), children: [
      _SectionTitle(strings('analysis')),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _MetricLine(strings('totalKills'), complete.fold<int>(0,(v,r)=>v+r.kills).toString()),
        _MetricLine(strings('totalDeaths'), complete.fold<int>(0,(v,r)=>v+r.deaths).toString()),
        _MetricLine(strings('totalAssists'), complete.fold<int>(0,(v,r)=>v+r.assists).toString()),
      ])),
      const SizedBox(height: 14),
      _SectionTitle(strings('maps')),
      ...maps.map((m) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _Panel(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.map, style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800)),
            Text('${m.matches} partidas · ${m.kills} K · ${m.deaths} D · ${m.assists} A',
              style: const TextStyle(color: CodmColors.muted, fontSize: 11)),
          ])),
          Text(m.normalKd?.toStringAsFixed(2) ?? '—',
            style: const TextStyle(color: CodmColors.accent, fontWeight: FontWeight.w900)),
        ])),
      )),
    ]);
  }
}

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, required this.strings, required this.repository, required this.onRestored});
  final AppStrings strings;
  final MatchRepository repository;
  final Future<void> Function() onRestored;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  Future<void> _copyBackup() async {
    setState(() => _busy = true);
    final backup = jsonEncode(widget.repository.createLegacyBackup());
    await Clipboard.setData(ClipboardData(text: backup));
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.strings('backupCopied'))),
    );
  }

  Future<void> _restoreBackup() async {
    final controller = TextEditingController();
    final source = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('restoreBackup')),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            minLines: 5,
            maxLines: 9,
            decoration: InputDecoration(
              hintText: widget.strings('pasteBackup'),
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(widget.strings('restore')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (source == null || source.trim().isEmpty || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('restoreBackup')),
        content: Text(widget.strings('backupConfirm'),
          style: const TextStyle(color: CodmColors.muted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('restore')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final restored = await widget.repository.restoreLegacyBackup(source);
    if (!mounted) return;
    if (restored) await widget.onRestored();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.strings(restored ? 'backupRestored' : 'backupInvalid'))),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      _SectionTitle(widget.strings('backups')),
      const SizedBox(height: 12),
      _Panel(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.strings('backupDescription'),
            style: const TextStyle(color: CodmColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _busy ? null : _copyBackup,
            icon: const Icon(Icons.copy),
            label: Text(widget.strings('exportBackup')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restoreBackup,
            icon: const Icon(Icons.restore),
            label: Text(widget.strings('restoreBackup')),
          ),
          if (_busy) const Padding(
            padding: EdgeInsets.only(top: 12),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        ],
      )),
    ],
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.strings});
  final AppStrings strings;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(14), children: [
    _SectionTitle(strings('about')),
    _Panel(child: Text(strings('independence'),
      style: const TextStyle(color: CodmColors.muted, height: 1.6))),
    const SizedBox(height: 8),
    _Panel(child: Text(strings('online'),
      style: const TextStyle(color: CodmColors.muted, height: 1.6))),
  ]);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(
    color: CodmColors.text, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: .8));
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line.withValues(alpha:.65)),
      borderRadius: BorderRadius.circular(14)),
    child: child);
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5, top: 7),
    child: Text(value, style: const TextStyle(color: CodmColors.muted,
      fontSize: 10, fontWeight: FontWeight.w800)));
}

class _Input extends StatelessWidget {
  const _Input({required this.controller, required this.label,
    this.numeric = false, this.hint});
  final TextEditingController controller;
  final String label;
  final bool numeric;
  final String? hint;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _FieldLabel(label),
      TextField(controller: controller,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal:true) : TextInputType.text,
        decoration: InputDecoration(hintText: hint, isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12))),
    ]);
}

Color _indicatorColor(IndicatorLevel level) => switch (level) {
  IndicatorLevel.bad => CodmColors.bad,
  IndicatorLevel.medium => CodmColors.medium,
  IndicatorLevel.good => CodmColors.good,
  IndicatorLevel.noData => CodmColors.noData,
};

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, this.valueColor = CodmColors.accent});
  final String label; final String value; final Color valueColor;
  @override
  Widget build(BuildContext context) => _Panel(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: CodmColors.muted, fontSize: 9, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(color: valueColor, fontSize: 22, fontWeight: FontWeight.w900)),
    ]));
}

class _MetricLine extends StatelessWidget {
  const _MetricLine(this.label, this.value);
  final String label; final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: CodmColors.muted, fontSize: 11)),
      Text(value, style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800)),
    ]));
}
