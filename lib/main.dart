import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'i18n/app_strings.dart';
import 'models/match_record.dart';
import 'repositories/match_repository.dart';
import 'services/codm_stats_calculator.dart';
import 'widgets/match_batch_queue.dart';
import 'theme/codm_theme.dart';
import 'package:public_file_saver/public_file_saver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CodmStartupGate());
}

class CodmStartupGate extends StatefulWidget {
  const CodmStartupGate({super.key});

  @override
  State<CodmStartupGate> createState() => _CodmStartupGateState();
}

class _CodmStartupGateState extends State<CodmStartupGate>
    with TickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  late final AnimationController _rings = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();
  SharedPreferences? _preferences;
  bool _ready = false;
  String _status = 'INICIALIZANDO SISTEMA';

  @override
  void initState() {
    super.initState();
    _progress.forward();
    _updateStatus();
    _initialize();
  }

  Future<void> _initialize() async {
    final preferencesFuture = SharedPreferences.getInstance();
    await Future.wait<void>([
      preferencesFuture.then<void>((value) { _preferences = value; }),
      Future<void>.delayed(const Duration(milliseconds: 3600)),
    ]);
    if (!mounted) return;
    if (_progress.value < 1) await _progress.animateTo(1,
      duration: const Duration(milliseconds: 180));
    if (!mounted) return;
    setState(() {
      _status = 'SISTEMA PRONTO';
      _ready = true;
    });
  }

  void _updateStatus() {
    Future<void>.delayed(const Duration(milliseconds: 1050), () {
      if (!mounted || _ready) return;
      setState(() => _status = 'CARREGANDO RECURSOS');
    });
    Future<void>.delayed(const Duration(milliseconds: 2350), () {
      if (!mounted || _ready) return;
      setState(() => _status = 'PREPARANDO AMBIENTE');
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    _rings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences;
    if (_ready && preferences != null) {
      return CodmStatsApp(preferences: preferences);
    }
    return MaterialApp(
      title: 'CODM STATS',
      debugShowCheckedModeBanner: false,
      theme: CodmTheme.dark,
      home: CodmStartupScreen(
        progress: _progress,
        rings: _rings,
        status: _status,
      ),
    );
  }
}

class CodmStartupScreen extends StatelessWidget {
  const CodmStartupScreen({
    super.key,
    required this.progress,
    required this.rings,
    required this.status,
  });

  final Animation<double> progress;
  final Animation<double> rings;
  final String status;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF03101D),
    body: AnimatedBuilder(
      animation: Listenable.merge([progress, rings]),
      builder: (context, _) {
        final value = progress.value;
        final percent = (value * 100).clamp(0, 100).round();
        return LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxHeight < 650;
          return Stack(children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -.08),
                    radius: 1.05,
                    colors: [
                      const Color(0xFF0A2940).withValues(alpha: .82),
                      const Color(0xFF041525),
                      const Color(0xFF020A13),
                    ],
                    stops: const [0, .58, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18, top: 0, bottom: 0,
              child: Center(
                child: Container(width: 1, height: constraints.maxHeight * .62,
                  color: const Color(0xFF1B526B).withValues(alpha: .22)),
              ),
            ),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('CODM STATS',
                      style: TextStyle(
                        color: Color(0xFFE5F8FF),
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        height: 1,
                      )),
                    const SizedBox(height: 13),
                    const Text('COMPETITIVE PERFORMANCE TRACKER',
                      style: TextStyle(
                        color: Color(0xFF7895A8),
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w500,
                      )),
                    SizedBox(height: compact ? 34 : 48),
                    SizedBox(
                      width: compact ? 208 : 244,
                      height: compact ? 208 : 244,
                      child: Stack(alignment: Alignment.center, children: [
                        for (int i = 0; i < 4; i++)
                          Transform.scale(
                            scale: 1 + (i * .17) + (rings.value * .025),
                            child: Container(
                              width: 94, height: 94,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF00CFFF).withValues(
                                    alpha: i == 0 ? .48 : .12 + (.04 * (1 - rings.value)),
                                  ),
                                  width: i == 0 ? 1.2 : .8,
                                ),
                              ),
                            ),
                          ),
                        Transform.rotate(
                          angle: rings.value * 6.28318,
                          child: SizedBox(width: 144, height: 144,
                            child: CircularProgressIndicator(
                              value: .72,
                              strokeWidth: 1.4,
                              strokeCap: StrokeCap.round,
                              color: const Color(0xFF00CFFF).withValues(alpha: .62),
                              backgroundColor: Colors.transparent,
                            )),
                        ),
                        Container(
                          width: 102, height: 102,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF00CFFF).withValues(alpha: .68),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00BFFF).withValues(alpha: .12),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFB8F5FF), Color(0xFF00A9E8)],
                          ).createShader(bounds),
                          child: const Text('M', style: TextStyle(
                            color: Colors.white,
                            fontSize: 74,
                            fontWeight: FontWeight.w900,
                            height: 1,
                            fontStyle: FontStyle.italic,
                          )),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 15),
                    Text('$percent%',
                      style: const TextStyle(
                        color: Color(0xFFD9F7FF),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .7,
                      )),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Text(status, key: ValueKey(status),
                        style: const TextStyle(
                          color: Color(0xFF7895A8),
                          fontSize: 9,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w600,
                        )),
                    ),
                    const SizedBox(height: 27),
                    SizedBox(
                      width: compact ? 220 : 260,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(height: 5,
                          child: LinearProgressIndicator(
                            value: value,
                            backgroundColor: const Color(0xFF17364B),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF00CFFF),
                            ),
                          )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]);
        });
      },
    ),
  );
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

class _CodmHomePageState extends State<CodmHomePage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _profileIntroVersion = 0;
  late final AnimationController _tabTransition = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _tabFade = CurvedAnimation(
    parent: _tabTransition, curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _tabSlide = Tween<Offset>(
    begin: const Offset(0, .018), end: Offset.zero,
  ).animate(CurvedAnimation(parent: _tabTransition, curve: Curves.easeOutCubic));
  late String _language;
  late String _playerName;
  late List<MatchRecord> _records;
  late int _avatarId;
  late double _kdGoal;

  @override
  void initState() {
    super.initState();
    _language = widget.repository.language;
    if (!AppStrings.supported.contains(_language)) _language = 'pt';
    _playerName = widget.repository.profileName;
    _avatarId = widget.repository.avatarId;
    _kdGoal = widget.repository.kdGoal;
    _records = widget.repository.getAll();
    // A tela principal usa FadeTransition; iniciar o controller é obrigatório
    // para que PARTIDAS apareça já na primeira abertura do aplicativo.
    _tabTransition.forward();
  }

  AppStrings get s => AppStrings(_language);

  @override
  void dispose() {
    _tabTransition.dispose();
    super.dispose();
  }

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

  Future<bool> _saveMatchesBatch(List<MatchRecord> records) async {
    final ok = await widget.repository.saveAll(records);
    if (!mounted) return false;
    if (ok) await _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s('saved') : s('saveError'))),
    );
    return ok;
  }

  Future<void> _updateMatch(MatchRecord updated) async {
    final current = widget.repository.getAll();
    final index = current.indexWhere((item) => item.id == updated.id);
    if (index < 0) return;
    current[index] = updated;
    final ok = await widget.repository.replaceAll(current);
    if (!mounted) return;
    if (ok) await _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s('matchUpdated') : s('saveError'))),
    );
  }

  Future<bool> _deleteAllMatches() async {
    final ok = await widget.repository.deleteAll();
    if (!mounted) return false;
    if (ok) await _refresh();
    return ok;
  }

  Future<void> _deleteMatch(String id) async {
    final ok = await widget.repository.delete(id);
    if (!mounted) return;
    if (ok) await _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s('matchDeleted') : s('saveError'))),
    );
  }

  Future<void> _afterBackupRestore() async {
    if (!mounted) return;
    setState(() {
      _records = widget.repository.getAll();
      _playerName = widget.repository.profileName;
      _avatarId = widget.repository.avatarId;
      _kdGoal = widget.repository.kdGoal;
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

  Future<void> _setAvatar(int value) async {
    await widget.repository.saveAvatarId(value);
    if (mounted) setState(() => _avatarId = value);
  }

  Future<void> _setKdGoal(double value) async {
    await widget.repository.saveKdGoal(value);
    if (mounted) setState(() => _kdGoal = value);
  }

  @override
  Widget build(BuildContext context) {
    final labels = [s('matches'), s('profile'), s('analysis'), s('backups'), s('about')];
    final pages = <Widget>[
      MatchEntryScreen(
        strings: s, records: _records, onSave: _saveMatch,
        onSaveBatch: _saveMatchesBatch,
        onEdit: _updateMatch, onDelete: _deleteMatch,
        onDeleteAll: _deleteAllMatches,
      ),
      ProfileScreen(strings: s, name: _playerName, records: _records,
          animationVersion: _profileIntroVersion,
          onNameChanged: _setName, avatarId: _avatarId, onAvatarChanged: _setAvatar,
          language: _language, onLanguageChanged: _setLanguage,
          kdGoal: _kdGoal, onKdGoalChanged: _setKdGoal,
          onEditMatch: _updateMatch, onDeleteMatch: _deleteMatch),
      AnalysisScreen(strings: s, records: _records, onEditMatch: _updateMatch),
      BackupScreen(strings: s, repository: widget.repository, onRestored: _afterBackupRestore),
      AboutScreen(strings: s),
    ];

    final headerHeight = MediaQuery.sizeOf(context).width <= 600 ? 64.0 : 100.0;
    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: NestedScrollView(
          key: const Key('codm-main-scroll'),
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: SizedBox(
                height: headerHeight,
                child: _CodmHeader(language: _language, onLanguageChanged: _setLanguage),
              ),
            ),
          ],
          body: FadeTransition(
            opacity: _tabFade,
            child: SlideTransition(
              position: _tabSlide,
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _CodmBottomNavigation(
        selectedIndex: _selectedIndex,
        labels: labels,
        onSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() {
            _selectedIndex = index;
            if (index == 1) _profileIntroVersion++;
          });
          _tabTransition.forward(from: 0);
        },
      ),
    );
  }
}

class _TrophyPulse extends StatefulWidget {
  const _TrophyPulse({this.size = 24});
  final double size;
  @override
  State<_TrophyPulse> createState() => _TrophyPulseState();
}

class _TrophyPulseState extends State<_TrophyPulse>
    with SingleTickerProviderStateMixin {
  static Future<Uint8List?>? _originalTrophyBytes;

  static Future<Uint8List?> _loadOriginalTrophy() =>
      _originalTrophyBytes ??= () async {
        try {
          final html = await rootBundle.loadString('index.html');
          final match = RegExp(
            r'class="premium-trophy-animation"[^>]*src="data:image/webp;base64,([^"]+)"',
          ).firstMatch(html);
          if (match == null) return null;
          return base64Decode(match.group(1)!);
        } catch (_) {
          return null;
        }
      }();

  late final Future<Uint8List?> _trophy = _loadOriginalTrophy();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    // A pulsação contínua é um efeito de produção; testes/debug permanecem estáveis.
    if (!kDebugMode) _controller.repeat(reverse: true);
  }
  late final Animation<double> _scale = Tween<double>(begin: 1, end: 1.045)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.scale(
      scale: _scale.value,
      child: DecoratedBox(
        decoration: BoxDecoration(boxShadow: [
          BoxShadow(
            color: const Color(0xFF00DCFF).withValues(
              alpha: .32 * (4 * _controller.value * (1 - _controller.value)),
            ),
            blurRadius: 5 * (4 * _controller.value * (1 - _controller.value)),
          ),
        ]),
        child: child,
      ),
    ),
    child: FutureBuilder<Uint8List?>(
      future: _trophy,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return Icon(Icons.emoji_events_outlined,
            color: CodmColors.accent, size: widget.size);
        }
        return Image.memory(bytes, width: widget.size, height: widget.size,
          fit: BoxFit.contain, gaplessPlayback: true);
      },
    ),
  );
}

class _HudIntro extends StatelessWidget {
  const _HudIntro({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 440),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(offset: Offset(0, 8 * (1 - value)), child: child),
    ),
    child: child,
  );
}

class _RingGlow extends StatelessWidget {
  const _RingGlow({required this.child, required this.duration});
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => child;
}

class _InstagramGlyph extends StatelessWidget {
  const _InstagramGlyph({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _InstagramGlyphPainter(color),
  );
}

class _InstagramGlyphPainter extends CustomPainter {
  const _InstagramGlyphPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .105
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .09, size.height * .09, size.width * .82, size.height * .82),
      Radius.circular(size.width * .23),
    );
    canvas.drawRRect(outer, stroke);
    canvas.drawCircle(Offset(size.width * .5, size.height * .5), size.width * .205, stroke);
    final dot = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * .735, size.height * .265), size.width * .065, dot);
  }

  @override
  bool shouldRepaint(covariant _InstagramGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CodmHeader extends StatelessWidget {
  const _CodmHeader({required this.language, required this.onLanguageChanged});
  final String language;
  final ValueChanged<String> onLanguageChanged;

  Future<void> _openInstagram() async {
    final uri = Uri.parse('https://www.instagram.com/revenfpss/');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showLanguagePicker(BuildContext context) async {
    final selected = await showGeneralDialog<String>(
      context: context,
      barrierLabel: 'Escolher idioma',
      barrierDismissible: true,
      barrierColor: const Color(0x99020A12),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                  child: const ColoredBox(color: Color(0x18020A12)),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 17, 16, 19),
                      decoration: BoxDecoration(
                        color: const Color(0xF014263D),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xAA39D9FF), width: 1),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 28, offset: Offset(0, 12)),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Text(AppStrings(language).call('chooseLanguage').toUpperCase(), textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFFA9C4D4), fontSize: 14,
                                fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                          ),
                          _languageOption(dialogContext, 'pt', '🇧🇷', 'PORTUGUÊS', language == 'pt'),
                          const SizedBox(height: 9),
                          _languageOption(dialogContext, 'es', '🇪🇸', 'ESPAÑOL', language == 'es'),
                          const SizedBox(height: 9),
                          _languageOption(dialogContext, 'en', '🇺🇸', 'ENGLISH', language == 'en'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
    );
    if (selected != null) onLanguageChanged(selected);
  }

  Widget _languageOption(BuildContext context, String value, String flag, String label, bool selected) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Material(
        color: selected ? const Color(0xFF19384A) : const Color(0xFF0A1824),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          key: Key('language-option-$value'),
          borderRadius: BorderRadius.circular(9),
          onTap: () => Navigator.of(context).pop(value),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: selected ? const Color(0xFF24D7F5) : const Color(0xFF1B3A49),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(children: [
              Text(flag, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 9),
              Text(label, style: const TextStyle(color: Color(0xFFE8F5FA),
                fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Paridade com a última regra do HTML oficial: 64 px em mobile e
    // 100 px em desktop. A arte usa o mesmo enquadramento do HTML.
    final height = width <= 600 ? 64.0 : 100.0;

    return SizedBox(
      key: const Key('codm-header'),
      height: height,
      width: double.infinity,
      child: Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Color(0xFF030A11)),
        Image.asset(
          'assets/header-banner.webp',
          fit: BoxFit.fill,
          alignment: Alignment.center,
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x22000000), Color(0x00000000), Color(0x44000000)],
        ))),
        Positioned(
          key: const Key('codm-header-controls'),
          top: 28,
          right: 8,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _HeaderControlPulse(
              color: const Color(0xFF39D9FF),
              child: Material(
                color: const Color(0xDD071522),
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  key: const Key('codm-header-instagram'),
                  onTap: _openInstagram,
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xB339D9FF)),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      const _InstagramGlyph(size: 16, color: Color(0xFF39D9FF)),
                      SizedBox(width: 5),
                      Text('@revenfpss', style: TextStyle(
                        color: Color(0xFFE7FAFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .15,
                      )),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            _HeaderControlPulse(
              color: CodmColors.accent,
              child: Material(
                color: const Color(0xDD071522),
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  key: const Key('codm-header-language'),
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => _showLanguagePicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: CodmColors.line),
                    ),
                    child: Text(language.toUpperCase(), style: const TextStyle(
                      color: CodmColors.text,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    )),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _HeaderControlPulse extends StatefulWidget {
  const _HeaderControlPulse({required this.color, required this.child});
  final Color color;
  final Widget child;

  @override
  State<_HeaderControlPulse> createState() => _HeaderControlPulseState();
}

class _HeaderControlPulseState extends State<_HeaderControlPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    child: widget.child,
    builder: (context, child) {
      final value = Curves.easeInOut.transform(_pulse.value);
      return Transform.scale(
        scale: 1 + value * .025,
        child: DecoratedBox(
          decoration: BoxDecoration(boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: .08 + value * .12),
              blurRadius: 4 + value * 5,
              spreadRadius: value * .4,
            ),
          ]),
          child: child,
        ),
      );
    },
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
              // Remove somente o retângulo de feedback ao tocar; preserva
              // a cor ciano do item selecionado e o restante da navegação.
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(
                  CodmSection.values[i].icon,
                  key: ValueKey('nav-icon-$i'),
                  size: 22,
                  color: selectedIndex == i ? CodmColors.accent : CodmColors.text,
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  style: TextStyle(fontSize: selectedIndex == i ? 9.5 : 9,
                    fontWeight: FontWeight.w700,
                    color: selectedIndex == i ? CodmColors.accent : CodmColors.text),
                  child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: selectedIndex == i ? 18 : 0, height: 2,
                  decoration: BoxDecoration(
                    color: CodmColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ]),
            )),
        ]),
      );
}

class MatchEntryScreen extends StatefulWidget {
  const MatchEntryScreen({
    super.key,
    required this.strings,
    required this.records,
    required this.onSave,
    required this.onSaveBatch,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleteAll,
  });
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onSave;
  final Future<bool> Function(List<MatchRecord>) onSaveBatch;
  final Future<void> Function(MatchRecord) onEdit;
  final Future<void> Function(String) onDelete;
  final Future<bool> Function() onDeleteAll;

  @override
  State<MatchEntryScreen> createState() => _MatchEntryScreenState();
}

class _MatchEntryScreenState extends State<MatchEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _score = TextEditingController();
  final _kills = TextEditingController();
  final _deaths = TextEditingController();
  final _assists = TextEditingController();
  final _accuracy = TextEditingController();
  final _impact = TextEditingController();
  String _map = '';
  String _outcome = '';
  DateTime? _date = DateTime.now();

  static const _maps = [
    'DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS','MELTDOWN',
    'HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL',
  ];

  @override
  void dispose() {
    _score.dispose(); _kills.dispose(); _deaths.dispose(); _assists.dispose();
    _accuracy.dispose(); _impact.dispose(); super.dispose();
  }

  String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  String _modeForMap(String map) => MatchRecord.modeForMap(map);

  Future<void> _editHistoryMatch(MatchRecord record) async {
    final edited = await _showProfileMatchEditor(context, widget.strings, record);
    if (edited != null) await widget.onEdit(edited);
  }

  Future<void> _deleteHistoryMatch(MatchRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('confirmDelete')),
        content: Text(widget.strings('deleteWarning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.onDelete(record.id);
  }

  Future<void> _deleteAllHistory() async {
    if (widget.records.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('confirmDelete')),
        content: const Text('Isso excluirá permanentemente todas as partidas do histórico. Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('EXCLUIR TUDO'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await widget.onDeleteAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Todos os registros foram excluídos.' : widget.strings('saveError')),
      ));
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
    final record = MatchRecord(
      id: 'm${DateTime.now().microsecondsSinceEpoch}',
      date: _date ?? DateTime.now(),
      mode: mode,
      map: _map,
      score: _score.text.trim().isEmpty ? '-' : _score.text.trim(),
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
    _score.clear(); _kills.clear(); _deaths.clear(); _assists.clear();
    _accuracy.clear(); _impact.clear();
    setState(() { _map = ''; _outcome = ''; _date = DateTime.now(); });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return ListView(padding: const EdgeInsets.all(14), children: [
      _SectionTitle(s('matches')),
      const SizedBox(height: 10),

      MatchBatchQueue(
        strings: s,
        onSave: widget.onSave,
        onSaveBatch: widget.onSaveBatch,
      ),
      _SectionTitle(s('manualEntryTitle')),
      const SizedBox(height: 10),
      _Panel(child: Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FieldLabel(s('date')),
          OutlinedButton.icon(
            key: const Key('manual-entry-date'),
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
            key: const Key('manual-entry-map'),
            isExpanded: true,
            initialValue: _map.isEmpty ? null : _map,
            dropdownColor: CodmColors.panel2,
            decoration: const InputDecoration(
              isDense: false,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 17),
            ),
            items: _maps.map((m) => DropdownMenuItem(value: m,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(m == 'DESCONHECIDO' ? s('unknownMap') : m),
              ))).toList(),
            onChanged: (v) { if (v != null) setState(() => _map = v); },
          ),
          const SizedBox(height: 13),
          _Input(controller: _score, label: s('score'), hint: '250-200',
            fieldVerticalPadding: 17),
          Row(children: [
            Expanded(child: _Input(controller: _kills, label: s('kills'), numeric: true)),
            const SizedBox(width: 8),
            Expanded(child: _Input(controller: _deaths, label: s('deaths'), numeric: true)),
            const SizedBox(width: 8),
            Expanded(child: _Input(controller: _assists, label: s('assists'), numeric: true)),
          ]),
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
      Row(children: [
        Expanded(child: _SectionTitle(s('history'))),
        if (widget.records.isNotEmpty)
          TextButton.icon(
            key: const Key('history-delete-all'),
            onPressed: _deleteAllHistory,
            style: TextButton.styleFrom(foregroundColor: CodmColors.loss,
              visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 7)),
            icon: const Icon(Icons.delete_sweep_outlined, size: 17),
            label: const Text('EXCLUIR TUDO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
          ),
      ]),
      const SizedBox(height: 8),
      if (widget.records.isEmpty)
        _Panel(child: Text(s('noMatches'), style: const TextStyle(color: CodmColors.muted)))
      else
        ...widget.records.map((m) => _AnalysisMatchCard(
          key: Key('history-card-${m.id}'),
          record: m,
          strings: s,
          won: RegExp(r'^(VIT[ÓO]RIA|VICTORIA|VICTORY)
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.strings, required this.name, required this.records, required this.animationVersion, required this.onNameChanged, required this.avatarId, required this.onAvatarChanged, required this.language, required this.onLanguageChanged, required this.kdGoal, required this.onKdGoalChanged, required this.onEditMatch, required this.onDeleteMatch});
  final AppStrings strings; final String name; final List<MatchRecord> records;
  final int animationVersion;
  final ValueChanged<String> onNameChanged; final int avatarId; final ValueChanged<int> onAvatarChanged;
  final String language; final ValueChanged<String> onLanguageChanged;
  final double kdGoal; final ValueChanged<double> onKdGoalChanged;
  final Future<void> Function(MatchRecord) onEditMatch;
  final Future<void> Function(String) onDeleteMatch;

  @override
  Widget build(BuildContext context) {
    final valid = records.where((r) => r.isComplete).toList();
    final kills = valid.fold<int>(0, (v, r) => v + r.kills);
    final deaths = valid.fold<int>(0, (v, r) => v + r.deaths);
    final assists = valid.fold<int>(0, (v, r) => v + r.assists);
    final wins = valid.where((r) => const ['WIN', 'VITÓRIA', 'VICTORIA', 'VICTORY']
        .contains(r.outcome.trim().toUpperCase())).length;
    final losses = valid.length - wins;
    final roundedRate = CodmStatsCalculator.roundedWinRate(wins: wins, total: valid.length);
    final kd = CodmStatsCalculator.normalKd(kills: kills, assists: assists, deaths: deaths);
    // O HTML inclui todo Impacto finito positivo, sem teto artificial de 200.
    final impacts = valid.where((r) => r.impact != null && r.impact!.isFinite && r.impact! > 0)
        .map((r) => r.impact!).toList();
    final impactAvg = CodmStatsCalculator.averageImpact(valid.map((r) => r.impact));
    final impactKd = CodmStatsCalculator.impactKd(impactAvg);
    // O HTML inclui toda Precisão finita não negativa, sem teto adicional de 100.
    final accuracy = CodmStatsCalculator.averageAccuracy(valid.map((r) => r.accuracy));
    final kdColor = _indicatorColor(CodmStatsCalculator.kdLevel(kd));
    final impactColor = impacts.isEmpty ? CodmColors.ringTrack
        : _indicatorColor(CodmStatsCalculator.impactLevel(impactAvg));
    final winRateColor = roundedRate < 50
        ? CodmColors.indicatorBad
        : roundedRate < 60
            ? CodmColors.indicatorMedium
            : CodmColors.indicatorGood;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Nunca reduzir a escala do Perfil para fazê-lo caber.
        // O conteúdo mantém dimensões nativas e rola naturalmente quando necessário.
        return SingleChildScrollView(
          key: const Key('profile-scroll'),
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
      _ProfileHero(name: name, avatarId: avatarId, strings: strings,
        onNameChanged: onNameChanged, onAvatarChanged: onAvatarChanged),
      const SizedBox(height: 6),
      _Panel(padding: const EdgeInsets.all(8), radius: 16, child: Column(children: [
          Row(key: const Key('profile-rings-row'), mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-kd'),
                  value: ((kd ?? 0) / 3).clamp(0.0, 1.0), label: strings('kd'),
                  display: CodmStatsCalculator.formatKd(kd ?? 0), color: kdColor),
              const SizedBox(width: 18),
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-impact'),
                  value: (impactKd / 3).clamp(0.0, 1.0), label: strings('impactKd'),
                  display: CodmStatsCalculator.formatKd(impactKd), color: impactColor),
              const SizedBox(width: 12),
              _ProfileRing(animationVersion: animationVersion,
                  circleKey: const Key('profile-ring-win-rate'),
                  value: (roundedRate / 100).clamp(0.0, 1.0),
                  label: strings('winRate'),
                  display: '$roundedRate%', color: winRateColor),
            ]),
          const SizedBox(height: 7),
          Row(key: const Key('profile-main-metrics-row'), children: [
            Expanded(child: _ProfileNumber(value: wins.toString(), label: strings('wins'), color: CodmColors.good, led: true)),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: losses.toString(), label: strings('losses'), color: CodmColors.loss, led: true)),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: kills.toString(), label: strings('totalKills'))),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: deaths.toString(), label: strings('totalDeaths'))),
          ]),
          const SizedBox(height: 7),
          Row(key: const Key('profile-secondary-metrics'), children: [
            Expanded(child: _ProfileMini(value: valid.length.toString(), label: strings('matches'))),
            const SizedBox(width: 6),
            Expanded(child: _ProfileMini(value: assists.toString(), label: 'ASSISTS')),
            const SizedBox(width: 6),
            Expanded(child: // O símbolo % pertence somente ao valor; o rótulo permanece PRECISÃO.
            _ProfileMini(value: '$accuracy%', label: 'PRECISÃO')),
          ]),
          const SizedBox(height: 7),
          Material(color: Colors.transparent, child: ExpansionTile(
        dense: true,
        visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
        tilePadding: const EdgeInsets.symmetric(horizontal: 9),
        childrenPadding: const EdgeInsets.fromLTRB(9, 2, 9, 8),
        iconColor: CodmColors.accent,
        collapsedIconColor: CodmColors.accent,
        backgroundColor: const Color(0xFF081A28),
        collapsedBackgroundColor: const Color(0xFF081A28),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFF1B5269), width: 1),
          borderRadius: BorderRadius.circular(11),
        ),
        collapsedShape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFF1B5269), width: 1),
          borderRadius: BorderRadius.circular(11),
        ),
        trailing: Container(
          key: const Key('profile-indicator-chevron'),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF071A28),
            border: Border.all(color: const Color(0xFF22D8FF), width: 1.2),
            boxShadow: const [
              BoxShadow(color: Color(0x4439D9FF), blurRadius: 4, spreadRadius: .2),
            ],
          ),
          child: const Icon(Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF39D9FF), size: 14),
        ),
        title: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const _InfoOrbitPulse(key: Key('profile-indicator-info-animation'), size: 18),
          const SizedBox(width: 6),
          Flexible(child: Text(strings('understandIndicators'), textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900,
                letterSpacing: .35, color: Colors.white))),
        ]),
        children: [
          _IndicatorHelp(title: strings('kd'), description: strings('normalKdHelp'),
              ranges: [
                ('0.00–1.39', CodmColors.indicatorBad),
                ('1.40–1.59', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.60 OR HIGHER' : strings.language == 'es' ? '1.60 O MÁS' : '1.60 OU MAIS', CodmColors.indicatorGood),
              ]),
          _IndicatorHelp(title: strings('impactKd'), description: strings('impactKdHelp'),
              ranges: [
                ('0.00–1.39', CodmColors.indicatorBad),
                ('1.40–1.59', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.60 OR HIGHER' : strings.language == 'es' ? '1.60 O MÁS' : '1.60 OU MAIS', CodmColors.indicatorGood),
              ]),
          _IndicatorHelp(title: strings('wins'), description: strings('winRateHelp'), ranges: const []),
        ],
      )),
      ])),
      const SizedBox(height: 8),
      // A Fase Competitiva é o último elemento do Perfil.
      // Mapas e últimas partidas permanecem nas respectivas áreas da Análise. 
      _CompetitivePanel(strings: strings, records: valid, kdGoal: kdGoal,
          animationVersion: animationVersion, onGoalChanged: onKdGoalChanged),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompetitivePanel extends StatelessWidget {
  const _CompetitivePanel({required this.strings, required this.records,
    required this.kdGoal, required this.animationVersion, required this.onGoalChanged});
  final AppStrings strings;
  final List<MatchRecord> records;
  final int animationVersion;
  final double kdGoal;
  final ValueChanged<double> onGoalChanged;

  double _kd(List<MatchRecord> list) {
    final k = list.fold<int>(0, (s, r) => s + r.kills);
    final a = list.fold<int>(0, (s, r) => s + r.assists);
    final d = list.fold<int>(0, (s, r) => s + r.deaths);
    return (k + a) / (d > 0 ? d : 1);
  }
  bool _won(MatchRecord r) => RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b',
      caseSensitive: false).hasMatch(r.outcome);
  bool _lost(MatchRecord r) => RegExp(r'DERROTA|DEFEAT|\bLOSS\b',
      caseSensitive: false).hasMatch(r.outcome);


  Future<void> _showPremiumInfo(BuildContext context) async {
    await showGeneralDialog<void>(
      context: context,
      barrierLabel: strings('premiumInfoTitle'),
      barrierDismissible: true,
      barrierColor: const Color(0xD9000710),
      transitionDuration: const Duration(milliseconds: 190),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final screen = MediaQuery.sizeOf(dialogContext);
        return Material(
          type: MaterialType.transparency,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 520,
                  maxHeight: screen.height - MediaQuery.paddingOf(dialogContext).vertical - 40,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF38DFFF), Color(0xFF174B72), Color(0xFF7652A8)],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x5539D9FF), blurRadius: 22, spreadRadius: 1),
                    ],
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xF9061422),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                                  const Text('🏆', style: TextStyle(fontSize: 35)),
                                  const SizedBox(width: 16),
                                  Expanded(child: Text(strings('premiumInfoTitle'),
                                    style: const TextStyle(color: Color(0xFFEAF8FF),
                                      fontSize: 20, fontWeight: FontWeight.w900, height: 1.3))),
                                ]),
                                const SizedBox(height: 22),
                                Text(strings('premiumInfoDescription').toUpperCase(),
                                  style: const TextStyle(color: Color(0xFFB7C9D8),
                                    fontSize: 15, height: 1.55, letterSpacing: .25)),
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: const Color(0xFF36D8F8), width: 1.2),
                                    color: const Color(0xFF0D2638),
                                  ),
                                  child: Text(strings('premiumInfoStatus').toUpperCase(),
                                    style: const TextStyle(color: Color(0xFF72E7FF),
                                      fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .25)),
                                ),
                                const SizedBox(height: 20),
                                for (final key in const ['premiumInfoFeature1','premiumInfoFeature2','premiumInfoFeature3'])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 1),
                                        child: Text('•', style: TextStyle(color: Color(0xFF39D9FF),
                                          fontSize: 20, fontWeight: FontWeight.w900)),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(strings(key).toUpperCase(),
                                        style: const TextStyle(color: Color(0xFFE6F1F8),
                                          fontSize: 14, height: 1.55))),
                                    ]),
                                  ),
                                const SizedBox(height: 6),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF101A31),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFF65569C), width: 1.2),
                                  ),
                                  child: Text(strings('premiumInfoNote').toUpperCase(),
                                    style: const TextStyle(color: Color(0xFFD2E1F5),
                                      fontSize: 14, height: 1.55)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF08B8E8), Color(0xFF168CFF)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(color: Color(0x8839D9FF), blurRadius: 16, spreadRadius: 1),
                              ],
                            ),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: const Color(0xFF03111D),
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(strings('premiumInfoClose').toUpperCase(),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
    );
  }

  Future<void> _editGoal(BuildContext context) async {
    final controller = TextEditingController(text: CodmStatsCalculator.formatKd(kdGoal));
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: CodmColors.panel, title: Text(strings('editKdGoal')),
      content: TextField(controller: controller, autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(hintText: '1.50')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(strings('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: Text(strings('save'))),
      ],
    ));
    controller.dispose();
    if (raw == null) return;
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (value != null && value.isFinite && value >= .1 && value <= 20) onGoalChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width <= 600;
    // O resumo competitivo sempre usa as cinco partidas mais recentes pela data,
    // sem depender da ordem em que vieram do armazenamento ou do backup.
    final orderedRecords = records.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = orderedRecords.take(5).toList(growable: false);
    final previous = orderedRecords.skip(5).take(5).toList(growable: false);
    final recentKd = _kd(recent);
    final previousKd = _kd(previous);
    final delta = recentKd - previousKd;
    final currentType = orderedRecords.isEmpty ? '' :
        _won(orderedRecords.first) ? 'win' :
        _lost(orderedRecords.first) ? 'loss' : '';
    var currentStreak = 0;
    if (currentType.isNotEmpty) {
      for (final record in orderedRecords) {
        final result = _won(record) ? 'win' : _lost(record) ? 'loss' : '';
        if (result != currentType) break;
        currentStreak++;
      }
    }
    var bestWin = 0;
    var runWin = 0;
    for (final record in orderedRecords.reversed) {
      if (_won(record)) {
        runWin++;
        if (runWin > bestWin) bestWin = runWin;
      } else {
        runWin = 0;
      }
    }
    final overall = _kd(records);
    final progress = records.isEmpty ? 0 : ((overall / kdGoal) * 100).round().clamp(0, 100);
    final hasComparison = recent.isNotEmpty && previous.length >= 3;
    final hasTrend = recent.length >= 3 && previous.length >= 3;
    final trend = !hasTrend ? '—' :
        delta > .05 ? strings('upTrend') :
        delta < -.05 ? strings('downTrend') : strings('stableTrend');
    final trendColor = delta > .05 ? CodmColors.accent :
        delta < -.05 ? CodmColors.loss : CodmColors.muted;
    final goalComplete = records.isNotEmpty && overall >= kdGoal;
    final goalNote = records.isEmpty ? strings('goalEmpty') :
        goalComplete ? strings('goalAchieved') :
        '${strings('goalGap')} ${CodmStatsCalculator.formatKd(kdGoal - overall)} ${strings('goalReachedSuffix')}';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 8 : 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF10283B), Color(0xFF091927), Color(0xFF030A11)],
        ),
        border: Border.all(color: const Color(0xB800BCE9)),
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
        boxShadow: const [BoxShadow(color: Color(0x1600DFFF), blurRadius: 16)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _TrophyPulse(size: compact ? 17 : 22),
        SizedBox(width: compact ? 6 : 10),
        Expanded(child: Text(strings('premiumTitle'),
            style: TextStyle(fontSize: compact ? 13 : 15, fontWeight: FontWeight.w900,
                letterSpacing: .55, color: CodmColors.text))),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('competitive-info-button'),
            onTap: () => _showPremiumInfo(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: compact ? 5 : 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF071A28),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF28758B), width: 1.5),
              ),
              child: Text('INFO', style: TextStyle(
                color: const Color(0xFFE6F5FC),
                fontSize: compact ? 8 : 10,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              )),
            ),
          ),
        ),
      ]),
      SizedBox(height: compact ? 6 : 13),
      Column(key: const Key('competitive-top-row'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(key: const Key('competitive-last-five'),
            padding: EdgeInsets.all(compact ? 8 : 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [CodmColors.panel2, CodmColors.panel, CodmColors.panel2]),
              borderRadius: BorderRadius.circular(compact ? 13 : 20),
              border: Border.all(color: CodmColors.accent, width: compact ? 1.15 : 1.6),
              boxShadow: [
                BoxShadow(color: CodmColors.accent.withValues(alpha: .12),
                  blurRadius: compact ? 12 : 20, spreadRadius: .35),
                const BoxShadow(color: Color(0xAA000000), blurRadius: 12,
                  offset: Offset(0, 5)),
              ]),
            child: Stack(children: [
              Positioned(left: compact ? 34 : 46, right: compact ? 34 : 46, top: 0,
                child: Container(height: 1.4,
                  decoration: const BoxDecoration(gradient: LinearGradient(colors: [
                    Color(0x0000DFFF), CodmColors.accent, Color(0x0000DFFF)])))),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: compact ? 28 : 38, height: compact ? 28 : 38,
                    decoration: BoxDecoration(
                      color: CodmColors.panel,
                      borderRadius: BorderRadius.circular(compact ? 7 : 10),
                      border: Border.all(color: CodmColors.accent.withValues(alpha: .82)),
                      boxShadow: [BoxShadow(color: CodmColors.accent.withValues(alpha: .2),
                        blurRadius: 9)]),
                    child: Icon(Icons.bar_chart_rounded,
                      color: CodmColors.accent, size: compact ? 20 : 27)),
                  SizedBox(width: compact ? 8 : 12),
                  Expanded(child: Text(strings('lastFive').toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: CodmColors.text,
                      fontSize: 17, letterSpacing: .8, fontWeight: FontWeight.w900).copyWith(
                        fontSize: compact ? 11 : 17, letterSpacing: compact ? .35 : .8))),

                ]),
                SizedBox(height: compact ? 9 : 14),
                Row(children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(child: Padding(
                      padding: EdgeInsets.only(
                        right: i == 4 ? 0 : (compact ? 4 : 8)),
                      child: _RecentResult(
                        key: ValueKey('competitive-result-$i'),
                        record: i < recent.length ? recent[i] : null,
                        won: i < recent.length && _won(recent[i]),
                        lost: i < recent.length && _lost(recent[i]),
                        strings: strings,
                        compact: compact,
                      ),
                    )),
                ]),
              ]),
            ]),
          ),
          SizedBox(height: compact ? 6 : 8),
          Container(key: const Key('competitive-recent-kd'),
            padding: EdgeInsets.all(compact ? 7 : 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [
                Color(0xFF10283B), Color(0xFF091927)]),
              borderRadius: BorderRadius.circular(compact ? 10 : 16),
              border: Border.all(color: const Color(0xB315506A))),
            child: Row(children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PremiumLabel(strings('recentKd'), compact: compact),
                  SizedBox(height: compact ? 4 : 7),
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 7, children: [
                    Text(recent.isEmpty ? '—' : CodmStatsCalculator.formatKd(recentKd),
                      style: TextStyle(fontSize: compact ? 18 : 23,
                        height: 1.05, fontWeight: FontWeight.w900,
                        color: CodmColors.text)),
                    if (hasComparison)
                      Text('${delta > 0 ? '+' : ''}${CodmStatsCalculator.formatKd(delta.abs())}',
                        style: TextStyle(fontSize: compact ? 9 : 11,
                          fontWeight: FontWeight.w800, color: trendColor)),
                  ]),
                ],
              )),
              const SizedBox(width: 8),
              Expanded(child: Text(
                recent.isEmpty ? strings('noMatches')
                  : '${recent.length}${strings('recentAvailable')}',
                textAlign: TextAlign.end,
                style: TextStyle(color: CodmColors.muted,
                  fontSize: compact ? 8 : 10, height: 1.35))),
            ]),
          ),
        ]),
      SizedBox(height: compact ? 5 : 9),
      Row(key: const Key('competitive-stats-grid'), children: [
        Expanded(child: _PremiumMetric(strings('currentStreak'),
            currentStreak > 0 ? '$currentStreak' : '—',
            currentStreak > 0 ? currentType == 'win' ? strings('winStreak') : strings('lossStreak')
                : strings('noStreak'), compact: compact)),
        SizedBox(width: compact ? 5 : 8),
        Expanded(child: _PremiumMetric(strings('bestStreak'), bestWin > 0 ? '$bestWin' : '—',
            bestWin > 0 ? strings('bestWinStreak') : strings('noBestWinStreak'), compact: compact)),
        SizedBox(width: compact ? 5 : 8),
        Expanded(child: _PremiumMetric(strings('trend'), trend,
            hasTrend ? '${delta > 0 ? '+' : ''}${CodmStatsCalculator.formatKd(delta.abs())} ${strings('deltaComparison')}'
                : strings('recordMore'), valueColor: trendColor, compact: compact)),
      ]),
      SizedBox(height: compact ? 5 : 10),
      Container(key: const Key('competitive-goal-card'),
        padding: EdgeInsets.all(compact ? 7 : 13),
        decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(compact ? 12 : 19),
            border: Border.all(color: const Color(0xC700DFFF)),
            gradient: const LinearGradient(colors: [Color(0xFF0B2030), Color(0xFF071522)])),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Row(children: [
              const Text('🎯', style: TextStyle(fontSize: 15)), const SizedBox(width: 7),
              Expanded(child: Text(strings('competitiveGoal'), style: TextStyle(
                  color: CodmColors.accent, fontWeight: FontWeight.w900, fontSize: compact ? 10 : 13, letterSpacing: .2))),
            ])),
            TextButton(onPressed: () => _editGoal(context),
              style: TextButton.styleFrom(minimumSize: Size.zero,
                padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 12, vertical: compact ? 4 : 7),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999),
                    side: const BorderSide(color: CodmColors.line))),
              child: Text(strings('editGoal').toUpperCase(), style: TextStyle(
                  fontSize: compact ? 8 : 10, fontWeight: FontWeight.w800, color: CodmColors.text))),
          ]),
          SizedBox(height: compact ? 4 : 10),
          RichText(text: TextSpan(style: TextStyle(color: CodmColors.text,
              fontSize: compact ? 11 : 14, fontWeight: FontWeight.w700),
            children: [TextSpan(text: strings('goalPrefix')), TextSpan(text: CodmStatsCalculator.formatKd(kdGoal))])),
          SizedBox(height: compact ? 4 : 12),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Row(children: [
              Expanded(child: _GoalValue(strings('currentKd'), CodmStatsCalculator.formatKd(overall),
                  valueColor: const Color(0xFFFFB4BB), compact: compact)),
              SizedBox(width: compact ? 5 : 10),
              Expanded(child: _GoalValue(strings('target'), CodmStatsCalculator.formatKd(kdGoal), showDivider: false, compact: compact)),
            ])),
            SizedBox(width: compact ? 6 : 12),
            _GoalProgressRing(key: ValueKey('goal-ring-$animationVersion'), progress: progress / 100, label: '$progress%', complete: goalComplete),
          ]),
          SizedBox(height: compact ? 5 : 12),
          ClipRRect(borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(minHeight: compact ? 5 : 8, value: progress / 100,
              backgroundColor: CodmColors.line,
              valueColor: const AlwaysStoppedAnimation(CodmColors.accent))),
          SizedBox(height: compact ? 4 : 10),
          Text(goalNote, style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 11, height: 1.25)),
        ]),
      ),
      SizedBox(height: compact ? 4 : 10),
      Text(strings('premiumFootnote'), style: TextStyle(
          color: CodmColors.muted, fontSize: compact ? 10 : 10, height: compact ? 1.2 : 1.45)),
    ]));
  }
}

class _PremiumLabel extends StatelessWidget {
  const _PremiumLabel(this.value, {this.compact = false});
  final String value;
  final bool compact;
  @override
  Widget build(BuildContext context) => Text(value.toUpperCase(),
      style: TextStyle(fontSize: compact ? 8 : 10, letterSpacing: compact ? .2 : .65,
          color: CodmColors.muted, height: compact ? 1.2 : 1.35));
}

class _GoalValue extends StatelessWidget {
  const _GoalValue(this.label, this.value, {this.valueColor, this.showDivider = true, this.compact = false});
  final String label, value;
  final Color? valueColor;
  final bool showDivider, compact;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.only(right: compact ? 4 : 8),
    decoration: BoxDecoration(border: Border(
      right: BorderSide(color: showDivider ? CodmColors.line : Colors.transparent, width: .6))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(color: CodmColors.muted,
          fontSize: compact ? 8 : 10, fontWeight: FontWeight.w700)),
      SizedBox(height: compact ? 2 : 4),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: valueColor ?? CodmColors.text,
              fontSize: compact ? 16 : 24, height: 1.1, fontWeight: FontWeight.w900)),
    ]),
  );
}


class _GoalProgressRing extends StatelessWidget {
  const _GoalProgressRing({super.key, required this.progress, required this.label, required this.complete});
  final double progress;
  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 50.0 : 56.0;
    return SizedBox(
      width: diameter,
      height: diameter,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => CustomPaint(
          key: const Key('goal-ring-completion-led'),
          foregroundPainter: complete ? const _GoalRingLedPainter() : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(child: CircularProgressIndicator(
                key: const Key('goal-ring-track'),
                value: 1,
                strokeWidth: 5.6,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation(CodmColors.goalTrack),
              )),
              SizedBox.expand(child: CircularProgressIndicator(
                key: const Key('goal-ring-progress'),
                value: value,
                strokeWidth: 5.6,
                strokeCap: StrokeCap.round,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation(CodmColors.accent),
              )),
              Text(label, style: TextStyle(
                color: const Color(0xFFFFFFFF),
                fontSize: diameter <= 50 ? 12 : 13,
                fontWeight: FontWeight.w900,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalRingLedPainter extends CustomPainter {
  const _GoalRingLedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // O LED acompanha somente a circunferência externa; o centro permanece limpo.
    final radius = size.shortestSide / 2 - 1.5;
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = const Color(0xFF00E5FF).withValues(alpha: 1.0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 7.0);
    canvas.drawCircle(center, radius, glow);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..color = const Color(0xFFD6FCFF).withValues(alpha: 1.0);
    canvas.drawCircle(center, radius, edge);
  }

  @override
  bool shouldRepaint(covariant _GoalRingLedPainter oldDelegate) => false;
}

class _PremiumMetric extends StatelessWidget {
  const _PremiumMetric(this.label, this.value, this.detail, {this.valueColor, this.compact = false});
  final String label, value, detail; final Color? valueColor; final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: compact ? 0 : 91),
    padding: EdgeInsets.symmetric(vertical: compact ? 6 : 10, horizontal: compact ? 5 : 8),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF10283B), Color(0xFF091927)]),
      borderRadius: BorderRadius.circular(compact ? 10 : 16),
      border: Border.all(color: const Color(0xB315506A))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 10, letterSpacing: .45,
          height: 1.2, fontWeight: FontWeight.w700)),
      SizedBox(height: compact ? 4 : 8),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: valueColor ?? CodmColors.text, fontSize: compact ? 16 : 19,
          height: 1.2, fontWeight: FontWeight.w900)),
      SizedBox(height: compact ? 3 : 5),
      Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 10, height: 1.2)),
    ]),
  );
}

class _MapCardNeonFrame extends StatefulWidget {
  const _MapCardNeonFrame({required this.child});
  final Widget child;
  @override
  State<_MapCardNeonFrame> createState() => _MapCardNeonFrameState();
}
class _MapCardNeonFrameState extends State<_MapCardNeonFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3200));
  @override
  void initState() { super.initState(); if (!kDebugMode) _pulse.repeat(reverse: true); }
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final cyan = Color.lerp(const Color(0xFF087DA5), const Color(0xFF27EAFF), phase)!;
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF071521),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cyan, width: 2),
          boxShadow: [BoxShadow(
            color: const Color(0xFF00CFFF).withValues(alpha: .18 + phase * .34),
            blurRadius: 6 + phase * 5, spreadRadius: .2,
          )],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
      );
    },
    child: widget.child,
  );
}
class _MapKdBars extends StatefulWidget {
  const _MapKdBars({required this.map, required this.color});
  final String map;
  final Color color;
  @override
  State<_MapKdBars> createState() => _MapKdBarsState();
}
class _MapKdBarsState extends State<_MapKdBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1800));
  @override
  void initState() { super.initState(); if (!kDebugMode) _pulse.repeat(reverse: true); }
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final border = Color.lerp(widget.color, Colors.white, .48)!;
      return Transform(
        key: Key('analysis-map-kd-bars-${widget.map}'),
        transform: Matrix4.skewX(-.466),
        child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) =>
          Padding(
            padding: EdgeInsets.only(right: index == 4 ? 0 : 4),
            child: Container(
              key: Key('analysis-map-kd-bar-${widget.map}-$index'),
              width: 8, height: 22,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: .86 + phase * .14),
                border: Border.all(color: border),
                boxShadow: [BoxShadow(
                  color: widget.color.withValues(alpha: .42 + phase * .36),
                  blurRadius: 5 + phase * 5,
                )],
              ),
            ),
          )),
        ),
      );
    },
  );
}

class _MapBarNeonGlow extends StatefulWidget {
  const _MapBarNeonGlow({required this.map, required this.index, required this.height});
  final String map;
  final int index;
  final double height;

  @override
  State<_MapBarNeonGlow> createState() => _MapBarNeonGlowState();
}

class _MapBarNeonGlowState extends State<_MapBarNeonGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      Future<void>.delayed(Duration(milliseconds: widget.index * 150), () {
        if (mounted) _pulse.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      return Container(
        key: Key('analysis-map-bar-glow-${widget.map}-${widget.index}'),
        height: widget.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFF65F5FF), const Color(0xFFB9FAFF), phase)!,
              Color.lerp(const Color(0xFF008FCB), const Color(0xFF00DFFF), phase)!,
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00CDFF).withValues(alpha: .45 + phase * .45),
              blurRadius: 4 + phase * 5,
            ),
          ],
        ),
      );
    },
  );
}

class _MapThumbnail extends StatelessWidget {
  const _MapThumbnail({
    super.key,
    required this.map,
    required this.width,
    required this.height,
  });

  final String map;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      width: width,
      height: height,
      child: FutureBuilder<Uint8List?>(
        future: _MapArtwork.imageFor(map),
        builder: (context, snapshot) => snapshot.data == null
          ? const ColoredBox(
              color: Color(0xFF071521),
              child: Icon(Icons.map_outlined, color: CodmColors.muted),
            )
          : Image.memory(snapshot.data!, fit: BoxFit.cover),
      ),
    ),
  );
}

class _MapArtwork {
  static Future<Map<String, Uint8List>>? _cache;

  static Future<Map<String, Uint8List>> load() =>
      _cache ??= _loadFromOriginalHtml();

  static Future<Map<String, Uint8List>> _loadFromOriginalHtml() async {
    final html = await rootBundle.loadString('index.html');
    final declaration = html.indexOf('var FOTOS_MAPAS=');
    if (declaration < 0) return <String, Uint8List>{};
    final objectStart = html.indexOf('{', declaration);
    final objectEnd = html.indexOf('};', objectStart);
    if (objectStart < 0 || objectEnd < 0) return <String, Uint8List>{};
    final mapSource = html.substring(objectStart, objectEnd + 1);
    final images = <String, Uint8List>{};
    final pattern = RegExp(
      r'"([^"]+)"\s*:\s*"data:image/[^;]+;base64,([^"]+)"',
    );
    for (final match in pattern.allMatches(mapSource)) {
      final name = match.group(1);
      final encoded = match.group(2);
      if (name == null || encoded == null) continue;
      try {
        images[name.toUpperCase()] = base64Decode(encoded);
      } on FormatException {
        // Ignora somente uma imagem inválida; as demais continuam disponíveis.
      }
    }
    return images;
  }

  static String _canonical(String value) {
    final key = value.trim().toUpperCase();
    const aliases = <String, String>{
      'ESTANDE DE TIRO': 'FIRING RANGE',
      'CAMPO DE TIRO': 'FIRING RANGE',
      'INCURSÃO': 'RAID',
      'INCURSAO': 'RAID',
      'BASE DE LANÇAMENTO': 'TAKEOFF',
      'BASE DE LANCAMENTO': 'TAKEOFF',
      'DECOLAGEM': 'TAKEOFF',
      'DESPEGUE': 'TAKEOFF',
      'ENCRUZILHADA': 'CROSSROADS',
      'ENCRUZILHADA STRIKE': 'CROSSROADS',
      'CRUCE': 'CROSSROADS',
      'CRUCE STRIKE': 'CROSSROADS',
      'CROSSROADS STRIKE': 'CROSSROADS',
    };
    return aliases[key] ?? key;
  }

  static Future<Uint8List?> imageFor(String map) async =>
      (await load())[_canonical(map)];
}

class _RecentResult extends StatelessWidget {
  const _RecentResult({super.key, required this.record, required this.won,
    required this.lost, required this.strings, this.compact = false});
  final MatchRecord? record;
  final bool won, lost;
  final AppStrings strings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final empty = record == null;
    final color = empty ? CodmColors.accent
        : won ? CodmColors.accent
        : lost ? const Color(0xFFFF3158) : const Color(0xFF9AA7A0);
    final height = compact ? 58.0 : 104.0;
    final result = empty ? '—' : won ? strings('winShort') : lost ? strings('lossShort') : '•';
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: empty
            ? const [CodmColors.panel2, CodmColors.panel]
            : const [Color(0xFF071522), Color(0xFF030A11)],
        ),
        borderRadius: BorderRadius.circular(compact ? 9 : 15),
        border: Border.all(color: color.withValues(alpha: empty ? .55 : .92),
          width: compact ? 1.05 : 1.45),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: empty ? .025 : .2),
            blurRadius: compact ? 7 : 14, spreadRadius: .25,
            offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 8 : 14),
        child: Stack(fit: StackFit.expand, children: [
          if (!empty)
            FutureBuilder<Uint8List?>(
              future: _MapArtwork.imageFor(record!.map),
              builder: (context, snapshot) => snapshot.data == null
                ? const ColoredBox(color: CodmColors.panel)
                : Image.memory(snapshot.data!, fit: BoxFit.cover),
            )
          else
            const ColoredBox(color: CodmColors.panel),
          if (!empty)
            const DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x10000000), Color(0x30000000),
                  Color(0xC9000000), Color(0xF5000000)],
                stops: [0, .38, .72, 1],
              ),
            )),
          if (!empty)
            Positioned(left: 0, right: 0, top: 0,
              child: Container(height: compact ? 1.5 : 2.2,
                color: color.withValues(alpha: .95))),
          Positioned(
            top: compact ? 3 : 7, right: compact ? 3 : 7,
            child: Container(
              width: compact ? 18 : 34, height: compact ? 19 : 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: empty ? CodmColors.panel2 : const Color(0xE908100B),
                borderRadius: BorderRadius.circular(compact ? 5 : 8),
                border: Border.all(color: color.withValues(alpha: empty ? .55 : 1),
                  width: compact ? 1 : 1.35),
                boxShadow: empty ? const [] : [
                  BoxShadow(color: color.withValues(alpha: .32),
                    blurRadius: compact ? 5 : 10)],
              ),
              child: Text(result, style: TextStyle(
                color: empty ? CodmColors.muted : color,
                fontSize: compact ? 11 : 21,
                height: 1, fontWeight: FontWeight.w900,
              )),
            ),
          ),
          Positioned(
            left: compact ? 2 : 7, right: compact ? 2 : 7,
            bottom: compact ? 4 : 9,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(record?.map.toUpperCase() ?? '—',
                maxLines: 1, textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: CodmColors.text,
                  fontSize: compact ? 7.2 : 13, height: 1.05,
                  letterSpacing: compact ? 0 : .45,
                  fontWeight: FontWeight.w900,
                  shadows: empty ? const [] : const [
                    Shadow(color: Colors.black, blurRadius: 6)])),
              SizedBox(height: compact ? 2 : 5),
              Text(record?.score ?? '—',
                maxLines: 1, textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CodmColors.text,
                  fontSize: 15, height: 1, letterSpacing: .2,
                  fontWeight: FontWeight.w900).copyWith(
                    fontSize: compact ? 8.2 : 15,
                    shadows: empty ? const [] : const [
                      Shadow(color: Colors.black, blurRadius: 6)])),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _AvatarButtonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const cut = 13.0;
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

const _codmAvatars = <(int, String)>[
  (1, 'Urban Tracker'), (2, 'Artery'), (3, 'Manta Ray'),
  (4, 'Vivian Harris'), (5, 'Kestrel'), (6, 'Alias'),
  (7, 'Outrider'), (8, 'Scylla'), (9, 'Siren'),
];

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name, required this.avatarId, required this.strings,
    required this.onNameChanged, required this.onAvatarChanged,
  });
  final String name;
  final int avatarId;
  final AppStrings strings;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int> onAvatarChanged;
  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: name);
    final value = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      backgroundColor: CodmColors.panel, title: Text(strings('editName')),
      content: TextField(controller: controller, maxLength: 24, autofocus: true),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(strings('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: Text(strings('save'))),
      ],
    ));
    controller.dispose();
    if (value != null) onNameChanged(value);
  }
  Future<void> _chooseAvatar(BuildContext context) async {
    // Molduras por identidade visual de cada arte, na ordem de _codmAvatars.
    // Urban Tracker usa bronze metálico inclusive quando selecionada; nunca verde.
    const rarityColors = <Color>[
      Color(0xFFC58A4A), Color(0xFFFF315B), Color(0xFF00DFFF),
      Color(0xFFFFC928), Color(0xFF48CFFF), Color(0xFFFF4A91),
      Color(0xFF348CFF), Color(0xFFB66BFF), Color(0xFF00DFFF),
    ];
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .96),
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: const Color(0xFF02070D),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Column(children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(builder: (context) {
                    final title = strings('avatarTitle');
                    final split = title.lastIndexOf(' ');
                    return RichText(key: const Key('avatar-picker-title'), text: TextSpan(
                      style: const TextStyle(fontSize: 17,
                        fontWeight: FontWeight.w900, letterSpacing: .35),
                      children: [
                        TextSpan(text: split < 0 ? '' : title.substring(0, split + 1),
                          style: const TextStyle(color: CodmColors.text)),
                        TextSpan(text: split < 0 ? title : title.substring(split + 1),
                          style: const TextStyle(color: Color(0xFF00F52B))),
                      ],
                    ));
                  }),
                  const SizedBox(height: 3),
                  Text(strings('avatarSubtitle'), style: const TextStyle(
                    color: CodmColors.muted, fontSize: 9, fontWeight: FontWeight.w800,
                    letterSpacing: .25)),
                ])),
              Material(
                color: const Color(0xFF06111B),
                shape: const BeveledRectangleBorder(
                  side: BorderSide(color: Color(0xFF00E94F), width: 1.5),
                  borderRadius: BorderRadius.all(Radius.circular(7))),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: strings('closeAvatar'),
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                  constraints: const BoxConstraints.tightFor(width: 40, height: 38),
                  padding: EdgeInsets.zero,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Expanded(child: GridView.builder(
              key: const Key('avatar-selection-grid'),
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: _codmAvatars.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 9, crossAxisSpacing: 8,
                childAspectRatio: .92),
              itemBuilder: (context, index) {
                final avatar = _codmAvatars[index];
                final selected = avatarId == avatar.$1;
                final color = avatar.$1 == 1
                    ? rarityColors[index] // Urban Tracker nunca recebe borda verde, nem selecionada.
                    : selected ? const Color(0xFF00F52B) : rarityColors[index];
                final shape = BeveledRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(color: color, width: selected ? 2.2 : 1.25));
                return Material(
                  key: Key('avatar-option-${avatar.$1}'),
                  color: CodmColors.panel2,
                  shape: shape,
                  elevation: selected ? 9 : 1,
                  shadowColor: color.withValues(alpha: selected ? .85 : .18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () { onAvatarChanged(avatar.$1); Navigator.pop(dialogContext); },
                    child: Stack(fit: StackFit.expand, children: [
                      // Os arquivos oficiais já incluem moldura, numeração e nome.
                      // Não desenhar esses elementos novamente sobre a arte.
                      Image.asset('assets/avatars/${avatar.$1}.jpg',
                        fit: BoxFit.cover, alignment: Alignment.center),
                      if (selected) Positioned(right: 5, top: 5, child: Container(
                        width: 19, height: 19,
                        decoration: const BoxDecoration(color: Color(0xFF00F52B)),
                        child: const Icon(Icons.check, color: Color(0xFF031007), size: 15))),
                    ]),
                  ),
                );
              },
            )),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: const Color(0xFF00F52B).withValues(alpha: .38),
                  blurRadius: 16, spreadRadius: 1),
              ]),
              child: ClipPath(
                clipper: _AvatarButtonClipper(),
                child: Material(
                  color: const Color(0xFF00F52B),
                  child: InkWell(
                    key: const Key('avatar-picker-close'),
                    onTap: () => Navigator.pop(dialogContext),
                    child: Center(child: Text(strings('closeAvatar').toUpperCase(),
                      style: const TextStyle(color: Color(0xFF031007),
                        fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: .6))),
                  ),
                ),
              ),
            ),
          ]),
        )),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width <= 380;
    final avatarSize = narrow ? 40.0 : 44.0;
    return Container(
    padding: EdgeInsets.symmetric(horizontal: narrow ? 9 : 11, vertical: narrow ? 7 : 8),
    decoration: BoxDecoration(color: CodmColors.panel,
      gradient: LinearGradient(colors: [CodmColors.accent.withValues(alpha: .16), CodmColors.panel.withValues(alpha: .15)]),
      border: Border.all(color: CodmColors.line.withValues(alpha: .65)),
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(17), topRight: Radius.circular(7), bottomRight: Radius.circular(17), bottomLeft: Radius.circular(7))),
    child: Row(children: [
      InkWell(onTap: () => _chooseAvatar(context), borderRadius: BorderRadius.circular(32),
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            key: const Key('profile-avatar-image'),
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CodmColors.accent, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/profile_avatars/$avatarId.webp',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: CodmColors.accent),
              ),
            ),
          ),
          Positioned(right: -1, bottom: -1, child: Container(width: 15, height: 15,
            decoration: BoxDecoration(color: CodmColors.accent, shape: BoxShape.circle),
            child: const Icon(Icons.add, size: 10, color: CodmColors.background))),
        ])),
      const SizedBox(width: 10),
      Expanded(child: Text(name.trim().isEmpty ? strings('player') : name.trim().toUpperCase(),
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.text, fontSize: narrow ? 15 : 16, height: 1.15, fontWeight: FontWeight.w900))),
      const SizedBox(width: 10),
      InkWell(onTap: () => _editName(context), borderRadius: BorderRadius.circular(10),
        child: Container(height: narrow ? 24 : 25,
          padding: EdgeInsets.symmetric(horizontal: narrow ? 6 : 7, vertical: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .06),
            border: Border.all(color: CodmColors.line), borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(2), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(2))),
          child: Text(strings('editProfile').toUpperCase(),
            style: TextStyle(color: CodmColors.text, fontSize: narrow ? 7.5 : 8, fontWeight: FontWeight.w800)))),
    ]),
  );
  }
}

class _InfoOrbitPulse extends StatefulWidget {
  const _InfoOrbitPulse({super.key, this.size = 20});
  final double size;

  @override
  State<_InfoOrbitPulse> createState() => _InfoOrbitPulseState();
}

class _InfoOrbitPulseState extends State<_InfoOrbitPulse>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, _) {
      final pulse = Curves.easeInOut.transform(_pulse.value);
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(alignment: Alignment.center, children: [
          Transform.scale(
            scale: .86 + pulse * .14,
            child: Opacity(
              opacity: .55 + pulse * .45,
              child: Container(
                width: widget.size - 3,
                height: widget.size - 3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF69F7FF),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00DFFF).withValues(alpha: .12 + pulse * .32),
                      blurRadius: 3 + pulse * 5,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Text('i', style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 15,
            height: 1,
            fontWeight: FontWeight.w700,
            color: Color(0xFF83FBFF),
            shadows: [Shadow(color: Color(0xFF00DFFF), blurRadius: 7)],
          )),
        ]),
      );
    },
  );
}

class _ProfileRing extends StatelessWidget {
  const _ProfileRing({this.circleKey, required this.animationVersion, required this.value,
    required this.label, required this.display, required this.color});
  final Key? circleKey;
  final int animationVersion;
  final double value;
  final String label;
  final String display;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 68.0 : 72.0;
    final icon = label.toLowerCase().contains('impact')
        ? Icons.bar_chart_rounded
        : label.toLowerCase().contains('win') || label.toLowerCase().contains('vit') ||
          label.toLowerCase().contains('vict')
            ? Icons.emoji_events_rounded
            : Icons.keyboard_double_arrow_down_rounded;
    return SizedBox(
      width: diameter + 8,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 19,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label.toUpperCase(),
            maxLines: 1, style: const TextStyle(color: CodmColors.text, fontSize: 9,
              fontWeight: FontWeight.w900, letterSpacing: .15))),
        ),
        const SizedBox(height: 3),
        SizedBox(
          key: circleKey,
          width: diameter,
          height: diameter,
          child: TweenAnimationBuilder<double>(
            key: ValueKey('profile-ring-$animationVersion-${circleKey ?? label}'),
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => _RingGlow(
              duration: const Duration(milliseconds: 1250),
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(child: CircularProgressIndicator(
                  value: 1, strokeWidth: 5,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(
                    CodmColors.ringTrack))),
                SizedBox.expand(child: CircularProgressIndicator(
                  value: progress, strokeWidth: 5, strokeCap: StrokeCap.round,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(color))),
                Padding(padding: const EdgeInsets.all(7), child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(display,
                      style: const TextStyle(color: CodmColors.text, fontSize: 15,
                        height: 1, fontWeight: FontWeight.w900))),
                    Container(height: 2, width: 34, margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(color: CodmColors.accent,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [BoxShadow(color: CodmColors.accent.withValues(alpha: .55),
                          blurRadius: 5)])),
                    Icon(icon, size: 13, color: CodmColors.text),
                  ],
                )),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
class _ProfileNumber extends StatelessWidget {
  const _ProfileNumber({required this.value, required this.label, this.color, this.led = false});
  final String value; final String label; final Color? color; final bool led;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
    decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: CodmColors.line)),
    child: Column(children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: Tween<double>(begin: .82, end: 1).animate(animation), child: child),
        ),
        child: Text(value, key: ValueKey(value), maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, height: 1.05, fontWeight: FontWeight.w900,
            color: color ?? CodmColors.text,
            shadows: led && color != null ? [
              Shadow(color: color!.withValues(alpha: .75), blurRadius: 7),
              Shadow(color: color!.withValues(alpha: .38), blurRadius: 13),
            ] : null)),
      ),
      const SizedBox(height: 3),
      Text(label.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 8, height: 1.1, color: CodmColors.muted)),
    ]),
  );
}
class _ProfileMini extends StatelessWidget {
  const _ProfileMini({required this.value, required this.label});
  final String value; final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
    decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(9),
      border: Border.all(color: CodmColors.line)),
    child: Column(children: [
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: CodmColors.text)),
      const SizedBox(height: 1),
      Text(label.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 8, color: CodmColors.muted)),
    ]),
  );
}

class _IndicatorHelp extends StatelessWidget {
  const _IndicatorHelp({required this.title,required this.description,required this.ranges}); final String title; final String description; final List<(String,Color)> ranges;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title.toUpperCase(),style:const TextStyle(color:CodmColors.text,fontSize:11,fontWeight:FontWeight.w900)),const SizedBox(height:4),
    Text(description,style:const TextStyle(color:CodmColors.muted,fontSize:9.5,height:1.35)),
    if(ranges.isNotEmpty)...[const SizedBox(height:5),Wrap(spacing:5,runSpacing:4,children:[for(final range in ranges)Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),decoration:BoxDecoration(color:CodmColors.panel2,borderRadius:BorderRadius.circular(7)),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(width:7,height:7,decoration:BoxDecoration(color:range.$2,shape:BoxShape.circle)),const SizedBox(width:5),Text(range.$1,style:const TextStyle(color:CodmColors.text,fontSize:9))]))])],
  ]));
}
class ProfileMapSection extends StatefulWidget {
  const ProfileMapSection({super.key, required this.strings, required this.records});
  final AppStrings strings;
  final List<MatchRecord> records;
  @override
  State<ProfileMapSection> createState() => _ProfileMapSectionState();
}

class _ProfileMapSectionState extends State<ProfileMapSection> {
  bool _showAll = false;
  String? _expandedMap;
  @override
  Widget build(BuildContext context) {
    final complete = widget.records.where((r) => r.isComplete).toList();
    final performance = CodmStatsCalculator.byMap(complete);
    final latest = <String, DateTime>{};
    for (final record in widget.records) {
      final prior = latest[record.map];
      if (prior == null || record.date.isAfter(prior)) latest[record.map] = record.date;
    }
    performance.sort((a, b) => (latest[b.map] ?? DateTime(0))
        .compareTo(latest[a.map] ?? DateTime(0)));
    final visible = _showAll ? performance : performance.take(3).toList();
    return _Panel(padding: const EdgeInsets.all(9), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.query_stats, color: CodmColors.accent, size: 17),
          const SizedBox(width: 7),
          Expanded(child: Text(widget.strings('maps'),
            style: const TextStyle(color: CodmColors.text, fontSize: 13,
              fontWeight: FontWeight.w900))),
          if (performance.length > 3)
            TextButton(key: const Key('profile-maps-toggle'),
              onPressed: () => setState(() => _showAll = !_showAll),
              child: Text(_showAll ? widget.strings('showLess') :
                widget.strings('showAll'), style: const TextStyle(fontSize: 10,
                  fontWeight: FontWeight.w900, color: CodmColors.accent))),
        ]),
        if (performance.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(widget.strings('noMapData'), textAlign: TextAlign.center,
              style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
        for (final map in visible)
          _ProfileMapCard(key: ValueKey('profile-map-' + map.map),
            strings: widget.strings, performance: map,
            records: complete.where((r) => r.map == map.map).toList(),
            expanded: _expandedMap == map.map,
            onTap: () => setState(() => _expandedMap =
              _expandedMap == map.map ? null : map.map)),
      ],
    ));
  }
}

class _ProfileMapCard extends StatelessWidget {
  const _ProfileMapCard({super.key, required this.strings,
    required this.performance, required this.records,
    required this.expanded, required this.onTap});
  final AppStrings strings;
  final MapPerformance performance;
  final List<MatchRecord> records;
  final bool expanded;
  final VoidCallback onTap;
  bool _won(MatchRecord r) => RegExp(
    r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b', caseSensitive: false)
    .hasMatch(r.outcome);
  @override
  Widget build(BuildContext context) {
    final wins = records.where(_won).length;
    final losses = records.length - wins;
    final rate = records.isEmpty ? 0 : (wins / records.length * 100).round();
    final color = rate < 50 ? CodmColors.indicatorBad :
      rate < 60 ? CodmColors.indicatorMedium : CodmColors.indicatorGood;
    final kd = performance.mapKd;
    final kdColor = kd < 1.30 ? CodmColors.indicatorBad :
      kd < 1.60 ? CodmColors.indicatorMedium : CodmColors.indicatorGood;
    double average(int Function(MatchRecord) get) => records.isEmpty ? 0 :
      records.fold<int>(0, (sum, r) => sum + get(r)) / records.length;
    final lastFive = records.take(5).toList().reversed.toList();
    return Padding(padding: const EdgeInsets.only(top: 7),
      child: Container(decoration: BoxDecoration(color: CodmColors.panel2,
        border: Border.all(color: color.withValues(alpha: .7)),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [BoxShadow(color: color.withValues(alpha: .08), blurRadius: 8)]),
        child: Column(children: [
          InkWell(onTap: onTap, borderRadius: BorderRadius.circular(11),
            child: SizedBox(height: 86, child: Row(children: [
              ClipRRect(borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(10)),
                child: FutureBuilder<Uint8List?>(
                  future: _MapArtwork.imageFor(performance.map),
                  builder: (context, snapshot) => SizedBox(width: 92, height: 86,
                    child: snapshot.data == null
                      ? const ColoredBox(color: CodmColors.panel,
                        child: Icon(Icons.map_outlined, color: CodmColors.muted))
                      : Image.memory(snapshot.data!, fit: BoxFit.cover)))),
              const SizedBox(width: 9),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(performance.map.toUpperCase(), maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: CodmColors.text,
                      fontSize: 12, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(performance.matches.toString() + ' ' +
                    strings('matches').toLowerCase(),
                    style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                  const SizedBox(height: 4),
                  Text('KD ' + CodmStatsCalculator.formatKd(kd),
                    style: TextStyle(color: kdColor, fontSize: 12,
                      fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                ])),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 9),
                child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(children: List.generate(5, (index) => Container(
                      width: 4, height: 17 + index * 2,
                      margin: const EdgeInsets.only(left: 2),
                      decoration: BoxDecoration(color: color,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: .4),
                          blurRadius: 4)])))),
                    const SizedBox(height: 5),
                    Text('$rate%', style: TextStyle(color: color,
                      fontSize: 10, fontWeight: FontWeight.w900)),
                  ])),
              Icon(expanded ? Icons.keyboard_arrow_up :
                Icons.keyboard_arrow_down, color: CodmColors.accent, size: 19),
              const SizedBox(width: 5),
            ]))),
          if (expanded)
            Container(width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: BoxDecoration(border: Border(top:
                BorderSide(color: CodmColors.line.withValues(alpha: .8)))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    _MapDetailChip(label: strings('wins'), value: wins.toString(),
                      color: CodmColors.good),
                    _MapDetailChip(label: strings('losses'), value: losses.toString(),
                      color: CodmColors.loss),
                    _MapDetailChip(label: strings('winRate'), value: '$rate%',
                      color: color),
                    _MapDetailChip(label: strings('totalKills'),
                      value: average((r) => r.kills).toStringAsFixed(1)),
                    _MapDetailChip(label: strings('totalDeaths'),
                      value: average((r) => r.deaths).toStringAsFixed(1)),
                    _MapDetailChip(label: strings('totalAssists'),
                      value: average((r) => r.assists).toStringAsFixed(1)),
                  ]),
                  const SizedBox(height: 9),
                  Text(strings('lastMatchesKd'),
                    style: const TextStyle(color: CodmColors.muted,
                      fontSize: 9, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (final record in lastFive)
                      Expanded(child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(children: [
                          Text(CodmStatsCalculator.mapKd(kills: record.kills,
                            deaths: record.deaths).toStringAsFixed(1),
                            style: const TextStyle(color: CodmColors.text,
                              fontSize: 8, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Container(height: 12 + CodmStatsCalculator.mapKd(
                            kills: record.kills, deaths: record.deaths)
                            .clamp(0.0, 4.0) * 10,
                            decoration: BoxDecoration(
                              color: _won(record) ? CodmColors.good : CodmColors.loss,
                              borderRadius: BorderRadius.circular(3))),
                        ]))),
                  ]),
                  const SizedBox(height: 4),
                  Text('KD ' + CodmStatsCalculator.formatKd(kd) + ' · ' +
                    performance.kills.toString() + ' ' +
                    strings('totalKills') + ' · ' +
                    performance.deaths.toString() + ' ' +
                    strings('totalDeaths'),
                    style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                ])),
        ])));
  }
}

class _MapDetailChip extends StatelessWidget {
  const _MapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(color: color, fontSize: 11,
        fontWeight: FontWeight.w900)),
      Text(label.toUpperCase(), style: const TextStyle(
        color: CodmColors.muted, fontSize: 7)),
    ]));
}

class ProfileRecentMatches extends StatelessWidget {
  const ProfileRecentMatches({super.key, required this.strings,
    required this.records, required this.onEdit, required this.onDelete});
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onEdit;
  final Future<void> Function(String) onDelete;
  bool _won(MatchRecord r) => RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY',
    caseSensitive: false).hasMatch(r.outcome);
  bool _lost(MatchRecord r) => RegExp(r'DERROTA|DEFEAT|LOSS',
    caseSensitive: false).hasMatch(r.outcome);
  Future<void> _edit(BuildContext context, MatchRecord record) async {
    final edited = await _showProfileMatchEditor(context, strings, record);
    if (edited != null) await onEdit(edited);
  }
  Future<void> _delete(BuildContext context, MatchRecord record) async {
    final confirmed = await showDialog<bool>(context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(strings('confirmDelete')),
        content: Text(strings('deleteWarning')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings('cancel'))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings('delete'))),
        ],
      ));
    if (confirmed == true) await onDelete(record.id);
  }
  @override
  Widget build(BuildContext context) {
    final latest = records.where((r) => r.isComplete).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final visibleLatest = latest.take(5).toList();
    return _Panel(padding: const EdgeInsets.all(9), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.history, color: CodmColors.accent, size: 17),
          const SizedBox(width: 7),
          Expanded(child: Text(strings('recentMatches'),
            style: const TextStyle(color: CodmColors.text, fontSize: 13,
              fontWeight: FontWeight.w900))),
        ]),
        if (latest.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(strings('noRecentMatches'), textAlign: TextAlign.center,
              style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
        for (final record in visibleLatest)
          Padding(padding: const EdgeInsets.only(top: 8),
            child: Container(decoration: BoxDecoration(
              color: CodmColors.panel2,
              border: Border.all(color: _won(record)
                ? CodmColors.good.withValues(alpha: .8)
                : _lost(record) ? CodmColors.loss.withValues(alpha: .8)
                  : CodmColors.line),
              borderRadius: BorderRadius.circular(11)),
              child: Column(children: [
                Padding(padding: const EdgeInsets.all(8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(7),
                        child: FutureBuilder<Uint8List?>(
                          future: _MapArtwork.imageFor(record.map),
                          builder: (context, snapshot) => SizedBox(
                            width: 68, height: 94,
                            child: snapshot.data == null
                              ? const ColoredBox(color: CodmColors.panel,
                                child: Icon(Icons.map_outlined, color: CodmColors.muted))
                              : Image.memory(snapshot.data!, fit: BoxFit.cover)))),
                      const SizedBox(width: 9),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(record.outcome.toUpperCase(),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900,
                              color: _won(record) ? CodmColors.good :
                                _lost(record) ? CodmColors.loss : CodmColors.text)),
                          const SizedBox(height: 4),
                          Text(record.map.toUpperCase() + ' · ' +
                            record.mode.toUpperCase() + ' · ' + record.score,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: CodmColors.text,
                              fontSize: 10, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 9, runSpacing: 4, children: [
                            _RecentStat(label: 'KD', value:
                              CodmStatsCalculator.formatKd(CodmStatsCalculator.normalKd(kills: record.kills,
                                assists: record.assists, deaths: record.deaths) ?? 0)),
                            _RecentStat(label: '%', value:
                              (record.accuracy ?? 0).toStringAsFixed(0)),
                          ]),
                          const SizedBox(height: 6),
                          Wrap(spacing: 10, runSpacing: 3, children: [
                            Text(_profileDate(record.date),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                            Text(strings.mapAddedLabel(record.mapAddedAt ?? record.date),
                              key: Key('recent-map-added-${record.id}'),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 8)),
                            Text(strings('impact') + ': ' + (record.impact ?? 0).toString(),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                          ]),
                        ])),
                    ])),
                Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Row(children: [
                    Expanded(child: OutlinedButton.icon(
                      key: Key('profile-edit-' + record.id),
                      onPressed: () => _edit(context, record),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: Text(strings('edit')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CodmColors.accent,
                        side: BorderSide(color: CodmColors.accent.withValues(alpha: .65)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)))),
                    const SizedBox(width: 7),
                    Expanded(child: OutlinedButton.icon(
                      key: Key('profile-delete-' + record.id),
                      onPressed: () => _delete(context, record),
                      icon: const Icon(Icons.delete_outline, size: 14),
                      label: Text(strings('delete')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CodmColors.loss,
                        side: BorderSide(color: CodmColors.loss.withValues(alpha: .65)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)))),
                  ])),
              ]))),
      ],
    ));
  }
}

class _RecentStat extends StatelessWidget {
  const _RecentStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Text('$label $value',
    style: const TextStyle(color: CodmColors.text, fontSize: 9,
      fontWeight: FontWeight.w800));
}

String _profileDate(DateTime d) => d.day.toString().padLeft(2, '0') + '/' +
  d.month.toString().padLeft(2, '0') + '/' + d.year.toString();

Future<void> _showStoredMatchPrint(BuildContext context, MatchRecord record) async {
  final path = (record.printPartida ?? record.printIncompleto)?.toString() ?? '';
  if (path.isEmpty || !await File(path).exists() || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFF061522),
      insetPadding: const EdgeInsets.all(12),
      child: Stack(children: [
        InteractiveViewer(minScale: .8, maxScale: 5,
          child: Image.file(File(path), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image_outlined,
                color: Colors.white54, size: 48)))),
        Positioned(top: 4, right: 4, child: IconButton(
          onPressed: () => Navigator.pop(dialogContext),
          icon: const Icon(Icons.close, color: Colors.white))),
      ]),
    ),
  );
}

Future<MatchRecord?> _showProfileMatchEditor(
  BuildContext context, AppStrings strings, MatchRecord record) async {
  final score = TextEditingController(text: record.score);
  final kills = TextEditingController(text: record.kills.toString());
  final deaths = TextEditingController(text: record.deaths.toString());
  final assists = TextEditingController(text: record.assists.toString());
  final accuracy = TextEditingController(text: (record.accuracy ?? 0).toString());
  final impact = TextEditingController(text: (record.impact ?? 0).toString());
  const maps = ['DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS',
    'MELTDOWN','HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL'];
  var map = maps.contains(record.map) ? record.map : 'DESCONHECIDO';
  var outcome = record.outcome;
  var date = record.date.millisecondsSinceEpoch > 0 ? record.date : DateTime.now();
  MatchRecord? result;
  await showDialog<void>(context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(strings('editMatch')),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (((record.printPartida ?? record.printIncompleto)?.toString() ?? '').isNotEmpty &&
                File((record.printPartida ?? record.printIncompleto).toString()).existsSync())
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(strings('originalMatchPrint'),
                    style: TextStyle(color: CodmColors.muted, fontSize: 9,
                      fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  InkWell(
                    key: Key('edit-match-print-${record.id}'),
                    onTap: () => _showStoredMatchPrint(dialogContext, record),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(height: 150, width: double.infinity,
                        child: Image.file(
                          File((record.printPartida ?? record.printIncompleto).toString()),
                          fit: BoxFit.contain,
                        )),
                    ),
                  ),
                ]),
              ),
            DropdownButtonFormField<String>(
              initialValue: map, isExpanded: true,
              decoration: InputDecoration(labelText: strings('map'), isDense: true,
                labelStyle: const TextStyle(fontSize: 11),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
              dropdownColor: CodmColors.panel2,
              items: maps.map((m) => DropdownMenuItem(value: m,
                child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) { if (v != null) setDialogState(() => map = v); }),
            const SizedBox(height: 10),
            TextField(controller: score, decoration: InputDecoration(
              labelText: strings('score'), isDense: true,
              labelStyle: const TextStyle(fontSize: 11),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13))),
            Row(children: [
              Expanded(child: TextField(controller: kills, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('kills'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 10),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13)))),
              const SizedBox(width: 6),
              Expanded(child: TextField(controller: deaths, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('deaths'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 10),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13)))),
              const SizedBox(width: 6),
              Expanded(child: TextField(controller: assists, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('assists'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 9),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 7, vertical: 13)))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: impact, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('impact'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 11),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13)))),
              const SizedBox(width: 7),
              Expanded(child: TextField(controller: accuracy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: strings('accuracy'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 11),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13)))),
            ]),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: outcome,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings('result'), isDense: true,
                labelStyle: const TextStyle(fontSize: 11),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
              dropdownColor: CodmColors.panel2,
              items: [
                DropdownMenuItem(value: 'VITÓRIA', child: Text(strings('win'))),
                DropdownMenuItem(value: 'DERROTA', child: Text(strings('loss')))],
              onChanged: (v) { if (v != null) setDialogState(() => outcome = v); }),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(context: dialogContext,
                  initialDate: date, firstDate: DateTime(2018), lastDate: DateTime.now());
                if (picked != null) setDialogState(() => date = picked);
              },
              icon: const Icon(Icons.calendar_today, size: 15),
              label: Text(_profileDate(date))),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings('cancel'))),
          FilledButton(onPressed: () {
            final k = int.tryParse(kills.text.trim());
            final d = int.tryParse(deaths.text.trim());
            final a = int.tryParse(assists.text.trim());
            final imp = int.tryParse(impact.text.trim());
            final acc = double.tryParse(accuracy.text.trim().replaceAll(',', '.'));
            if (k == null || d == null || a == null || imp == null || acc == null ||
                k < 0 || d < 0 || a < 0 || imp < 0 || acc < 0 || acc > 100 ||
                score.text.trim().isEmpty ||
                (MatchRecord.modeForMap(map).isNotEmpty &&
                 !MatchRecord.isValidScoreForMap(map, score.text.trim()))) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings('editValidationError'))));
              return;
            }
            result = MatchRecord(id: record.id, date: date,
              mode: MatchRecord.modeForMap(map), map: map,
              score: score.text.trim(), kills: k, deaths: d, assists: a,
              impact: imp, accuracy: acc, outcome: outcome, missingFields: const [],
              printPartida: record.printPartida, printIncompleto: record.printIncompleto,
              mapAddedAt: record.mapAddedAt);
            Navigator.pop(dialogContext);
          }, child: Text(strings('save'))),
        ],
      ),
    ));
  score.dispose(); kills.dispose(); deaths.dispose(); assists.dispose();
  accuracy.dispose(); impact.dispose();
  return result;
}


class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key, required this.strings, required this.records, required this.onEditMatch});
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onEditMatch;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _showAllMaps = false;
  String? _expandedAnalysisMap;
  int _mapPage = 0;
  String _mapQuery = '';
  String _mapSort = 'recent';

  AppStrings get strings => widget.strings;
  List<MatchRecord> get records => widget.records;

  String _t(String pt,String en,String es) => (strings.language=='en'?en:strings.language=='es'?es:pt).toUpperCase();
  String _f(double v,[int d=2])=>v.toStringAsFixed(d).replaceAll('.',',');
  bool _pos(num? v)=>v!=null&&v.isFinite&&v>0;
  bool _known(String v)=>RegExp(r'^(VIT[ÓO]RIA|VICTORIA|VICTORY|DERROTA|DEFEAT|DEFEATED|LOSS)$',caseSensitive:false).hasMatch(v.trim());
  bool _win(String v)=>RegExp(r'^(VIT[ÓO]RIA|VICTORIA|VICTORY)$',caseSensitive:false).hasMatch(v.trim());

  Future<void> _showRecentMatchDetails(BuildContext context, MatchRecord record) async {
    String date(DateTime value) =>
        '${value.day.toString().padLeft(2,'0')}/${value.month.toString().padLeft(2,'0')}/${value.year}';
    Widget detail(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 118, child: Text(label,
          style: const TextStyle(color: CodmColors.muted, fontSize: 12))),
        Expanded(child: Text(value,
          style: const TextStyle(color: CodmColors.text, fontSize: 12,
            fontWeight: FontWeight.w700))),
      ]),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(record.map.toUpperCase(),
          style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            detail(_t('Resultado','Result','Resultado'),
              _win(record.outcome) ? strings('win').toUpperCase() : strings('loss').toUpperCase()),
            detail(_t('Modo','Mode','Modo'), strings.modeName(record.mode)),
            detail(_t('Placar','Score','Marcador'), record.score),
            detail(_t('Baixas','Kills','Bajas'), record.kills.toString()),
            detail(_t('Mortes','Deaths','Muertes'), record.deaths.toString()),
            detail(_t('Assistências','Assists','Asistencias'), record.assists.toString()),
            detail('KD', CodmStatsCalculator.formatKd(
              (record.kills + record.assists) / (record.deaths > 0 ? record.deaths : 1))),
            detail(_t('Precisão','Accuracy','Precisión'),
              '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
            detail(_t('Data','Date','Fecha'), date(record.date)),
            detail(strings('impact').toUpperCase(), (record.impact ?? 0).toString()),
            detail(_t('Tempo do mapa','Map registered','Tiempo del mapa'),
              strings.mapAddedLabel(record.mapAddedAt ?? record.date)),
          ],
        )),
        actions: [
          TextButton(
            key: const Key('analysis-match-view-close'),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings('close').toUpperCase()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all=records.where((r)=>r.isComplete).toList();
    final byKd=all.where((r)=>_pos(r.kills)&&_pos(r.deaths)&&_pos(r.assists)).toList();
    final impacts=all.map((r)=>r.impact).where(_pos).map((v)=>v!.toDouble()).toList();
    final accuracies=all.map((r)=>r.accuracy).where((v)=>v!=null&&v.isFinite&&v>0).map((v)=>v!).toList();
    final results=all.where((r)=>_known(r.outcome)).toList();
    final wins=results.where((r)=>_win(r.outcome)).length;
    final kd=byKd.isEmpty?null:(byKd.fold<int>(0,(s,r)=>s+r.kills+r.assists)/(byKd.fold<int>(0,(s,r)=>s+r.deaths).clamp(1,1<<30)));
    final impact=impacts.isEmpty?null:impacts.reduce((a,b)=>a+b)/impacts.length;
    final accuracy=accuracies.isEmpty?null:accuracies.reduce((a,b)=>a+b)/accuracies.length;
    final winRate=results.isEmpty?null:wins/results.length*100;
    final perMatch=byKd.map((r)=>(r.kills+r.assists)/(r.deaths>0?r.deaths:1)).toList();
    double? consistency;
    if(perMatch.length>=3){
      final mean=perMatch.reduce((a,b)=>a+b)/perMatch.length;
      final variance=perMatch.map((v)=>(v-mean)*(v-mean)).reduce((a,b)=>a+b)/perMatch.length;
      final cv=mean>0?(variance<=0?0:_sqrt(variance)/mean*100):100;
      consistency=(100-cv*1.25).clamp(0,100).toDouble();
    }
    final components=<MapEntry<String,double>>[];
    if(kd!=null)components.add(MapEntry(_t('KD normal','Normal K/D','K/D normal'),(kd/2*100).clamp(0,100).toDouble()));
    if(impact!=null)components.add(MapEntry(_t('Impacto médio','Average impact','Impacto medio'),(impact/200*100).clamp(0,100).toDouble()));
    if(accuracy!=null)components.add(MapEntry(_t('Precisão média','Average accuracy','Precisión media'),accuracy.clamp(0,100).toDouble()));
    if(winRate!=null)components.add(MapEntry(_t('Taxa de vitórias','Win rate','Tasa de victorias'),winRate.clamp(0,100).toDouble()));
    if(consistency!=null)components.add(MapEntry(_t('Consistência','Consistency','Consistencia'),consistency));
    final index=components.isEmpty?null:components.map((e)=>e.value).reduce((a,b)=>a+b)/components.length;
    final kdRows=all.map((r)=>(r:r,v:(r.kills+r.assists)/(r.deaths>0?r.deaths:1))).toList()..sort((a,b)=>b.v.compareTo(a.v));
    final impactRows=all.where((r)=>_pos(r.impact)).toList()..sort((a,b)=>b.impact!.compareTo(a.impact!));
    final maps=CodmStatsCalculator.byMap(all);
    final recent=[...all]..sort((a,b)=>b.date.compareTo(a.date));
    final storedRecentMapOrder=<String>[];
    for(final record in records){
      final mapName=record.map.trim();
      if(mapName.isNotEmpty&&!RegExp(r'^(DESCONHECIDO|UNKNOWN|MAPA DESCONHECIDO|MAPA NÃO IDENTIFICADO|NÃO IDENTIFICADO|MAP NOT IDENTIFIED)$',caseSensitive:false).hasMatch(mapName)&&!storedRecentMapOrder.contains(mapName))storedRecentMapOrder.add(mapName);
    }
    final incompleteByMap=<String,List<MatchRecord>>{};
    for(final record in records.where((r)=>!r.isComplete)){
      final mapName=record.map.trim();
      if(mapName.isEmpty||RegExp(r'^(DESCONHECIDO|UNKNOWN|MAPA DESCONHECIDO|MAPA NÃO IDENTIFICADO|NÃO IDENTIFICADO|MAP NOT IDENTIFIED)$',caseSensitive:false).hasMatch(mapName))continue;
      incompleteByMap.putIfAbsent(mapName,()=>[]).add(record);
    }
    final performanceByMap={for(final item in maps)item.map:item};
    for(final mapName in incompleteByMap.keys)performanceByMap.putIfAbsent(mapName,()=>MapPerformance(map:mapName,matches:0,kills:0,deaths:0,assists:0,mapKd:0));
    final allMapPerformance=performanceByMap.values.toList()..sort((a,b){
      final ai=storedRecentMapOrder.indexOf(a.map),bi=storedRecentMapOrder.indexOf(b.map);
      if(ai<0&&bi<0)return a.map.toLowerCase().compareTo(b.map.toLowerCase());
      if(ai<0)return 1;if(bi<0)return -1;return ai.compareTo(bi);
    });
    final searchedMaps=allMapPerformance.where((m)=>m.map.toLowerCase().contains(_mapQuery.trim().toLowerCase())).toList();
    if(_mapSort=='kdHigh')searchedMaps.sort((a,b)=>b.mapKd.compareTo(a.mapKd));
    if(_mapSort=='kdLow')searchedMaps.sort((a,b)=>a.mapKd.compareTo(b.mapKd));
    if(_mapSort=='matches')searchedMaps.sort((a,b)=>b.matches.compareTo(a.matches));
    final mapPageCount=(searchedMaps.length/12).ceil();
    if(mapPageCount>0&&_mapPage>=mapPageCount)_mapPage=mapPageCount-1;
    final pagedMaps=_showAllMaps?searchedMaps.skip(_mapPage*12).take(12).toList():allMapPerformance.take(3).toList();
    final totalK=byKd.fold<int>(0,(s,r)=>s+r.kills), totalA=byKd.fold<int>(0,(s,r)=>s+r.assists), totalD=byKd.fold<int>(0,(s,r)=>s+r.deaths);
    final actions=totalK+totalA, killPct=actions==0?0.0:totalK/actions*100, assistPct=100.0-killPct;
    final contributionKd=actions/(totalD>0?totalD:1);
    final deathsPerAction=actions==0?0.0:totalD/actions;
    final interpretation=assistPct>=40
      ?_t('As assistências representam uma parcela alta das suas ações ofensivas. Observe se isso acompanha boas oportunidades de troca e apoio à equipe.','Assists make up a large share of your offensive actions. Consider whether this comes with good trade opportunities and team support.','Las asistencias representan una parte alta de tus acciones ofensivas. Observa si esto acompaña buenas oportunidades de intercambio y apoyo al equipo.')
      :assistPct>=25
        ?_t('Sua participação combina baixas diretas e assistências de forma relativamente equilibrada.','Your contribution combines direct kills and assists in a relatively balanced way.','Tu participación combina bajas directas y asistencias de forma relativamente equilibrada.')
        :_t('A maior parte das suas ações ofensivas vem de baixas diretas. Compare esse dado com o KD e o resultado das partidas para avaliar o impacto real.','Most offensive actions come from direct kills. Compare this with K/D and match results to assess the real impact.','La mayoría de tus acciones ofensivas proviene de bajas directas. Compara este dato con el K/D y los resultados para evaluar el impacto real.');

    return ListView(padding:const EdgeInsets.all(14),children:[
      _SectionTitle(strings('analysis')),const SizedBox(height:12),
      _group(const Key('analysis-overview'),_t('1. VISÃO GERAL','1. OVERVIEW','1. VISIÓN GENERAL'),_t('Resumo do desempenho e índice competitivo.','Performance summary and competitive index.','Resumen del rendimiento e índice competitivo.'),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(_t('ÍNDICE DE DESEMPENHO COMPETITIVO','COMPETITIVE PERFORMANCE INDEX','ÍNDICE DE RENDIMIENTO COMPETITIVO'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Indicador experimental de 0 a 100, calculado somente com métricas disponíveis no histórico.','Experimental 0–100 indicator, calculated only from metrics available in your history.','Indicador experimental de 0 a 100, calculado solo con métricas disponibles en el historial.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        _Panel(child:index==null
          ?Text(_t('Registre partidas com dados válidos para calcular o índice.','Record matches with valid data to calculate the index.','Registra partidas con datos válidos para calcular el índice.'),key:const Key('analysis-index-empty'),style:const TextStyle(color:CodmColors.muted))
          :Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              Column(children:[
                Text(_t('ÍNDICE EXPERIMENTAL','EXPERIMENTAL INDEX','ÍNDICE EXPERIMENTAL'),style:const TextStyle(color:CodmColors.muted,fontSize:9)),
                Text(_f(index,1),style:const TextStyle(color:CodmColors.accent,fontSize:34,fontWeight:FontWeight.w900)),
                Text(_t('DE 100','OUT OF 100','DE 100'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
              ]),
              const SizedBox(width:18),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(index>=75?_t('Desempenho forte','Strong performance','Rendimiento alto'):index>=55?_t('Desempenho intermediário','Intermediate performance','Rendimiento intermedio'):_t('Desempenho em desenvolvimento','Developing performance','Rendimiento en desarrollo'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
                Text(_t('Calculado com ${components.length} de 5 componentes possíveis.','Calculated from ${components.length} of 5 possible components.','Calculado con ${components.length} de 5 componentes posibles.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
                Text(_t('Amostra: ${all.length} partida(s) no histórico.','Sample: ${all.length} match(es) in history.','Muestra: ${all.length} partida(s) en el historial.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
              ])),
            ]),
            const SizedBox(height:10),
            ...components.map((c)=>_MetricLine(c.key,'${_f(c.value,1)} ${_t('pontos','points','puntos')}')),
            const SizedBox(height:8),
            Text(_t('Metodologia: média simples dos componentes disponíveis, com pesos iguais. KD é normalizado por referência de 2,00; Impacto por referência de 200; Precisão e taxa de vitórias usam escala de 0 a 100. Consistência exige pelo menos 3 KDs válidos: 100 − (coeficiente de variação × 1,25), limitada entre 0 e 100.','Method: simple average of available equally weighted components. K/D is normalized against 2.00; Impact against 200; Accuracy and win rate use a 0–100 scale. Consistency requires at least 3 valid K/D values: 100 − (coefficient of variation × 1.25), bounded from 0 to 100.','Método: promedio simple de componentes disponibles con el mismo peso. K/D se normaliza con referencia 2,00; Impacto con 200; Precisión y victorias usan escala de 0 a 100. La consistencia requiere al menos 3 K/D válidos: 100 − (coeficiente de variación × 1,25), limitada entre 0 y 100.'),style:const TextStyle(color:CodmColors.muted,fontSize:10,height:1.4)),
            Text(_t('Este índice é experimental, não é uma classificação oficial do CODM e não altera o KD normal. Componentes indisponíveis são excluídos.','This index is experimental, not an official CODM rating, and does not change normal K/D. Unavailable components are excluded.','Este índice es experimental, no es una clasificación oficial de CODM y no modifica el K/D normal. Se excluyen componentes no disponibles.'),style:const TextStyle(color:CodmColors.muted,fontSize:10,height:1.4)),
          ])),
      ]),initiallyExpanded:false),
      const SizedBox(height:10),
      _group(const Key('analysis-individual'),_t('2. DESEMPENHO INDIVIDUAL','2. INDIVIDUAL PERFORMANCE','2. RENDIMIENTO INDIVIDUAL'),_t('Participação no combate e partidas que merecem atenção.','Combat contribution and matches worth reviewing.','Participación en combate y partidas que merecen atención.'),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(_t('PARTICIPAÇÃO NO COMBATE','COMBAT CONTRIBUTION','PARTICIPACIÓN EN COMBATE'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Mostra como baixas e assistências compõem sua participação ofensiva e como as mortes se relacionam com essas ações.','Shows how kills and assists make up your offensive contribution and how deaths relate to those actions.','Muestra cómo bajas y asistencias componen tu participación ofensiva y cómo las muertes se relacionan con esas acciones.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        if(byKd.isEmpty)Text(_t('Não há partidas com baixas, mortes e assistências válidas.','No matches have valid kills, deaths and assists.','No hay partidas con bajas, muertes y asistencias válidas.'),style:const TextStyle(color:CodmColors.muted))
        else ...[
          Wrap(spacing:18,runSpacing:12,children:[
            _stat(_t('Partidas válidas','Valid matches','Partidas válidas'),byKd.length.toString()),
            _stat(_t('BAIXAS','KILLS','BAJAS'),'$totalK',_t('Média ${_f(totalK/byKd.length)}/jogo','Avg. ${_f(totalK/byKd.length)}/match','Prom. ${_f(totalK/byKd.length)}/partida')),
            _stat(_t('ASSISTÊNCIAS','ASSISTS','ASISTENCIAS'),'$totalA',_t('Média ${_f(totalA/byKd.length)}/jogo','Avg. ${_f(totalA/byKd.length)}/match','Prom. ${_f(totalA/byKd.length)}/partida')),
            _stat(_t('MORTES','DEATHS','MUERTES'),'$totalD',_t('Média ${_f(totalD/byKd.length)}/jogo','Avg. ${_f(totalD/byKd.length)}/match','Prom. ${_f(totalD/byKd.length)}/partida')),
            _stat(_t('KD de participação','Contribution K/D','K/D de participación'),CodmStatsCalculator.formatKd(contributionKd)),
          ]),
          const SizedBox(height:12),
          Text(_t('COMPOSIÇÃO DAS AÇÕES OFENSIVAS','OFFENSIVE ACTIONS BREAKDOWN','COMPOSICIÓN DE ACCIONES OFENSIVAS'),style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),
          const SizedBox(height:6),
          Row(children:[Expanded(flex:killPct.round().clamp(1,100).toInt(),child:Container(height:11,color:CodmColors.accent)),Expanded(flex:assistPct.round().clamp(1,100).toInt(),child:Container(height:11,color:const Color(0xFF4B9BD8)))]),
          Text('${killPct.round()}% ${_t('baixas','kills','bajas')} / ${assistPct.round()}% ${_t('assistências','assists','asistencias')}',style:const TextStyle(color:CodmColors.text,fontSize:11,fontWeight:FontWeight.w700)),
          const SizedBox(height:8),
          _stat(_t('Mortes por ação ofensiva','Deaths per offensive action','Muertes por acción ofensiva'),_f(deathsPerAction)),
          const SizedBox(height:8),
          Text(interpretation,style:const TextStyle(color:CodmColors.muted,fontSize:11,height:1.4)),
          Text(_t('KD de participação = (baixas + assistências) ÷ mortes. Métrica descritiva, não oficial do CODM. Usa os registros válidos disponíveis no histórico local.','Contribution K/D = (kills + assists) ÷ deaths. Descriptive, not an official CODM metric. Uses valid records in local history.','K/D de participación = (bajas + asistencias) ÷ muertes. Métrica descriptiva, no oficial de CODM. Usa registros válidos del historial local.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
        ],
        const SizedBox(height:16),
        Text(_t('PARTIDAS DE DESTAQUE E ALERTA','HIGHLIGHT AND ALERT MATCHES','PARTIDAS DESTACADAS Y DE ALERTA'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Encontra suas melhores e piores partidas registradas, separando KD e Impacto para não misturar indicadores diferentes.','Finds your best and worst recorded matches, keeping K/D and Impact separate.','Encuentra tus mejores y peores partidas registradas, separando K/D e Impacto.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        if(kdRows.isEmpty&&impactRows.isEmpty)Text(_t('Não há partidas com KD ou Impacto numérico suficiente para esta análise.','There are no matches with enough numeric K/D or Impact data.','No hay partidas con datos numéricos suficientes de K/D o Impacto.'),style:const TextStyle(color:CodmColors.muted))
        else GridView.count(key:const Key('analysis-highlights-grid'),crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:1.55,children:[
          _HudIntro(child:_highlight(_t('Maior KD','Highest K/D','K/D más alto'),kdRows.isEmpty?null:kdRows.first.r,kdRows.isEmpty?null:CodmStatsCalculator.formatKd(kdRows.first.v))),
          _HudIntro(child:_highlight(_t('Menor KD','Lowest K/D','K/D más bajo'),kdRows.isEmpty?null:kdRows.last.r,kdRows.isEmpty?null:CodmStatsCalculator.formatKd(kdRows.last.v))),
          _HudIntro(child:_highlight(_t('Maior Impacto','Highest Impact','Impacto más alto'),impactRows.isEmpty?null:impactRows.first,impactRows.isEmpty?null:impactRows.first.impact.toString())),
          _HudIntro(child:_highlight(_t('Menor Impacto','Lowest Impact','Impacto más bajo'),impactRows.isEmpty?null:impactRows.last,impactRows.isEmpty?null:impactRows.last.impact.toString())),
        ]),
        const SizedBox(height:8),
        Text(_t('Partidas válidas: ${all.length} registros lidos · KD calculável: ${byKd.length} · Impacto preenchido: ${impacts.length}. KD = (baixas + assistências) ÷ mortes.','Valid matches: ${all.length} records · Calculable K/D: ${byKd.length} · Impact entered: ${impacts.length}. K/D = (kills + assists) ÷ deaths.','Partidas válidas: ${all.length} registros · K/D calculable: ${byKd.length} · Impacto registrado: ${impacts.length}. K/D = (bajas + asistencias) ÷ muertes.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
        Text(_t('Empates podem resultar em mais de uma partida com o mesmo valor; a tela destaca uma delas. Menor KD ou Impacto não significa necessariamente pior atuação: considere mapa, modo, função e contexto.','Ties may produce multiple matches with the same value; one is highlighted. Lower K/D or Impact does not necessarily mean worse performance: consider map, mode, role and context.','Los empates pueden producir varias partidas con el mismo valor; se destaca una. Un K/D o Impacto menor no significa necesariamente peor rendimiento: considera mapa, modo, función y contexto.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
      ]),initiallyExpanded:false),
      const SizedBox(height:10),
      _group(const Key('analysis-maps'),strings('maps'),_t('Estatísticas consolidadas por mapa, sem separar por modo.','Consolidated statistics by map, regardless of mode.','Estadísticas consolidadas por mapa, sin separar por modo.'),allMapPerformance.isEmpty?Text(strings('noMapData'),style:const TextStyle(color:CodmColors.muted)):Column(children:[
        if(allMapPerformance.length>3)Align(alignment:Alignment.centerRight,child:TextButton(
          key:const Key('analysis-maps-toggle'),
          onPressed:()=>setState(() {_showAllMaps=!_showAllMaps;_mapPage=0;_mapQuery='';_mapSort='recent';}),
          child:Text(_showAllMaps?_t('VER MENOS','SHOW LESS','VER MENOS'):_t('VER TODOS','VIEW ALL','VER TODOS'),
            style:const TextStyle(color:CodmColors.accent,fontWeight:FontWeight.w900,fontSize:11,letterSpacing:.6)),
        )),
        if(_showAllMaps)Padding(
          padding:const EdgeInsets.only(bottom:10),
          child:Column(children:[
            TextField(
              key:const Key('analysis-map-search'),
              onChanged:(value)=>setState(() {_mapQuery=value;_mapPage=0;}),
              style:const TextStyle(color:CodmColors.text,fontSize:12),
              decoration:InputDecoration(
                hintText:_t('PESQUISAR MAPA','SEARCH MAP','BUSCAR MAPA'),
                prefixIcon:const Icon(Icons.search,color:CodmColors.muted,size:18),
                isDense:true,filled:true,fillColor:CodmColors.panel2,
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:BorderSide(color:CodmColors.line)),
                enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:BorderSide(color:CodmColors.line)),
              ),
            ),
            const SizedBox(height:8),
            DropdownButtonFormField<String>(
              key:const Key('analysis-map-sort'),
              initialValue:_mapSort,
              dropdownColor:CodmColors.panel2,
              decoration:InputDecoration(
                labelText:_t('ORDENAR MAPAS','SORT MAPS','ORDENAR MAPAS'),
                isDense:true,filled:true,fillColor:CodmColors.panel2,
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(10)),
              ),
              items:[
                DropdownMenuItem(value:'recent',child:Text(_t('MAIS RECENTES','MOST RECENT','MÁS RECIENTES'))),
                DropdownMenuItem(value:'kdHigh',child:Text(_t('MAIOR KD','HIGHEST K/D','MAYOR K/D'))),
                DropdownMenuItem(value:'kdLow',child:Text(_t('MENOR KD','LOWEST K/D','MENOR K/D'))),
                DropdownMenuItem(value:'matches',child:Text(_t('MAIS PARTIDAS','MOST MATCHES','MÁS PARTIDAS'))),
              ],
              onChanged:(value)=>setState(() {_mapSort=value??'recent';_mapPage=0;}),
            ),
            const SizedBox(height:7),
            Align(alignment:Alignment.centerLeft,child:Text(
              _t('${searchedMaps.length} mapas encontrados','${searchedMaps.length} maps found','${searchedMaps.length} mapas encontrados'),
              style:const TextStyle(color:CodmColors.muted,fontSize:10))),
          ]),
        ),
        LayoutBuilder(builder:(context,constraints){
          final mapCards=pagedMaps;
          return Column(
            key:const Key('analysis-maps-grid'),
            crossAxisAlignment:CrossAxisAlignment.stretch,
            children:List.generate(mapCards.length,(index){
              final m=mapCards[index];
              final incompleteCount=incompleteByMap[m.map]?.length??0;
              final complete=records.where((r)=>r.isComplete&&r.map==m.map).toList();
              final wins=complete.where((r)=>_win(r.outcome)).length;
              final losses=complete.where((r)=>_known(r.outcome)&&!_win(r.outcome)).length;
              final resultCount=wins+losses;
              final winRate=resultCount==0?0:(wins/resultCount*100).round();
              double avg(int Function(MatchRecord) f)=>complete.isEmpty?0:complete.fold<int>(0,(sum,r)=>sum+f(r))/complete.length;
              final expanded=_expandedAnalysisMap==m.map;
              final kdColor=m.matches<=0
                ?const Color(0xFF64748B)
                :m.mapKd<1.30?const Color(0xFFFF294F)
                :m.mapKd<1.60?const Color(0xFFFFD52A)
                :const Color(0xFF00EF83);
              return Padding(
                padding:EdgeInsets.only(bottom:index==mapCards.length-1?0:10),
                child:Column(
                  crossAxisAlignment:CrossAxisAlignment.stretch,
                  children:[
                    SizedBox(
                      height:90,
                      child:InkWell(
                        key:Key('analysis-map-card-${m.map}'),
                        onTap:()=>setState(()=>_expandedAnalysisMap=expanded?null:m.map),
                        child:_HudIntro(child:_MapCardNeonFrame(child:Stack(
                          fit:StackFit.expand,
                          children:[
                            FutureBuilder<Uint8List?>(
                              future:_MapArtwork.imageFor(m.map),
                              builder:(context,snapshot)=>snapshot.data==null
                                ?const ColoredBox(color:Color(0xFF071521),
                                    child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))
                                :Image.memory(snapshot.data!,fit:BoxFit.cover),
                            ),
                            const DecoratedBox(decoration:BoxDecoration(
                              gradient:LinearGradient(
                                begin:Alignment.topCenter,end:Alignment.bottomCenter,
                                colors:[Color(0x20020A12),Color(0xF5020A12)],
                                stops:[.12,1],
                              ),
                            )),
                            Positioned(
                              left:12,right:108,top:7,
                              child:Text(m.map.toUpperCase(),maxLines:1,
                                overflow:TextOverflow.ellipsis,
                                style:const TextStyle(color:Color(0xFFF7FBFF),
                                  fontWeight:FontWeight.w900,fontSize:14,letterSpacing:.2,
                                  shadows:[Shadow(color:Colors.black,blurRadius:3)])),
                            ),
                            Positioned(
                              left:12,right:108,bottom:6,
                              child:Row(children:[
                                SizedBox(width:25,height:16,child:Row(
                                  crossAxisAlignment:CrossAxisAlignment.end,
                                  children:[
                                    Container(width:4,height:6,color:const Color(0xFF00DFFF)),
                                    const SizedBox(width:3),
                                    Container(width:4,height:10,color:const Color(0xFF00DFFF)),
                                    const SizedBox(width:3),
                                    Container(width:4,height:14,color:const Color(0xFF00DFFF)),
                                  ],
                                )),
                                const SizedBox(width:5),
                                Text('KD ${CodmStatsCalculator.formatKd(m.mapKd)}',
                                  style:const TextStyle(color:Color(0xFFEAF8FF),
                                    fontSize:10,fontWeight:FontWeight.w900,
                                    shadows:[Shadow(color:Colors.black,blurRadius:3)])),
                                Container(width:1,height:11,
                                  margin:const EdgeInsets.symmetric(horizontal:6),
                                  color:const Color(0xFFB9D8E8).withValues(alpha:.75)),
                                Expanded(child:Text(
                                  '${m.matches} ${strings('matches')}${incompleteCount>0?' · $incompleteCount ${strings('incompleteMatches')}':''}',
                                  maxLines:1,overflow:TextOverflow.ellipsis,
                                  style:const TextStyle(color:Color(0xFFEAF8FF),
                                    fontSize:9,fontWeight:FontWeight.w800,
                                    shadows:[Shadow(color:Colors.black,blurRadius:3)]))),
                              ]),
                            ),
                            Positioned(right:57,top:0,bottom:0,
                              child:Center(child:_MapKdBars(map:m.map,color:kdColor))),
                            const Positioned(right:3,top:0,bottom:0,
                              child:SizedBox(width:30,child:Center(child:Text('»',
                                style:TextStyle(color:Color(0xFFF0FBFF),
                                  fontSize:29,height:1,fontWeight:FontWeight.w400))))),
                          ],
                        ))),
                      ),
                    ),
                    if(incompleteCount>0)Padding(
                      padding:const EdgeInsets.only(top:3),
                      child:Text('$incompleteCount ${strings('incompleteMatches')}',
                        key:Key('analysis-map-incomplete-${m.map}'),
                        style:const TextStyle(color:CodmColors.indicatorMedium,fontSize:8)),
                    ),
                    if(expanded)Container(
                      key:Key('analysis-map-details-${m.map}'),
                      width:double.infinity,margin:const EdgeInsets.only(top:5),
                      padding:const EdgeInsets.all(8),
                      decoration:BoxDecoration(color:CodmColors.panel2,
                        borderRadius:BorderRadius.circular(9),
                        border:Border.all(color:CodmColors.line)),
                      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Wrap(spacing:5,runSpacing:5,children:[
                          _MapDetailChip(label:strings('wins'),value:wins.toString(),color:CodmColors.good),
                          _MapDetailChip(label:strings('losses'),value:losses.toString(),color:CodmColors.loss),
                          _MapDetailChip(label:strings('winRate'),value:'$winRate%'),
                          _MapDetailChip(label:strings('totalKills'),value:avg((r)=>r.kills).toStringAsFixed(1)),
                          _MapDetailChip(label:strings('totalDeaths'),value:avg((r)=>r.deaths).toStringAsFixed(1)),
                          _MapDetailChip(label:strings('totalAssists'),value:avg((r)=>r.assists).toStringAsFixed(1)),
                        ]),
                        const SizedBox(height: 8),
                        Text('${strings('accumulatedKd')}: ${CodmStatsCalculator.formatKd(m.mapKd)}',
                          style:const TextStyle(color:CodmColors.accent,fontSize:10,fontWeight:FontWeight.w900)),
                        if(incompleteCount>0)Text('$incompleteCount partida(s) incompleta(s), fora dos cálculos.'),
                      ]),
                    ),
                  ],
                ),
              );
            }),
          );
        }),
        if(_showAllMaps&&searchedMaps.isNotEmpty)Padding(
          padding:const EdgeInsets.only(top:12),
          child:Row(children:[
            TextButton(
              key:const Key('analysis-maps-previous'),
              onPressed:_mapPage>0?()=>setState(()=>_mapPage--):null,
              child:Text(_t('ANTERIOR','PREVIOUS','ANTERIOR')),
            ),
            Expanded(child:Text(
              '${_mapPage*12+1}–${(_mapPage*12+pagedMaps.length)} ${_t('de','of','de')} ${searchedMaps.length}',
              textAlign:TextAlign.center,
              style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800))),
            TextButton(
              key:const Key('analysis-maps-next'),
              onPressed:(_mapPage+1)<mapPageCount?()=>setState(()=>_mapPage++):null,
              child:Text(_t('PRÓXIMA','NEXT','SIGUIENTE')),
            ),
          ]),
        ),
        if(_showAllMaps&&searchedMaps.isEmpty)Padding(
          padding:const EdgeInsets.all(12),
          child:Text(_t('Nenhum mapa encontrado.','No maps found.','No se encontraron mapas.'),style:const TextStyle(color:CodmColors.muted))),
      ])), 
      const SizedBox(height:10),
      _group(const Key('analysis-recent-matches'),_t('ÚLTIMAS PARTIDAS','RECENT MATCHES','ÚLTIMAS PARTIDAS'),_t('Registros completos mais recentes do histórico.','Most recent complete records in your history.','Registros completos más recientes del historial.'),recent.isEmpty?Text(strings('noRecentMatches'),style:const TextStyle(color:CodmColors.muted)):Column(children:recent.take(5).map((r)=>_AnalysisMatchCard(
        key:Key('analysis-card-${r.id}'),
        record:r, strings:strings, won:_win(r.outcome), keyPrefix:'analysis',
        onView:()=>_showRecentMatchDetails(context,r),
      )).toList())),
    ]);
  }

  Widget _group(Key key,String title,String desc,Widget child,{bool initiallyExpanded=true})=>_Panel(padding:EdgeInsets.zero,child:Material(color:Colors.transparent,child:ExpansionTile(key:key,initiallyExpanded:initiallyExpanded,tilePadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),childrenPadding:const EdgeInsets.fromLTRB(13,0,13,14),collapsedIconColor:CodmColors.muted,iconColor:CodmColors.accent,title:Text(title,style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900,fontSize:13)),subtitle:Text(desc,style:const TextStyle(color:CodmColors.muted,fontSize:10)),children:[child])));
  Widget _stat(String label,String value,[String? sub])=>SizedBox(width:140,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:CodmColors.muted,fontSize:10)),Text(value,style:const TextStyle(color:CodmColors.text,fontSize:19,fontWeight:FontWeight.w900)),if(sub!=null)Text(sub,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
  Widget _highlight(String title,MatchRecord? r,String? value)=>_Panel(padding:const EdgeInsets.all(9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),Text(value??'—',style:const TextStyle(color:CodmColors.accent,fontSize:20,fontWeight:FontWeight.w900)),Text(r?.map??_t('Sem dados válidos.','No valid data.','Sin datos válidos.'),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.text,fontSize:10,fontWeight:FontWeight.w800)),if(r!=null)Text('${r.date.day.toString().padLeft(2,'0')}/${r.date.month.toString().padLeft(2,'0')}/${r.date.year} · ${r.outcome}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
}

class _AnalysisMatchCard extends StatelessWidget {
  const _AnalysisMatchCard({super.key, required this.record, required this.strings,
    required this.won, this.onEdit, this.onDelete, this.onView,
    this.keyPrefix = 'analysis'});
  final MatchRecord record;
  final AppStrings strings;
  final bool won;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onView;
  final String keyPrefix;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  Widget _stat(IconData icon, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 11, color: const Color(0xFF58DFF8)),
      const SizedBox(width: 3),
      Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFFB8CAD5), fontSize: 9,
          height: 1.1))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final complete = record.isComplete;
    final accent = !complete ? CodmColors.medium
        : won ? const Color(0xFF00E96B) : const Color(0xFFFF3157);
    final resultLabel = !complete ? strings('incomplete').toUpperCase()
        : won ? strings('win').toUpperCase() : strings('loss').toUpperCase();
    final kd = CodmStatsCalculator.formatKd(
      (record.kills + record.assists) / (record.deaths > 0 ? record.deaths : 1));
    final thumb = _MapThumbnail(
      key: Key('${keyPrefix}-map-${record.id}'),
      map: record.map,
      width: 72,
      height: 82,
    );
    return _HudIntro(child: Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF031522),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent, width: 1.6),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .22),
            blurRadius: 9, spreadRadius: .4)],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          thumb,
          const SizedBox(width: 7),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resultLabel,
                style: TextStyle(color: accent, fontSize: 12,
                  fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('${record.map.toUpperCase()}  ·  ${strings.modeName(record.mode)}  ·  ${record.score}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFE5F4FB),
                  fontSize: 9, height: 1.15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Wrap(spacing: 7, runSpacing: 4, children: [
                _stat(Icons.analytics_outlined, 'K/D $kd'),
                _stat(Icons.gps_fixed, '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
                _stat(Icons.sports_martial_arts, 'B ${record.kills}'),
                _stat(Icons.close, 'M ${record.deaths}'),
                _stat(Icons.group_outlined, 'A ${record.assists}'),
              ]),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 3, children: [
                _stat(Icons.calendar_month, _date(record.date)),
                _stat(Icons.schedule, strings.mapAddedLabel(record.mapAddedAt ?? record.date)),
                _stat(Icons.adjust, '${strings('impact').toUpperCase()} ${record.impact ?? 0}'),
              ]),
            ],
          )),
          const SizedBox(width: 3),
          SizedBox(width: 54, child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onEdit != null) OutlinedButton(
                key: Key('${keyPrefix}-edit-${record.id}'),
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF55DFFF),
                  side: const BorderSide(color: Color(0xFF00CFFF), width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.edit_outlined, size: 12),
                  const SizedBox(height: 2),
                  Text(strings('edit').toUpperCase(),
                    style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.w900)),
                ]),
              ),
              if (onView != null) OutlinedButton(
                key: Key('${keyPrefix}-view-${record.id}'),
                onPressed: onView,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF55DFFF),
                  side: const BorderSide(color: Color(0xFF00CFFF), width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                child: const Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.visibility_outlined, size: 14),
                  SizedBox(height: 2),
                  Text('VER', style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w900)),
                ]),
              ),
              if (onDelete != null)
                IconButton(
                  key: Key('${keyPrefix}-delete-${record.id}'),
                  tooltip: strings('delete'),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.delete_outline, color: Color(0xFFFF3157), size: 19),
                  onPressed: onDelete,
                ),
            ],
          )),
        ]),
      ),
    ));
  }
}

double _sqrt(double value) {
  if(value<=0)return 0;
  var x=value, next=(x+1)/2;
  while((next-x).abs()>0.0000001){x=next;next=(x+value/x)/2;}
  return next;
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

  String _todayFileName() {
    final now = DateTime.now();
    final date = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return 'codm-stats-backup-$date.json';
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final backup = jsonEncode(widget.repository.createLegacyBackup());
      final bytes = Uint8List.fromList(utf8.encode(backup));
      final saved = await PublicFileSaver().save(
        bytes: bytes,
        fileName: _todayFileName(),
        mimeType: 'application/json',
        subDir: 'CODM STATS',
      );
      if (!mounted) return;
      if (saved?.isSuccess == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupExported'))),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupFailed'))),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.strings('backupFailed')}: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final bytes = result.files.single.bytes;
      if (bytes == null || bytes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupInvalid'))),
        );
        return;
      }
      final source = utf8.decode(bytes, allowMalformed: false);
      final decoded = jsonDecode(source);
      if (decoded is! Map || decoded['format'] != 'codm-stats-backup' ||
          decoded['schemaVersion'] != 1 || decoded['data'] is! Map) {
        throw const FormatException('Invalid backup envelope');
      }
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: CodmColors.panel,
          title: Text(widget.strings('backupRestore')),
          content: Text(widget.strings('backupConfirm'),
            style: const TextStyle(color: CodmColors.muted)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(widget.strings('backupCancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(widget.strings('backupRestore')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final restored = await widget.repository.restoreLegacyBackup(source);
      if (!mounted) return;
      if (restored) await widget.onRestored();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings(restored ? 'backupRestored' : 'backupInvalid'))),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings('backupInvalid'))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings('backupFailed'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
          Text(widget.strings('backupHint'),
            style: const TextStyle(color: CodmColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FilledButton(
              onPressed: _busy ? null : _exportBackup,
              child: Text(widget.strings('backupExport')),
            )),
            const SizedBox(width: 8),
            Expanded(child: FilledButton(
              onPressed: _busy ? null : _restoreBackup,
              child: Text(widget.strings('backupRestore')),
            )),
          ]),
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

  Widget _notice(BuildContext context, String titleKey, List<String> paragraphKeys) {
    final maxHeight = MediaQuery.sizeOf(context).height * .28;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: CodmColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF1B5269), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
          title: Text(strings(titleKey), style: const TextStyle(
            color: CodmColors.accent, fontSize: 13, fontWeight: FontWeight.w900)),
          iconColor: CodmColors.accent,
          collapsedIconColor: CodmColors.accent,
          children: [
            SizedBox(
              height: maxHeight.clamp(145.0, 280.0),
              child: Builder(builder: (context) {
                final scrollController = ScrollController();
                return Scrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.only(right: 8),
                    children: paragraphKeys.map((key) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _aboutRichText(strings(key)),
                    )).toList(),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aboutRichText(String value) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'<b>(.*?)</b>', dotAll: true, caseSensitive: false);
    var cursor = 0;
    for (final match in pattern.allMatches(value)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: value.substring(cursor, match.start)));
      }
      spans.add(TextSpan(text: match.group(1), style: const TextStyle(
        color: CodmColors.text, fontWeight: FontWeight.w900)));
      cursor = match.end;
    }
    if (cursor < value.length) spans.add(TextSpan(text: value.substring(cursor)));
    return Text.rich(TextSpan(children: spans), style: const TextStyle(
      color: CodmColors.muted, fontSize: 12, height: 1.5));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      _SectionTitle(strings('about')),
      const SizedBox(height: 12),
      _notice(context, 'legalTitle', ['legalP1', 'legalP2', 'legalP3', 'legalP4']),
      _notice(context, 'privacyTitle', ['privacyP1', 'privacyP2']),
      _notice(context, 'connectionTitle', ['connectionP1', 'connectionP2']),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(
    color: CodmColors.text, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: .8));
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14), this.radius = 14});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: padding,
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line.withValues(alpha:.65)),
      borderRadius: BorderRadius.circular(radius)),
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
    this.numeric = false, this.hint, this.fieldVerticalPadding = 12});
  final TextEditingController controller;
  final String label;
  final bool numeric;
  final String? hint;
  final double fieldVerticalPadding;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _FieldLabel(label),
      TextField(controller: controller,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal:true) : TextInputType.text,
        decoration: InputDecoration(hintText: hint, isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: fieldVerticalPadding))),
    ]);
}

Color _indicatorColor(IndicatorLevel level) => switch (level) {
  IndicatorLevel.bad => CodmColors.indicatorBad,
  IndicatorLevel.medium => CodmColors.indicatorMedium,
  IndicatorLevel.good => CodmColors.indicatorGood,
  IndicatorLevel.noData => CodmColors.noData,
};


class _MetricLine extends StatelessWidget {
  const _MetricLine(this.label, this.value);
  final String label; final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: CodmColors.muted, fontSize: 11),
        softWrap: true)),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.end,
        style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800))),
    ]));
}
,
            caseSensitive: false).hasMatch(m.outcome.trim()),
          onEdit: () => _editHistoryMatch(m),
          onDelete: () => _deleteHistoryMatch(m),
          keyPrefix: 'history',
        )),
    ]);
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.strings, required this.name, required this.records, required this.animationVersion, required this.onNameChanged, required this.avatarId, required this.onAvatarChanged, required this.language, required this.onLanguageChanged, required this.kdGoal, required this.onKdGoalChanged, required this.onEditMatch, required this.onDeleteMatch});
  final AppStrings strings; final String name; final List<MatchRecord> records;
  final int animationVersion;
  final ValueChanged<String> onNameChanged; final int avatarId; final ValueChanged<int> onAvatarChanged;
  final String language; final ValueChanged<String> onLanguageChanged;
  final double kdGoal; final ValueChanged<double> onKdGoalChanged;
  final Future<void> Function(MatchRecord) onEditMatch;
  final Future<void> Function(String) onDeleteMatch;

  @override
  Widget build(BuildContext context) {
    final valid = records.where((r) => r.isComplete).toList();
    final kills = valid.fold<int>(0, (v, r) => v + r.kills);
    final deaths = valid.fold<int>(0, (v, r) => v + r.deaths);
    final assists = valid.fold<int>(0, (v, r) => v + r.assists);
    final wins = valid.where((r) => const ['WIN', 'VITÓRIA', 'VICTORIA', 'VICTORY']
        .contains(r.outcome.trim().toUpperCase())).length;
    final losses = valid.length - wins;
    final roundedRate = CodmStatsCalculator.roundedWinRate(wins: wins, total: valid.length);
    final kd = CodmStatsCalculator.normalKd(kills: kills, assists: assists, deaths: deaths);
    // O HTML inclui todo Impacto finito positivo, sem teto artificial de 200.
    final impacts = valid.where((r) => r.impact != null && r.impact!.isFinite && r.impact! > 0)
        .map((r) => r.impact!).toList();
    final impactAvg = CodmStatsCalculator.averageImpact(valid.map((r) => r.impact));
    final impactKd = CodmStatsCalculator.impactKd(impactAvg);
    // O HTML inclui toda Precisão finita não negativa, sem teto adicional de 100.
    final accuracy = CodmStatsCalculator.averageAccuracy(valid.map((r) => r.accuracy));
    final kdColor = _indicatorColor(CodmStatsCalculator.kdLevel(kd));
    final impactColor = impacts.isEmpty ? CodmColors.ringTrack
        : _indicatorColor(CodmStatsCalculator.impactLevel(impactAvg));
    final winRateColor = roundedRate < 50
        ? CodmColors.indicatorBad
        : roundedRate < 60
            ? CodmColors.indicatorMedium
            : CodmColors.indicatorGood;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Nunca reduzir a escala do Perfil para fazê-lo caber.
        // O conteúdo mantém dimensões nativas e rola naturalmente quando necessário.
        return SingleChildScrollView(
          key: const Key('profile-scroll'),
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
      _ProfileHero(name: name, avatarId: avatarId, strings: strings,
        onNameChanged: onNameChanged, onAvatarChanged: onAvatarChanged),
      const SizedBox(height: 6),
      _Panel(padding: const EdgeInsets.all(8), radius: 16, child: Column(children: [
          Row(key: const Key('profile-rings-row'), mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-kd'),
                  value: ((kd ?? 0) / 3).clamp(0.0, 1.0), label: strings('kd'),
                  display: CodmStatsCalculator.formatKd(kd ?? 0), color: kdColor),
              const SizedBox(width: 18),
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-impact'),
                  value: (impactKd / 3).clamp(0.0, 1.0), label: strings('impactKd'),
                  display: CodmStatsCalculator.formatKd(impactKd), color: impactColor),
              const SizedBox(width: 12),
              _ProfileRing(animationVersion: animationVersion,
                  circleKey: const Key('profile-ring-win-rate'),
                  value: (roundedRate / 100).clamp(0.0, 1.0),
                  label: strings('winRate'),
                  display: '$roundedRate%', color: winRateColor),
            ]),
          const SizedBox(height: 7),
          Row(key: const Key('profile-main-metrics-row'), children: [
            Expanded(child: _ProfileNumber(value: wins.toString(), label: strings('wins'), color: CodmColors.good, led: true)),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: losses.toString(), label: strings('losses'), color: CodmColors.loss, led: true)),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: kills.toString(), label: strings('totalKills'))),
            const SizedBox(width: 5),
            Expanded(child: _ProfileNumber(value: deaths.toString(), label: strings('totalDeaths'))),
          ]),
          const SizedBox(height: 7),
          Row(key: const Key('profile-secondary-metrics'), children: [
            Expanded(child: _ProfileMini(value: valid.length.toString(), label: strings('matches'))),
            const SizedBox(width: 6),
            Expanded(child: _ProfileMini(value: assists.toString(), label: 'ASSISTS')),
            const SizedBox(width: 6),
            Expanded(child: // O símbolo % pertence somente ao valor; o rótulo permanece PRECISÃO.
            _ProfileMini(value: '$accuracy%', label: 'PRECISÃO')),
          ]),
          const SizedBox(height: 7),
          Material(color: Colors.transparent, child: ExpansionTile(
        dense: true,
        visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
        tilePadding: const EdgeInsets.symmetric(horizontal: 9),
        childrenPadding: const EdgeInsets.fromLTRB(9, 2, 9, 8),
        iconColor: CodmColors.accent,
        collapsedIconColor: CodmColors.accent,
        backgroundColor: const Color(0xFF081A28),
        collapsedBackgroundColor: const Color(0xFF081A28),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFF1B5269), width: 1),
          borderRadius: BorderRadius.circular(11),
        ),
        collapsedShape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFF1B5269), width: 1),
          borderRadius: BorderRadius.circular(11),
        ),
        trailing: Container(
          key: const Key('profile-indicator-chevron'),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF071A28),
            border: Border.all(color: const Color(0xFF22D8FF), width: 1.2),
            boxShadow: const [
              BoxShadow(color: Color(0x4439D9FF), blurRadius: 4, spreadRadius: .2),
            ],
          ),
          child: const Icon(Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF39D9FF), size: 14),
        ),
        title: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const _InfoOrbitPulse(key: Key('profile-indicator-info-animation'), size: 18),
          const SizedBox(width: 6),
          Flexible(child: Text(strings('understandIndicators'), textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900,
                letterSpacing: .35, color: Colors.white))),
        ]),
        children: [
          _IndicatorHelp(title: strings('kd'), description: strings('normalKdHelp'),
              ranges: [
                ('0.00–1.39', CodmColors.indicatorBad),
                ('1.40–1.59', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.60 OR HIGHER' : strings.language == 'es' ? '1.60 O MÁS' : '1.60 OU MAIS', CodmColors.indicatorGood),
              ]),
          _IndicatorHelp(title: strings('impactKd'), description: strings('impactKdHelp'),
              ranges: [
                ('0.00–1.39', CodmColors.indicatorBad),
                ('1.40–1.59', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.60 OR HIGHER' : strings.language == 'es' ? '1.60 O MÁS' : '1.60 OU MAIS', CodmColors.indicatorGood),
              ]),
          _IndicatorHelp(title: strings('wins'), description: strings('winRateHelp'), ranges: const []),
        ],
      )),
      ])),
      const SizedBox(height: 8),
      // A Fase Competitiva é o último elemento do Perfil.
      // Mapas e últimas partidas permanecem nas respectivas áreas da Análise. 
      _CompetitivePanel(strings: strings, records: valid, kdGoal: kdGoal,
          animationVersion: animationVersion, onGoalChanged: onKdGoalChanged),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompetitivePanel extends StatelessWidget {
  const _CompetitivePanel({required this.strings, required this.records,
    required this.kdGoal, required this.animationVersion, required this.onGoalChanged});
  final AppStrings strings;
  final List<MatchRecord> records;
  final int animationVersion;
  final double kdGoal;
  final ValueChanged<double> onGoalChanged;

  double _kd(List<MatchRecord> list) {
    final k = list.fold<int>(0, (s, r) => s + r.kills);
    final a = list.fold<int>(0, (s, r) => s + r.assists);
    final d = list.fold<int>(0, (s, r) => s + r.deaths);
    return (k + a) / (d > 0 ? d : 1);
  }
  bool _won(MatchRecord r) => RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b',
      caseSensitive: false).hasMatch(r.outcome);
  bool _lost(MatchRecord r) => RegExp(r'DERROTA|DEFEAT|\bLOSS\b',
      caseSensitive: false).hasMatch(r.outcome);


  Future<void> _showPremiumInfo(BuildContext context) async {
    await showGeneralDialog<void>(
      context: context,
      barrierLabel: strings('premiumInfoTitle'),
      barrierDismissible: true,
      barrierColor: const Color(0xD9000710),
      transitionDuration: const Duration(milliseconds: 190),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final screen = MediaQuery.sizeOf(dialogContext);
        return Material(
          type: MaterialType.transparency,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 520,
                  maxHeight: screen.height - MediaQuery.paddingOf(dialogContext).vertical - 40,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF38DFFF), Color(0xFF174B72), Color(0xFF7652A8)],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x5539D9FF), blurRadius: 22, spreadRadius: 1),
                    ],
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xF9061422),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                                  const Text('🏆', style: TextStyle(fontSize: 35)),
                                  const SizedBox(width: 16),
                                  Expanded(child: Text(strings('premiumInfoTitle'),
                                    style: const TextStyle(color: Color(0xFFEAF8FF),
                                      fontSize: 20, fontWeight: FontWeight.w900, height: 1.3))),
                                ]),
                                const SizedBox(height: 22),
                                Text(strings('premiumInfoDescription').toUpperCase(),
                                  style: const TextStyle(color: Color(0xFFB7C9D8),
                                    fontSize: 15, height: 1.55, letterSpacing: .25)),
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: const Color(0xFF36D8F8), width: 1.2),
                                    color: const Color(0xFF0D2638),
                                  ),
                                  child: Text(strings('premiumInfoStatus').toUpperCase(),
                                    style: const TextStyle(color: Color(0xFF72E7FF),
                                      fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .25)),
                                ),
                                const SizedBox(height: 20),
                                for (final key in const ['premiumInfoFeature1','premiumInfoFeature2','premiumInfoFeature3'])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 1),
                                        child: Text('•', style: TextStyle(color: Color(0xFF39D9FF),
                                          fontSize: 20, fontWeight: FontWeight.w900)),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(strings(key).toUpperCase(),
                                        style: const TextStyle(color: Color(0xFFE6F1F8),
                                          fontSize: 14, height: 1.55))),
                                    ]),
                                  ),
                                const SizedBox(height: 6),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF101A31),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFF65569C), width: 1.2),
                                  ),
                                  child: Text(strings('premiumInfoNote').toUpperCase(),
                                    style: const TextStyle(color: Color(0xFFD2E1F5),
                                      fontSize: 14, height: 1.55)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF08B8E8), Color(0xFF168CFF)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(color: Color(0x8839D9FF), blurRadius: 16, spreadRadius: 1),
                              ],
                            ),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: const Color(0xFF03111D),
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(strings('premiumInfoClose').toUpperCase(),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
    );
  }

  Future<void> _editGoal(BuildContext context) async {
    final controller = TextEditingController(text: CodmStatsCalculator.formatKd(kdGoal));
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: CodmColors.panel, title: Text(strings('editKdGoal')),
      content: TextField(controller: controller, autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(hintText: '1.50')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(strings('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: Text(strings('save'))),
      ],
    ));
    controller.dispose();
    if (raw == null) return;
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (value != null && value.isFinite && value >= .1 && value <= 20) onGoalChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width <= 600;
    // O resumo competitivo sempre usa as cinco partidas mais recentes pela data,
    // sem depender da ordem em que vieram do armazenamento ou do backup.
    final orderedRecords = records.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = orderedRecords.take(5).toList(growable: false);
    final previous = orderedRecords.skip(5).take(5).toList(growable: false);
    final recentKd = _kd(recent);
    final previousKd = _kd(previous);
    final delta = recentKd - previousKd;
    final currentType = orderedRecords.isEmpty ? '' :
        _won(orderedRecords.first) ? 'win' :
        _lost(orderedRecords.first) ? 'loss' : '';
    var currentStreak = 0;
    if (currentType.isNotEmpty) {
      for (final record in orderedRecords) {
        final result = _won(record) ? 'win' : _lost(record) ? 'loss' : '';
        if (result != currentType) break;
        currentStreak++;
      }
    }
    var bestWin = 0;
    var runWin = 0;
    for (final record in orderedRecords.reversed) {
      if (_won(record)) {
        runWin++;
        if (runWin > bestWin) bestWin = runWin;
      } else {
        runWin = 0;
      }
    }
    final overall = _kd(records);
    final progress = records.isEmpty ? 0 : ((overall / kdGoal) * 100).round().clamp(0, 100);
    final hasComparison = recent.isNotEmpty && previous.length >= 3;
    final hasTrend = recent.length >= 3 && previous.length >= 3;
    final trend = !hasTrend ? '—' :
        delta > .05 ? strings('upTrend') :
        delta < -.05 ? strings('downTrend') : strings('stableTrend');
    final trendColor = delta > .05 ? CodmColors.accent :
        delta < -.05 ? CodmColors.loss : CodmColors.muted;
    final goalComplete = records.isNotEmpty && overall >= kdGoal;
    final goalNote = records.isEmpty ? strings('goalEmpty') :
        goalComplete ? strings('goalAchieved') :
        '${strings('goalGap')} ${CodmStatsCalculator.formatKd(kdGoal - overall)} ${strings('goalReachedSuffix')}';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 8 : 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF10283B), Color(0xFF091927), Color(0xFF030A11)],
        ),
        border: Border.all(color: const Color(0xB800BCE9)),
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
        boxShadow: const [BoxShadow(color: Color(0x1600DFFF), blurRadius: 16)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _TrophyPulse(size: compact ? 17 : 22),
        SizedBox(width: compact ? 6 : 10),
        Expanded(child: Text(strings('premiumTitle'),
            style: TextStyle(fontSize: compact ? 13 : 15, fontWeight: FontWeight.w900,
                letterSpacing: .55, color: CodmColors.text))),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('competitive-info-button'),
            onTap: () => _showPremiumInfo(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: compact ? 5 : 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF071A28),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF28758B), width: 1.5),
              ),
              child: Text('INFO', style: TextStyle(
                color: const Color(0xFFE6F5FC),
                fontSize: compact ? 8 : 10,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              )),
            ),
          ),
        ),
      ]),
      SizedBox(height: compact ? 6 : 13),
      Column(key: const Key('competitive-top-row'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(key: const Key('competitive-last-five'),
            padding: EdgeInsets.all(compact ? 8 : 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [CodmColors.panel2, CodmColors.panel, CodmColors.panel2]),
              borderRadius: BorderRadius.circular(compact ? 13 : 20),
              border: Border.all(color: CodmColors.accent, width: compact ? 1.15 : 1.6),
              boxShadow: [
                BoxShadow(color: CodmColors.accent.withValues(alpha: .12),
                  blurRadius: compact ? 12 : 20, spreadRadius: .35),
                const BoxShadow(color: Color(0xAA000000), blurRadius: 12,
                  offset: Offset(0, 5)),
              ]),
            child: Stack(children: [
              Positioned(left: compact ? 34 : 46, right: compact ? 34 : 46, top: 0,
                child: Container(height: 1.4,
                  decoration: const BoxDecoration(gradient: LinearGradient(colors: [
                    Color(0x0000DFFF), CodmColors.accent, Color(0x0000DFFF)])))),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: compact ? 28 : 38, height: compact ? 28 : 38,
                    decoration: BoxDecoration(
                      color: CodmColors.panel,
                      borderRadius: BorderRadius.circular(compact ? 7 : 10),
                      border: Border.all(color: CodmColors.accent.withValues(alpha: .82)),
                      boxShadow: [BoxShadow(color: CodmColors.accent.withValues(alpha: .2),
                        blurRadius: 9)]),
                    child: Icon(Icons.bar_chart_rounded,
                      color: CodmColors.accent, size: compact ? 20 : 27)),
                  SizedBox(width: compact ? 8 : 12),
                  Expanded(child: Text(strings('lastFive').toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: CodmColors.text,
                      fontSize: 17, letterSpacing: .8, fontWeight: FontWeight.w900).copyWith(
                        fontSize: compact ? 11 : 17, letterSpacing: compact ? .35 : .8))),

                ]),
                SizedBox(height: compact ? 9 : 14),
                Row(children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(child: Padding(
                      padding: EdgeInsets.only(
                        right: i == 4 ? 0 : (compact ? 4 : 8)),
                      child: _RecentResult(
                        key: ValueKey('competitive-result-$i'),
                        record: i < recent.length ? recent[i] : null,
                        won: i < recent.length && _won(recent[i]),
                        lost: i < recent.length && _lost(recent[i]),
                        strings: strings,
                        compact: compact,
                      ),
                    )),
                ]),
              ]),
            ]),
          ),
          SizedBox(height: compact ? 6 : 8),
          Container(key: const Key('competitive-recent-kd'),
            padding: EdgeInsets.all(compact ? 7 : 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [
                Color(0xFF10283B), Color(0xFF091927)]),
              borderRadius: BorderRadius.circular(compact ? 10 : 16),
              border: Border.all(color: const Color(0xB315506A))),
            child: Row(children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PremiumLabel(strings('recentKd'), compact: compact),
                  SizedBox(height: compact ? 4 : 7),
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 7, children: [
                    Text(recent.isEmpty ? '—' : CodmStatsCalculator.formatKd(recentKd),
                      style: TextStyle(fontSize: compact ? 18 : 23,
                        height: 1.05, fontWeight: FontWeight.w900,
                        color: CodmColors.text)),
                    if (hasComparison)
                      Text('${delta > 0 ? '+' : ''}${CodmStatsCalculator.formatKd(delta.abs())}',
                        style: TextStyle(fontSize: compact ? 9 : 11,
                          fontWeight: FontWeight.w800, color: trendColor)),
                  ]),
                ],
              )),
              const SizedBox(width: 8),
              Expanded(child: Text(
                recent.isEmpty ? strings('noMatches')
                  : '${recent.length}${strings('recentAvailable')}',
                textAlign: TextAlign.end,
                style: TextStyle(color: CodmColors.muted,
                  fontSize: compact ? 8 : 10, height: 1.35))),
            ]),
          ),
        ]),
      SizedBox(height: compact ? 5 : 9),
      Row(key: const Key('competitive-stats-grid'), children: [
        Expanded(child: _PremiumMetric(strings('currentStreak'),
            currentStreak > 0 ? '$currentStreak' : '—',
            currentStreak > 0 ? currentType == 'win' ? strings('winStreak') : strings('lossStreak')
                : strings('noStreak'), compact: compact)),
        SizedBox(width: compact ? 5 : 8),
        Expanded(child: _PremiumMetric(strings('bestStreak'), bestWin > 0 ? '$bestWin' : '—',
            bestWin > 0 ? strings('bestWinStreak') : strings('noBestWinStreak'), compact: compact)),
        SizedBox(width: compact ? 5 : 8),
        Expanded(child: _PremiumMetric(strings('trend'), trend,
            hasTrend ? '${delta > 0 ? '+' : ''}${CodmStatsCalculator.formatKd(delta.abs())} ${strings('deltaComparison')}'
                : strings('recordMore'), valueColor: trendColor, compact: compact)),
      ]),
      SizedBox(height: compact ? 5 : 10),
      Container(key: const Key('competitive-goal-card'),
        padding: EdgeInsets.all(compact ? 7 : 13),
        decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(compact ? 12 : 19),
            border: Border.all(color: const Color(0xC700DFFF)),
            gradient: const LinearGradient(colors: [Color(0xFF0B2030), Color(0xFF071522)])),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Row(children: [
              const Text('🎯', style: TextStyle(fontSize: 15)), const SizedBox(width: 7),
              Expanded(child: Text(strings('competitiveGoal'), style: TextStyle(
                  color: CodmColors.accent, fontWeight: FontWeight.w900, fontSize: compact ? 10 : 13, letterSpacing: .2))),
            ])),
            TextButton(onPressed: () => _editGoal(context),
              style: TextButton.styleFrom(minimumSize: Size.zero,
                padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 12, vertical: compact ? 4 : 7),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999),
                    side: const BorderSide(color: CodmColors.line))),
              child: Text(strings('editGoal').toUpperCase(), style: TextStyle(
                  fontSize: compact ? 8 : 10, fontWeight: FontWeight.w800, color: CodmColors.text))),
          ]),
          SizedBox(height: compact ? 4 : 10),
          RichText(text: TextSpan(style: TextStyle(color: CodmColors.text,
              fontSize: compact ? 11 : 14, fontWeight: FontWeight.w700),
            children: [TextSpan(text: strings('goalPrefix')), TextSpan(text: CodmStatsCalculator.formatKd(kdGoal))])),
          SizedBox(height: compact ? 4 : 12),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Row(children: [
              Expanded(child: _GoalValue(strings('currentKd'), CodmStatsCalculator.formatKd(overall),
                  valueColor: const Color(0xFFFFB4BB), compact: compact)),
              SizedBox(width: compact ? 5 : 10),
              Expanded(child: _GoalValue(strings('target'), CodmStatsCalculator.formatKd(kdGoal), showDivider: false, compact: compact)),
            ])),
            SizedBox(width: compact ? 6 : 12),
            _GoalProgressRing(key: ValueKey('goal-ring-$animationVersion'), progress: progress / 100, label: '$progress%', complete: goalComplete),
          ]),
          SizedBox(height: compact ? 5 : 12),
          ClipRRect(borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(minHeight: compact ? 5 : 8, value: progress / 100,
              backgroundColor: CodmColors.line,
              valueColor: const AlwaysStoppedAnimation(CodmColors.accent))),
          SizedBox(height: compact ? 4 : 10),
          Text(goalNote, style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 11, height: 1.25)),
        ]),
      ),
      SizedBox(height: compact ? 4 : 10),
      Text(strings('premiumFootnote'), style: TextStyle(
          color: CodmColors.muted, fontSize: compact ? 10 : 10, height: compact ? 1.2 : 1.45)),
    ]));
  }
}

class _PremiumLabel extends StatelessWidget {
  const _PremiumLabel(this.value, {this.compact = false});
  final String value;
  final bool compact;
  @override
  Widget build(BuildContext context) => Text(value.toUpperCase(),
      style: TextStyle(fontSize: compact ? 8 : 10, letterSpacing: compact ? .2 : .65,
          color: CodmColors.muted, height: compact ? 1.2 : 1.35));
}

class _GoalValue extends StatelessWidget {
  const _GoalValue(this.label, this.value, {this.valueColor, this.showDivider = true, this.compact = false});
  final String label, value;
  final Color? valueColor;
  final bool showDivider, compact;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.only(right: compact ? 4 : 8),
    decoration: BoxDecoration(border: Border(
      right: BorderSide(color: showDivider ? CodmColors.line : Colors.transparent, width: .6))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(color: CodmColors.muted,
          fontSize: compact ? 8 : 10, fontWeight: FontWeight.w700)),
      SizedBox(height: compact ? 2 : 4),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: valueColor ?? CodmColors.text,
              fontSize: compact ? 16 : 24, height: 1.1, fontWeight: FontWeight.w900)),
    ]),
  );
}


class _GoalProgressRing extends StatelessWidget {
  const _GoalProgressRing({super.key, required this.progress, required this.label, required this.complete});
  final double progress;
  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 50.0 : 56.0;
    return SizedBox(
      width: diameter,
      height: diameter,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => CustomPaint(
          key: const Key('goal-ring-completion-led'),
          foregroundPainter: complete ? const _GoalRingLedPainter() : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(child: CircularProgressIndicator(
                key: const Key('goal-ring-track'),
                value: 1,
                strokeWidth: 5.6,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation(CodmColors.goalTrack),
              )),
              SizedBox.expand(child: CircularProgressIndicator(
                key: const Key('goal-ring-progress'),
                value: value,
                strokeWidth: 5.6,
                strokeCap: StrokeCap.round,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation(CodmColors.accent),
              )),
              Text(label, style: TextStyle(
                color: const Color(0xFFFFFFFF),
                fontSize: diameter <= 50 ? 12 : 13,
                fontWeight: FontWeight.w900,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalRingLedPainter extends CustomPainter {
  const _GoalRingLedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // O LED acompanha somente a circunferência externa; o centro permanece limpo.
    final radius = size.shortestSide / 2 - 1.5;
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = const Color(0xFF00E5FF).withValues(alpha: 1.0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 7.0);
    canvas.drawCircle(center, radius, glow);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..color = const Color(0xFFD6FCFF).withValues(alpha: 1.0);
    canvas.drawCircle(center, radius, edge);
  }

  @override
  bool shouldRepaint(covariant _GoalRingLedPainter oldDelegate) => false;
}

class _PremiumMetric extends StatelessWidget {
  const _PremiumMetric(this.label, this.value, this.detail, {this.valueColor, this.compact = false});
  final String label, value, detail; final Color? valueColor; final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: compact ? 0 : 91),
    padding: EdgeInsets.symmetric(vertical: compact ? 6 : 10, horizontal: compact ? 5 : 8),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF10283B), Color(0xFF091927)]),
      borderRadius: BorderRadius.circular(compact ? 10 : 16),
      border: Border.all(color: const Color(0xB315506A))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 10, letterSpacing: .45,
          height: 1.2, fontWeight: FontWeight.w700)),
      SizedBox(height: compact ? 4 : 8),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: valueColor ?? CodmColors.text, fontSize: compact ? 16 : 19,
          height: 1.2, fontWeight: FontWeight.w900)),
      SizedBox(height: compact ? 3 : 5),
      Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.muted, fontSize: compact ? 8 : 10, height: 1.2)),
    ]),
  );
}

class _MapCardNeonFrame extends StatefulWidget {
  const _MapCardNeonFrame({required this.child});
  final Widget child;
  @override
  State<_MapCardNeonFrame> createState() => _MapCardNeonFrameState();
}
class _MapCardNeonFrameState extends State<_MapCardNeonFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3200));
  @override
  void initState() { super.initState(); if (!kDebugMode) _pulse.repeat(reverse: true); }
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final cyan = Color.lerp(const Color(0xFF087DA5), const Color(0xFF27EAFF), phase)!;
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF071521),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cyan, width: 2),
          boxShadow: [BoxShadow(
            color: const Color(0xFF00CFFF).withValues(alpha: .18 + phase * .34),
            blurRadius: 6 + phase * 5, spreadRadius: .2,
          )],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
      );
    },
    child: widget.child,
  );
}
class _MapKdBars extends StatefulWidget {
  const _MapKdBars({required this.map, required this.color});
  final String map;
  final Color color;
  @override
  State<_MapKdBars> createState() => _MapKdBarsState();
}
class _MapKdBarsState extends State<_MapKdBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1800));
  @override
  void initState() { super.initState(); if (!kDebugMode) _pulse.repeat(reverse: true); }
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final border = Color.lerp(widget.color, Colors.white, .48)!;
      return Transform(
        key: Key('analysis-map-kd-bars-${widget.map}'),
        transform: Matrix4.skewX(-.466),
        child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) =>
          Padding(
            padding: EdgeInsets.only(right: index == 4 ? 0 : 4),
            child: Container(
              key: Key('analysis-map-kd-bar-${widget.map}-$index'),
              width: 8, height: 22,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: .86 + phase * .14),
                border: Border.all(color: border),
                boxShadow: [BoxShadow(
                  color: widget.color.withValues(alpha: .42 + phase * .36),
                  blurRadius: 5 + phase * 5,
                )],
              ),
            ),
          )),
        ),
      );
    },
  );
}

class _MapBarNeonGlow extends StatefulWidget {
  const _MapBarNeonGlow({required this.map, required this.index, required this.height});
  final String map;
  final int index;
  final double height;

  @override
  State<_MapBarNeonGlow> createState() => _MapBarNeonGlowState();
}

class _MapBarNeonGlowState extends State<_MapBarNeonGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      Future<void>.delayed(Duration(milliseconds: widget.index * 150), () {
        if (mounted) _pulse.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      return Container(
        key: Key('analysis-map-bar-glow-${widget.map}-${widget.index}'),
        height: widget.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFF65F5FF), const Color(0xFFB9FAFF), phase)!,
              Color.lerp(const Color(0xFF008FCB), const Color(0xFF00DFFF), phase)!,
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00CDFF).withValues(alpha: .45 + phase * .45),
              blurRadius: 4 + phase * 5,
            ),
          ],
        ),
      );
    },
  );
}

class _MapThumbnail extends StatelessWidget {
  const _MapThumbnail({
    super.key,
    required this.map,
    required this.width,
    required this.height,
  });

  final String map;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      width: width,
      height: height,
      child: FutureBuilder<Uint8List?>(
        future: _MapArtwork.imageFor(map),
        builder: (context, snapshot) => snapshot.data == null
          ? const ColoredBox(
              color: Color(0xFF071521),
              child: Icon(Icons.map_outlined, color: CodmColors.muted),
            )
          : Image.memory(snapshot.data!, fit: BoxFit.cover),
      ),
    ),
  );
}

class _MapArtwork {
  static Future<Map<String, Uint8List>>? _cache;

  static Future<Map<String, Uint8List>> load() =>
      _cache ??= _loadFromOriginalHtml();

  static Future<Map<String, Uint8List>> _loadFromOriginalHtml() async {
    final html = await rootBundle.loadString('index.html');
    final declaration = html.indexOf('var FOTOS_MAPAS=');
    if (declaration < 0) return <String, Uint8List>{};
    final objectStart = html.indexOf('{', declaration);
    final objectEnd = html.indexOf('};', objectStart);
    if (objectStart < 0 || objectEnd < 0) return <String, Uint8List>{};
    final mapSource = html.substring(objectStart, objectEnd + 1);
    final images = <String, Uint8List>{};
    final pattern = RegExp(
      r'"([^"]+)"\s*:\s*"data:image/[^;]+;base64,([^"]+)"',
    );
    for (final match in pattern.allMatches(mapSource)) {
      final name = match.group(1);
      final encoded = match.group(2);
      if (name == null || encoded == null) continue;
      try {
        images[name.toUpperCase()] = base64Decode(encoded);
      } on FormatException {
        // Ignora somente uma imagem inválida; as demais continuam disponíveis.
      }
    }
    return images;
  }

  static String _canonical(String value) {
    final key = value.trim().toUpperCase();
    const aliases = <String, String>{
      'ESTANDE DE TIRO': 'FIRING RANGE',
      'CAMPO DE TIRO': 'FIRING RANGE',
      'INCURSÃO': 'RAID',
      'INCURSAO': 'RAID',
      'BASE DE LANÇAMENTO': 'TAKEOFF',
      'BASE DE LANCAMENTO': 'TAKEOFF',
      'DECOLAGEM': 'TAKEOFF',
      'DESPEGUE': 'TAKEOFF',
      'ENCRUZILHADA': 'CROSSROADS',
      'ENCRUZILHADA STRIKE': 'CROSSROADS',
      'CRUCE': 'CROSSROADS',
      'CRUCE STRIKE': 'CROSSROADS',
      'CROSSROADS STRIKE': 'CROSSROADS',
    };
    return aliases[key] ?? key;
  }

  static Future<Uint8List?> imageFor(String map) async =>
      (await load())[_canonical(map)];
}

class _RecentResult extends StatelessWidget {
  const _RecentResult({super.key, required this.record, required this.won,
    required this.lost, required this.strings, this.compact = false});
  final MatchRecord? record;
  final bool won, lost;
  final AppStrings strings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final empty = record == null;
    final color = empty ? CodmColors.accent
        : won ? CodmColors.accent
        : lost ? const Color(0xFFFF3158) : const Color(0xFF9AA7A0);
    final height = compact ? 58.0 : 104.0;
    final result = empty ? '—' : won ? strings('winShort') : lost ? strings('lossShort') : '•';
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: empty
            ? const [CodmColors.panel2, CodmColors.panel]
            : const [Color(0xFF071522), Color(0xFF030A11)],
        ),
        borderRadius: BorderRadius.circular(compact ? 9 : 15),
        border: Border.all(color: color.withValues(alpha: empty ? .55 : .92),
          width: compact ? 1.05 : 1.45),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: empty ? .025 : .2),
            blurRadius: compact ? 7 : 14, spreadRadius: .25,
            offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 8 : 14),
        child: Stack(fit: StackFit.expand, children: [
          if (!empty)
            FutureBuilder<Uint8List?>(
              future: _MapArtwork.imageFor(record!.map),
              builder: (context, snapshot) => snapshot.data == null
                ? const ColoredBox(color: CodmColors.panel)
                : Image.memory(snapshot.data!, fit: BoxFit.cover),
            )
          else
            const ColoredBox(color: CodmColors.panel),
          if (!empty)
            const DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x10000000), Color(0x30000000),
                  Color(0xC9000000), Color(0xF5000000)],
                stops: [0, .38, .72, 1],
              ),
            )),
          if (!empty)
            Positioned(left: 0, right: 0, top: 0,
              child: Container(height: compact ? 1.5 : 2.2,
                color: color.withValues(alpha: .95))),
          Positioned(
            top: compact ? 3 : 7, right: compact ? 3 : 7,
            child: Container(
              width: compact ? 18 : 34, height: compact ? 19 : 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: empty ? CodmColors.panel2 : const Color(0xE908100B),
                borderRadius: BorderRadius.circular(compact ? 5 : 8),
                border: Border.all(color: color.withValues(alpha: empty ? .55 : 1),
                  width: compact ? 1 : 1.35),
                boxShadow: empty ? const [] : [
                  BoxShadow(color: color.withValues(alpha: .32),
                    blurRadius: compact ? 5 : 10)],
              ),
              child: Text(result, style: TextStyle(
                color: empty ? CodmColors.muted : color,
                fontSize: compact ? 11 : 21,
                height: 1, fontWeight: FontWeight.w900,
              )),
            ),
          ),
          Positioned(
            left: compact ? 2 : 7, right: compact ? 2 : 7,
            bottom: compact ? 4 : 9,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(record?.map.toUpperCase() ?? '—',
                maxLines: 1, textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: CodmColors.text,
                  fontSize: compact ? 7.2 : 13, height: 1.05,
                  letterSpacing: compact ? 0 : .45,
                  fontWeight: FontWeight.w900,
                  shadows: empty ? const [] : const [
                    Shadow(color: Colors.black, blurRadius: 6)])),
              SizedBox(height: compact ? 2 : 5),
              Text(record?.score ?? '—',
                maxLines: 1, textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CodmColors.text,
                  fontSize: 15, height: 1, letterSpacing: .2,
                  fontWeight: FontWeight.w900).copyWith(
                    fontSize: compact ? 8.2 : 15,
                    shadows: empty ? const [] : const [
                      Shadow(color: Colors.black, blurRadius: 6)])),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _AvatarButtonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const cut = 13.0;
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

const _codmAvatars = <(int, String)>[
  (1, 'Urban Tracker'), (2, 'Artery'), (3, 'Manta Ray'),
  (4, 'Vivian Harris'), (5, 'Kestrel'), (6, 'Alias'),
  (7, 'Outrider'), (8, 'Scylla'), (9, 'Siren'),
];

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name, required this.avatarId, required this.strings,
    required this.onNameChanged, required this.onAvatarChanged,
  });
  final String name;
  final int avatarId;
  final AppStrings strings;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int> onAvatarChanged;
  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: name);
    final value = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      backgroundColor: CodmColors.panel, title: Text(strings('editName')),
      content: TextField(controller: controller, maxLength: 24, autofocus: true),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(strings('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: Text(strings('save'))),
      ],
    ));
    controller.dispose();
    if (value != null) onNameChanged(value);
  }
  Future<void> _chooseAvatar(BuildContext context) async {
    // Molduras por identidade visual de cada arte, na ordem de _codmAvatars.
    // Urban Tracker usa bronze metálico inclusive quando selecionada; nunca verde.
    const rarityColors = <Color>[
      Color(0xFFC58A4A), Color(0xFFFF315B), Color(0xFF00DFFF),
      Color(0xFFFFC928), Color(0xFF48CFFF), Color(0xFFFF4A91),
      Color(0xFF348CFF), Color(0xFFB66BFF), Color(0xFF00DFFF),
    ];
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .96),
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: const Color(0xFF02070D),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Column(children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(builder: (context) {
                    final title = strings('avatarTitle');
                    final split = title.lastIndexOf(' ');
                    return RichText(key: const Key('avatar-picker-title'), text: TextSpan(
                      style: const TextStyle(fontSize: 17,
                        fontWeight: FontWeight.w900, letterSpacing: .35),
                      children: [
                        TextSpan(text: split < 0 ? '' : title.substring(0, split + 1),
                          style: const TextStyle(color: CodmColors.text)),
                        TextSpan(text: split < 0 ? title : title.substring(split + 1),
                          style: const TextStyle(color: Color(0xFF00F52B))),
                      ],
                    ));
                  }),
                  const SizedBox(height: 3),
                  Text(strings('avatarSubtitle'), style: const TextStyle(
                    color: CodmColors.muted, fontSize: 9, fontWeight: FontWeight.w800,
                    letterSpacing: .25)),
                ])),
              Material(
                color: const Color(0xFF06111B),
                shape: const BeveledRectangleBorder(
                  side: BorderSide(color: Color(0xFF00E94F), width: 1.5),
                  borderRadius: BorderRadius.all(Radius.circular(7))),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: strings('closeAvatar'),
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                  constraints: const BoxConstraints.tightFor(width: 40, height: 38),
                  padding: EdgeInsets.zero,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Expanded(child: GridView.builder(
              key: const Key('avatar-selection-grid'),
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: _codmAvatars.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 9, crossAxisSpacing: 8,
                childAspectRatio: .92),
              itemBuilder: (context, index) {
                final avatar = _codmAvatars[index];
                final selected = avatarId == avatar.$1;
                final color = avatar.$1 == 1
                    ? rarityColors[index] // Urban Tracker nunca recebe borda verde, nem selecionada.
                    : selected ? const Color(0xFF00F52B) : rarityColors[index];
                final shape = BeveledRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(color: color, width: selected ? 2.2 : 1.25));
                return Material(
                  key: Key('avatar-option-${avatar.$1}'),
                  color: CodmColors.panel2,
                  shape: shape,
                  elevation: selected ? 9 : 1,
                  shadowColor: color.withValues(alpha: selected ? .85 : .18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () { onAvatarChanged(avatar.$1); Navigator.pop(dialogContext); },
                    child: Stack(fit: StackFit.expand, children: [
                      // Os arquivos oficiais já incluem moldura, numeração e nome.
                      // Não desenhar esses elementos novamente sobre a arte.
                      Image.asset('assets/avatars/${avatar.$1}.jpg',
                        fit: BoxFit.cover, alignment: Alignment.center),
                      if (selected) Positioned(right: 5, top: 5, child: Container(
                        width: 19, height: 19,
                        decoration: const BoxDecoration(color: Color(0xFF00F52B)),
                        child: const Icon(Icons.check, color: Color(0xFF031007), size: 15))),
                    ]),
                  ),
                );
              },
            )),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: const Color(0xFF00F52B).withValues(alpha: .38),
                  blurRadius: 16, spreadRadius: 1),
              ]),
              child: ClipPath(
                clipper: _AvatarButtonClipper(),
                child: Material(
                  color: const Color(0xFF00F52B),
                  child: InkWell(
                    key: const Key('avatar-picker-close'),
                    onTap: () => Navigator.pop(dialogContext),
                    child: Center(child: Text(strings('closeAvatar').toUpperCase(),
                      style: const TextStyle(color: Color(0xFF031007),
                        fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: .6))),
                  ),
                ),
              ),
            ),
          ]),
        )),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width <= 380;
    final avatarSize = narrow ? 40.0 : 44.0;
    return Container(
    padding: EdgeInsets.symmetric(horizontal: narrow ? 9 : 11, vertical: narrow ? 7 : 8),
    decoration: BoxDecoration(color: CodmColors.panel,
      gradient: LinearGradient(colors: [CodmColors.accent.withValues(alpha: .16), CodmColors.panel.withValues(alpha: .15)]),
      border: Border.all(color: CodmColors.line.withValues(alpha: .65)),
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(17), topRight: Radius.circular(7), bottomRight: Radius.circular(17), bottomLeft: Radius.circular(7))),
    child: Row(children: [
      InkWell(onTap: () => _chooseAvatar(context), borderRadius: BorderRadius.circular(32),
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            key: const Key('profile-avatar-image'),
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CodmColors.accent, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/profile_avatars/$avatarId.webp',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: CodmColors.accent),
              ),
            ),
          ),
          Positioned(right: -1, bottom: -1, child: Container(width: 15, height: 15,
            decoration: BoxDecoration(color: CodmColors.accent, shape: BoxShape.circle),
            child: const Icon(Icons.add, size: 10, color: CodmColors.background))),
        ])),
      const SizedBox(width: 10),
      Expanded(child: Text(name.trim().isEmpty ? strings('player') : name.trim().toUpperCase(),
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: CodmColors.text, fontSize: narrow ? 15 : 16, height: 1.15, fontWeight: FontWeight.w900))),
      const SizedBox(width: 10),
      InkWell(onTap: () => _editName(context), borderRadius: BorderRadius.circular(10),
        child: Container(height: narrow ? 24 : 25,
          padding: EdgeInsets.symmetric(horizontal: narrow ? 6 : 7, vertical: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .06),
            border: Border.all(color: CodmColors.line), borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(2), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(2))),
          child: Text(strings('editProfile').toUpperCase(),
            style: TextStyle(color: CodmColors.text, fontSize: narrow ? 7.5 : 8, fontWeight: FontWeight.w800)))),
    ]),
  );
  }
}

class _InfoOrbitPulse extends StatefulWidget {
  const _InfoOrbitPulse({super.key, this.size = 20});
  final double size;

  @override
  State<_InfoOrbitPulse> createState() => _InfoOrbitPulseState();
}

class _InfoOrbitPulseState extends State<_InfoOrbitPulse>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, _) {
      final pulse = Curves.easeInOut.transform(_pulse.value);
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(alignment: Alignment.center, children: [
          Transform.scale(
            scale: .86 + pulse * .14,
            child: Opacity(
              opacity: .55 + pulse * .45,
              child: Container(
                width: widget.size - 3,
                height: widget.size - 3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF69F7FF),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00DFFF).withValues(alpha: .12 + pulse * .32),
                      blurRadius: 3 + pulse * 5,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Text('i', style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 15,
            height: 1,
            fontWeight: FontWeight.w700,
            color: Color(0xFF83FBFF),
            shadows: [Shadow(color: Color(0xFF00DFFF), blurRadius: 7)],
          )),
        ]),
      );
    },
  );
}

class _ProfileRing extends StatelessWidget {
  const _ProfileRing({this.circleKey, required this.animationVersion, required this.value,
    required this.label, required this.display, required this.color});
  final Key? circleKey;
  final int animationVersion;
  final double value;
  final String label;
  final String display;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 68.0 : 72.0;
    final icon = label.toLowerCase().contains('impact')
        ? Icons.bar_chart_rounded
        : label.toLowerCase().contains('win') || label.toLowerCase().contains('vit') ||
          label.toLowerCase().contains('vict')
            ? Icons.emoji_events_rounded
            : Icons.keyboard_double_arrow_down_rounded;
    return SizedBox(
      width: diameter + 8,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 19,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label.toUpperCase(),
            maxLines: 1, style: const TextStyle(color: CodmColors.text, fontSize: 9,
              fontWeight: FontWeight.w900, letterSpacing: .15))),
        ),
        const SizedBox(height: 3),
        SizedBox(
          key: circleKey,
          width: diameter,
          height: diameter,
          child: TweenAnimationBuilder<double>(
            key: ValueKey('profile-ring-$animationVersion-${circleKey ?? label}'),
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => _RingGlow(
              duration: const Duration(milliseconds: 1250),
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(child: CircularProgressIndicator(
                  value: 1, strokeWidth: 5,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(
                    CodmColors.ringTrack))),
                SizedBox.expand(child: CircularProgressIndicator(
                  value: progress, strokeWidth: 5, strokeCap: StrokeCap.round,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(color))),
                Padding(padding: const EdgeInsets.all(7), child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(display,
                      style: const TextStyle(color: CodmColors.text, fontSize: 15,
                        height: 1, fontWeight: FontWeight.w900))),
                    Container(height: 2, width: 34, margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(color: CodmColors.accent,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [BoxShadow(color: CodmColors.accent.withValues(alpha: .55),
                          blurRadius: 5)])),
                    Icon(icon, size: 13, color: CodmColors.text),
                  ],
                )),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
class _ProfileNumber extends StatelessWidget {
  const _ProfileNumber({required this.value, required this.label, this.color, this.led = false});
  final String value; final String label; final Color? color; final bool led;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
    decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: CodmColors.line)),
    child: Column(children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: Tween<double>(begin: .82, end: 1).animate(animation), child: child),
        ),
        child: Text(value, key: ValueKey(value), maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, height: 1.05, fontWeight: FontWeight.w900,
            color: color ?? CodmColors.text,
            shadows: led && color != null ? [
              Shadow(color: color!.withValues(alpha: .75), blurRadius: 7),
              Shadow(color: color!.withValues(alpha: .38), blurRadius: 13),
            ] : null)),
      ),
      const SizedBox(height: 3),
      Text(label.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 8, height: 1.1, color: CodmColors.muted)),
    ]),
  );
}
class _ProfileMini extends StatelessWidget {
  const _ProfileMini({required this.value, required this.label});
  final String value; final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
    decoration: BoxDecoration(color: CodmColors.panel2, borderRadius: BorderRadius.circular(9),
      border: Border.all(color: CodmColors.line)),
    child: Column(children: [
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: CodmColors.text)),
      const SizedBox(height: 1),
      Text(label.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 8, color: CodmColors.muted)),
    ]),
  );
}

class _IndicatorHelp extends StatelessWidget {
  const _IndicatorHelp({required this.title,required this.description,required this.ranges}); final String title; final String description; final List<(String,Color)> ranges;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title.toUpperCase(),style:const TextStyle(color:CodmColors.text,fontSize:11,fontWeight:FontWeight.w900)),const SizedBox(height:4),
    Text(description,style:const TextStyle(color:CodmColors.muted,fontSize:9.5,height:1.35)),
    if(ranges.isNotEmpty)...[const SizedBox(height:5),Wrap(spacing:5,runSpacing:4,children:[for(final range in ranges)Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),decoration:BoxDecoration(color:CodmColors.panel2,borderRadius:BorderRadius.circular(7)),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(width:7,height:7,decoration:BoxDecoration(color:range.$2,shape:BoxShape.circle)),const SizedBox(width:5),Text(range.$1,style:const TextStyle(color:CodmColors.text,fontSize:9))]))])],
  ]));
}
class ProfileMapSection extends StatefulWidget {
  const ProfileMapSection({super.key, required this.strings, required this.records});
  final AppStrings strings;
  final List<MatchRecord> records;
  @override
  State<ProfileMapSection> createState() => _ProfileMapSectionState();
}

class _ProfileMapSectionState extends State<ProfileMapSection> {
  bool _showAll = false;
  String? _expandedMap;
  @override
  Widget build(BuildContext context) {
    final complete = widget.records.where((r) => r.isComplete).toList();
    final performance = CodmStatsCalculator.byMap(complete);
    final latest = <String, DateTime>{};
    for (final record in widget.records) {
      final prior = latest[record.map];
      if (prior == null || record.date.isAfter(prior)) latest[record.map] = record.date;
    }
    performance.sort((a, b) => (latest[b.map] ?? DateTime(0))
        .compareTo(latest[a.map] ?? DateTime(0)));
    final visible = _showAll ? performance : performance.take(3).toList();
    return _Panel(padding: const EdgeInsets.all(9), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.query_stats, color: CodmColors.accent, size: 17),
          const SizedBox(width: 7),
          Expanded(child: Text(widget.strings('maps'),
            style: const TextStyle(color: CodmColors.text, fontSize: 13,
              fontWeight: FontWeight.w900))),
          if (performance.length > 3)
            TextButton(key: const Key('profile-maps-toggle'),
              onPressed: () => setState(() => _showAll = !_showAll),
              child: Text(_showAll ? widget.strings('showLess') :
                widget.strings('showAll'), style: const TextStyle(fontSize: 10,
                  fontWeight: FontWeight.w900, color: CodmColors.accent))),
        ]),
        if (performance.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(widget.strings('noMapData'), textAlign: TextAlign.center,
              style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
        for (final map in visible)
          _ProfileMapCard(key: ValueKey('profile-map-' + map.map),
            strings: widget.strings, performance: map,
            records: complete.where((r) => r.map == map.map).toList(),
            expanded: _expandedMap == map.map,
            onTap: () => setState(() => _expandedMap =
              _expandedMap == map.map ? null : map.map)),
      ],
    ));
  }
}

class _ProfileMapCard extends StatelessWidget {
  const _ProfileMapCard({super.key, required this.strings,
    required this.performance, required this.records,
    required this.expanded, required this.onTap});
  final AppStrings strings;
  final MapPerformance performance;
  final List<MatchRecord> records;
  final bool expanded;
  final VoidCallback onTap;
  bool _won(MatchRecord r) => RegExp(
    r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b', caseSensitive: false)
    .hasMatch(r.outcome);
  @override
  Widget build(BuildContext context) {
    final wins = records.where(_won).length;
    final losses = records.length - wins;
    final rate = records.isEmpty ? 0 : (wins / records.length * 100).round();
    final color = rate < 50 ? CodmColors.indicatorBad :
      rate < 60 ? CodmColors.indicatorMedium : CodmColors.indicatorGood;
    final kd = performance.mapKd;
    final kdColor = kd < 1.30 ? CodmColors.indicatorBad :
      kd < 1.60 ? CodmColors.indicatorMedium : CodmColors.indicatorGood;
    double average(int Function(MatchRecord) get) => records.isEmpty ? 0 :
      records.fold<int>(0, (sum, r) => sum + get(r)) / records.length;
    final lastFive = records.take(5).toList().reversed.toList();
    return Padding(padding: const EdgeInsets.only(top: 7),
      child: Container(decoration: BoxDecoration(color: CodmColors.panel2,
        border: Border.all(color: color.withValues(alpha: .7)),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [BoxShadow(color: color.withValues(alpha: .08), blurRadius: 8)]),
        child: Column(children: [
          InkWell(onTap: onTap, borderRadius: BorderRadius.circular(11),
            child: SizedBox(height: 86, child: Row(children: [
              ClipRRect(borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(10)),
                child: FutureBuilder<Uint8List?>(
                  future: _MapArtwork.imageFor(performance.map),
                  builder: (context, snapshot) => SizedBox(width: 92, height: 86,
                    child: snapshot.data == null
                      ? const ColoredBox(color: CodmColors.panel,
                        child: Icon(Icons.map_outlined, color: CodmColors.muted))
                      : Image.memory(snapshot.data!, fit: BoxFit.cover)))),
              const SizedBox(width: 9),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(performance.map.toUpperCase(), maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: CodmColors.text,
                      fontSize: 12, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(performance.matches.toString() + ' ' +
                    strings('matches').toLowerCase(),
                    style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                  const SizedBox(height: 4),
                  Text('KD ' + CodmStatsCalculator.formatKd(kd),
                    style: TextStyle(color: kdColor, fontSize: 12,
                      fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                ])),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 9),
                child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(children: List.generate(5, (index) => Container(
                      width: 4, height: 17 + index * 2,
                      margin: const EdgeInsets.only(left: 2),
                      decoration: BoxDecoration(color: color,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: .4),
                          blurRadius: 4)])))),
                    const SizedBox(height: 5),
                    Text('$rate%', style: TextStyle(color: color,
                      fontSize: 10, fontWeight: FontWeight.w900)),
                  ])),
              Icon(expanded ? Icons.keyboard_arrow_up :
                Icons.keyboard_arrow_down, color: CodmColors.accent, size: 19),
              const SizedBox(width: 5),
            ]))),
          if (expanded)
            Container(width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: BoxDecoration(border: Border(top:
                BorderSide(color: CodmColors.line.withValues(alpha: .8)))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    _MapDetailChip(label: strings('wins'), value: wins.toString(),
                      color: CodmColors.good),
                    _MapDetailChip(label: strings('losses'), value: losses.toString(),
                      color: CodmColors.loss),
                    _MapDetailChip(label: strings('winRate'), value: '$rate%',
                      color: color),
                    _MapDetailChip(label: strings('totalKills'),
                      value: average((r) => r.kills).toStringAsFixed(1)),
                    _MapDetailChip(label: strings('totalDeaths'),
                      value: average((r) => r.deaths).toStringAsFixed(1)),
                    _MapDetailChip(label: strings('totalAssists'),
                      value: average((r) => r.assists).toStringAsFixed(1)),
                  ]),
                  const SizedBox(height: 9),
                  Text(strings('lastMatchesKd'),
                    style: const TextStyle(color: CodmColors.muted,
                      fontSize: 9, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (final record in lastFive)
                      Expanded(child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(children: [
                          Text(CodmStatsCalculator.mapKd(kills: record.kills,
                            deaths: record.deaths).toStringAsFixed(1),
                            style: const TextStyle(color: CodmColors.text,
                              fontSize: 8, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Container(height: 12 + CodmStatsCalculator.mapKd(
                            kills: record.kills, deaths: record.deaths)
                            .clamp(0.0, 4.0) * 10,
                            decoration: BoxDecoration(
                              color: _won(record) ? CodmColors.good : CodmColors.loss,
                              borderRadius: BorderRadius.circular(3))),
                        ]))),
                  ]),
                  const SizedBox(height: 4),
                  Text('KD ' + CodmStatsCalculator.formatKd(kd) + ' · ' +
                    performance.kills.toString() + ' ' +
                    strings('totalKills') + ' · ' +
                    performance.deaths.toString() + ' ' +
                    strings('totalDeaths'),
                    style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                ])),
        ])));
  }
}

class _MapDetailChip extends StatelessWidget {
  const _MapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(color: color, fontSize: 11,
        fontWeight: FontWeight.w900)),
      Text(label.toUpperCase(), style: const TextStyle(
        color: CodmColors.muted, fontSize: 7)),
    ]));
}

class ProfileRecentMatches extends StatelessWidget {
  const ProfileRecentMatches({super.key, required this.strings,
    required this.records, required this.onEdit, required this.onDelete});
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onEdit;
  final Future<void> Function(String) onDelete;
  bool _won(MatchRecord r) => RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY',
    caseSensitive: false).hasMatch(r.outcome);
  bool _lost(MatchRecord r) => RegExp(r'DERROTA|DEFEAT|LOSS',
    caseSensitive: false).hasMatch(r.outcome);
  Future<void> _edit(BuildContext context, MatchRecord record) async {
    final edited = await _showProfileMatchEditor(context, strings, record);
    if (edited != null) await onEdit(edited);
  }
  Future<void> _delete(BuildContext context, MatchRecord record) async {
    final confirmed = await showDialog<bool>(context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(strings('confirmDelete')),
        content: Text(strings('deleteWarning')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings('cancel'))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings('delete'))),
        ],
      ));
    if (confirmed == true) await onDelete(record.id);
  }
  @override
  Widget build(BuildContext context) {
    final latest = records.where((r) => r.isComplete).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final visibleLatest = latest.take(5).toList();
    return _Panel(padding: const EdgeInsets.all(9), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.history, color: CodmColors.accent, size: 17),
          const SizedBox(width: 7),
          Expanded(child: Text(strings('recentMatches'),
            style: const TextStyle(color: CodmColors.text, fontSize: 13,
              fontWeight: FontWeight.w900))),
        ]),
        if (latest.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(strings('noRecentMatches'), textAlign: TextAlign.center,
              style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
        for (final record in visibleLatest)
          Padding(padding: const EdgeInsets.only(top: 8),
            child: Container(decoration: BoxDecoration(
              color: CodmColors.panel2,
              border: Border.all(color: _won(record)
                ? CodmColors.good.withValues(alpha: .8)
                : _lost(record) ? CodmColors.loss.withValues(alpha: .8)
                  : CodmColors.line),
              borderRadius: BorderRadius.circular(11)),
              child: Column(children: [
                Padding(padding: const EdgeInsets.all(8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(7),
                        child: FutureBuilder<Uint8List?>(
                          future: _MapArtwork.imageFor(record.map),
                          builder: (context, snapshot) => SizedBox(
                            width: 68, height: 94,
                            child: snapshot.data == null
                              ? const ColoredBox(color: CodmColors.panel,
                                child: Icon(Icons.map_outlined, color: CodmColors.muted))
                              : Image.memory(snapshot.data!, fit: BoxFit.cover)))),
                      const SizedBox(width: 9),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(record.outcome.toUpperCase(),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900,
                              color: _won(record) ? CodmColors.good :
                                _lost(record) ? CodmColors.loss : CodmColors.text)),
                          const SizedBox(height: 4),
                          Text(record.map.toUpperCase() + ' · ' +
                            record.mode.toUpperCase() + ' · ' + record.score,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: CodmColors.text,
                              fontSize: 10, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 9, runSpacing: 4, children: [
                            _RecentStat(label: 'KD', value:
                              CodmStatsCalculator.formatKd(CodmStatsCalculator.normalKd(kills: record.kills,
                                assists: record.assists, deaths: record.deaths) ?? 0)),
                            _RecentStat(label: '%', value:
                              (record.accuracy ?? 0).toStringAsFixed(0)),
                          ]),
                          const SizedBox(height: 6),
                          Wrap(spacing: 10, runSpacing: 3, children: [
                            Text(_profileDate(record.date),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                            Text(strings.mapAddedLabel(record.mapAddedAt ?? record.date),
                              key: Key('recent-map-added-${record.id}'),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 8)),
                            Text(strings('impact') + ': ' + (record.impact ?? 0).toString(),
                              style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                          ]),
                        ])),
                    ])),
                Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Row(children: [
                    Expanded(child: OutlinedButton.icon(
                      key: Key('profile-edit-' + record.id),
                      onPressed: () => _edit(context, record),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: Text(strings('edit')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CodmColors.accent,
                        side: BorderSide(color: CodmColors.accent.withValues(alpha: .65)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)))),
                    const SizedBox(width: 7),
                    Expanded(child: OutlinedButton.icon(
                      key: Key('profile-delete-' + record.id),
                      onPressed: () => _delete(context, record),
                      icon: const Icon(Icons.delete_outline, size: 14),
                      label: Text(strings('delete')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CodmColors.loss,
                        side: BorderSide(color: CodmColors.loss.withValues(alpha: .65)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)))),
                  ])),
              ]))),
      ],
    ));
  }
}

class _RecentStat extends StatelessWidget {
  const _RecentStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Text('$label $value',
    style: const TextStyle(color: CodmColors.text, fontSize: 9,
      fontWeight: FontWeight.w800));
}

String _profileDate(DateTime d) => d.day.toString().padLeft(2, '0') + '/' +
  d.month.toString().padLeft(2, '0') + '/' + d.year.toString();

Future<void> _showStoredMatchPrint(BuildContext context, MatchRecord record) async {
  final path = (record.printPartida ?? record.printIncompleto)?.toString() ?? '';
  if (path.isEmpty || !await File(path).exists() || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFF061522),
      insetPadding: const EdgeInsets.all(12),
      child: Stack(children: [
        InteractiveViewer(minScale: .8, maxScale: 5,
          child: Image.file(File(path), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image_outlined,
                color: Colors.white54, size: 48)))),
        Positioned(top: 4, right: 4, child: IconButton(
          onPressed: () => Navigator.pop(dialogContext),
          icon: const Icon(Icons.close, color: Colors.white))),
      ]),
    ),
  );
}

Future<MatchRecord?> _showProfileMatchEditor(
  BuildContext context, AppStrings strings, MatchRecord record) async {
  final score = TextEditingController(text: record.score);
  final kills = TextEditingController(text: record.kills.toString());
  final deaths = TextEditingController(text: record.deaths.toString());
  final assists = TextEditingController(text: record.assists.toString());
  final accuracy = TextEditingController(text: (record.accuracy ?? 0).toString());
  final impact = TextEditingController(text: (record.impact ?? 0).toString());
  const maps = ['DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS',
    'MELTDOWN','HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL'];
  var map = maps.contains(record.map) ? record.map : 'DESCONHECIDO';
  var outcome = record.outcome;
  var date = record.date.millisecondsSinceEpoch > 0 ? record.date : DateTime.now();
  MatchRecord? result;
  await showDialog<void>(context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(strings('editMatch')),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (((record.printPartida ?? record.printIncompleto)?.toString() ?? '').isNotEmpty &&
                File((record.printPartida ?? record.printIncompleto).toString()).existsSync())
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(strings('originalMatchPrint'),
                    style: TextStyle(color: CodmColors.muted, fontSize: 9,
                      fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  InkWell(
                    key: Key('edit-match-print-${record.id}'),
                    onTap: () => _showStoredMatchPrint(dialogContext, record),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(height: 150, width: double.infinity,
                        child: Image.file(
                          File((record.printPartida ?? record.printIncompleto).toString()),
                          fit: BoxFit.contain,
                        )),
                    ),
                  ),
                ]),
              ),
            DropdownButtonFormField<String>(
              initialValue: map, isExpanded: true,
              decoration: InputDecoration(labelText: strings('map'), isDense: true,
                labelStyle: const TextStyle(fontSize: 11),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
              dropdownColor: CodmColors.panel2,
              items: maps.map((m) => DropdownMenuItem(value: m,
                child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) { if (v != null) setDialogState(() => map = v); }),
            const SizedBox(height: 10),
            TextField(controller: score, decoration: InputDecoration(
              labelText: strings('score'), isDense: true,
              labelStyle: const TextStyle(fontSize: 11),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13))),
            Row(children: [
              Expanded(child: TextField(controller: kills, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('kills'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 10),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13)))),
              const SizedBox(width: 6),
              Expanded(child: TextField(controller: deaths, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('deaths'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 10),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13)))),
              const SizedBox(width: 6),
              Expanded(child: TextField(controller: assists, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('assists'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 9),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 7, vertical: 13)))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: impact, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings('impact'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 11),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13)))),
              const SizedBox(width: 7),
              Expanded(child: TextField(controller: accuracy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: strings('accuracy'), isDense: true,
                  labelStyle: const TextStyle(fontSize: 11),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13)))),
            ]),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: outcome,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings('result'), isDense: true,
                labelStyle: const TextStyle(fontSize: 11),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
              dropdownColor: CodmColors.panel2,
              items: [
                DropdownMenuItem(value: 'VITÓRIA', child: Text(strings('win'))),
                DropdownMenuItem(value: 'DERROTA', child: Text(strings('loss')))],
              onChanged: (v) { if (v != null) setDialogState(() => outcome = v); }),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(context: dialogContext,
                  initialDate: date, firstDate: DateTime(2018), lastDate: DateTime.now());
                if (picked != null) setDialogState(() => date = picked);
              },
              icon: const Icon(Icons.calendar_today, size: 15),
              label: Text(_profileDate(date))),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings('cancel'))),
          FilledButton(onPressed: () {
            final k = int.tryParse(kills.text.trim());
            final d = int.tryParse(deaths.text.trim());
            final a = int.tryParse(assists.text.trim());
            final imp = int.tryParse(impact.text.trim());
            final acc = double.tryParse(accuracy.text.trim().replaceAll(',', '.'));
            if (k == null || d == null || a == null || imp == null || acc == null ||
                k < 0 || d < 0 || a < 0 || imp < 0 || acc < 0 || acc > 100 ||
                score.text.trim().isEmpty ||
                (MatchRecord.modeForMap(map).isNotEmpty &&
                 !MatchRecord.isValidScoreForMap(map, score.text.trim()))) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings('editValidationError'))));
              return;
            }
            result = MatchRecord(id: record.id, date: date,
              mode: MatchRecord.modeForMap(map), map: map,
              score: score.text.trim(), kills: k, deaths: d, assists: a,
              impact: imp, accuracy: acc, outcome: outcome, missingFields: const [],
              printPartida: record.printPartida, printIncompleto: record.printIncompleto,
              mapAddedAt: record.mapAddedAt);
            Navigator.pop(dialogContext);
          }, child: Text(strings('save'))),
        ],
      ),
    ));
  score.dispose(); kills.dispose(); deaths.dispose(); assists.dispose();
  accuracy.dispose(); impact.dispose();
  return result;
}


class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key, required this.strings, required this.records, required this.onEditMatch});
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onEditMatch;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _showAllMaps = false;
  String? _expandedAnalysisMap;
  int _mapPage = 0;
  String _mapQuery = '';
  String _mapSort = 'recent';

  AppStrings get strings => widget.strings;
  List<MatchRecord> get records => widget.records;

  String _t(String pt,String en,String es) => (strings.language=='en'?en:strings.language=='es'?es:pt).toUpperCase();
  String _f(double v,[int d=2])=>v.toStringAsFixed(d).replaceAll('.',',');
  bool _pos(num? v)=>v!=null&&v.isFinite&&v>0;
  bool _known(String v)=>RegExp(r'^(VIT[ÓO]RIA|VICTORIA|VICTORY|DERROTA|DEFEAT|DEFEATED|LOSS)$',caseSensitive:false).hasMatch(v.trim());
  bool _win(String v)=>RegExp(r'^(VIT[ÓO]RIA|VICTORIA|VICTORY)$',caseSensitive:false).hasMatch(v.trim());

  @override
  Widget build(BuildContext context) {
    final all=records.where((r)=>r.isComplete).toList();
    final byKd=all.where((r)=>_pos(r.kills)&&_pos(r.deaths)&&_pos(r.assists)).toList();
    final impacts=all.map((r)=>r.impact).where(_pos).map((v)=>v!.toDouble()).toList();
    final accuracies=all.map((r)=>r.accuracy).where((v)=>v!=null&&v.isFinite&&v>0).map((v)=>v!).toList();
    final results=all.where((r)=>_known(r.outcome)).toList();
    final wins=results.where((r)=>_win(r.outcome)).length;
    final kd=byKd.isEmpty?null:(byKd.fold<int>(0,(s,r)=>s+r.kills+r.assists)/(byKd.fold<int>(0,(s,r)=>s+r.deaths).clamp(1,1<<30)));
    final impact=impacts.isEmpty?null:impacts.reduce((a,b)=>a+b)/impacts.length;
    final accuracy=accuracies.isEmpty?null:accuracies.reduce((a,b)=>a+b)/accuracies.length;
    final winRate=results.isEmpty?null:wins/results.length*100;
    final perMatch=byKd.map((r)=>(r.kills+r.assists)/(r.deaths>0?r.deaths:1)).toList();
    double? consistency;
    if(perMatch.length>=3){
      final mean=perMatch.reduce((a,b)=>a+b)/perMatch.length;
      final variance=perMatch.map((v)=>(v-mean)*(v-mean)).reduce((a,b)=>a+b)/perMatch.length;
      final cv=mean>0?(variance<=0?0:_sqrt(variance)/mean*100):100;
      consistency=(100-cv*1.25).clamp(0,100).toDouble();
    }
    final components=<MapEntry<String,double>>[];
    if(kd!=null)components.add(MapEntry(_t('KD normal','Normal K/D','K/D normal'),(kd/2*100).clamp(0,100).toDouble()));
    if(impact!=null)components.add(MapEntry(_t('Impacto médio','Average impact','Impacto medio'),(impact/200*100).clamp(0,100).toDouble()));
    if(accuracy!=null)components.add(MapEntry(_t('Precisão média','Average accuracy','Precisión media'),accuracy.clamp(0,100).toDouble()));
    if(winRate!=null)components.add(MapEntry(_t('Taxa de vitórias','Win rate','Tasa de victorias'),winRate.clamp(0,100).toDouble()));
    if(consistency!=null)components.add(MapEntry(_t('Consistência','Consistency','Consistencia'),consistency));
    final index=components.isEmpty?null:components.map((e)=>e.value).reduce((a,b)=>a+b)/components.length;
    final kdRows=all.map((r)=>(r:r,v:(r.kills+r.assists)/(r.deaths>0?r.deaths:1))).toList()..sort((a,b)=>b.v.compareTo(a.v));
    final impactRows=all.where((r)=>_pos(r.impact)).toList()..sort((a,b)=>b.impact!.compareTo(a.impact!));
    final maps=CodmStatsCalculator.byMap(all);
    final recent=[...all]..sort((a,b)=>b.date.compareTo(a.date));
    final storedRecentMapOrder=<String>[];
    for(final record in records){
      final mapName=record.map.trim();
      if(mapName.isNotEmpty&&!RegExp(r'^(DESCONHECIDO|UNKNOWN|MAPA DESCONHECIDO|MAPA NÃO IDENTIFICADO|NÃO IDENTIFICADO|MAP NOT IDENTIFIED)$',caseSensitive:false).hasMatch(mapName)&&!storedRecentMapOrder.contains(mapName))storedRecentMapOrder.add(mapName);
    }
    final incompleteByMap=<String,List<MatchRecord>>{};
    for(final record in records.where((r)=>!r.isComplete)){
      final mapName=record.map.trim();
      if(mapName.isEmpty||RegExp(r'^(DESCONHECIDO|UNKNOWN|MAPA DESCONHECIDO|MAPA NÃO IDENTIFICADO|NÃO IDENTIFICADO|MAP NOT IDENTIFIED)$',caseSensitive:false).hasMatch(mapName))continue;
      incompleteByMap.putIfAbsent(mapName,()=>[]).add(record);
    }
    final performanceByMap={for(final item in maps)item.map:item};
    for(final mapName in incompleteByMap.keys)performanceByMap.putIfAbsent(mapName,()=>MapPerformance(map:mapName,matches:0,kills:0,deaths:0,assists:0,mapKd:0));
    final allMapPerformance=performanceByMap.values.toList()..sort((a,b){
      final ai=storedRecentMapOrder.indexOf(a.map),bi=storedRecentMapOrder.indexOf(b.map);
      if(ai<0&&bi<0)return a.map.toLowerCase().compareTo(b.map.toLowerCase());
      if(ai<0)return 1;if(bi<0)return -1;return ai.compareTo(bi);
    });
    final searchedMaps=allMapPerformance.where((m)=>m.map.toLowerCase().contains(_mapQuery.trim().toLowerCase())).toList();
    if(_mapSort=='kdHigh')searchedMaps.sort((a,b)=>b.mapKd.compareTo(a.mapKd));
    if(_mapSort=='kdLow')searchedMaps.sort((a,b)=>a.mapKd.compareTo(b.mapKd));
    if(_mapSort=='matches')searchedMaps.sort((a,b)=>b.matches.compareTo(a.matches));
    final mapPageCount=(searchedMaps.length/12).ceil();
    if(mapPageCount>0&&_mapPage>=mapPageCount)_mapPage=mapPageCount-1;
    final pagedMaps=_showAllMaps?searchedMaps.skip(_mapPage*12).take(12).toList():allMapPerformance.take(3).toList();
    final totalK=byKd.fold<int>(0,(s,r)=>s+r.kills), totalA=byKd.fold<int>(0,(s,r)=>s+r.assists), totalD=byKd.fold<int>(0,(s,r)=>s+r.deaths);
    final actions=totalK+totalA, killPct=actions==0?0.0:totalK/actions*100, assistPct=100.0-killPct;
    final contributionKd=actions/(totalD>0?totalD:1);
    final deathsPerAction=actions==0?0.0:totalD/actions;
    final interpretation=assistPct>=40
      ?_t('As assistências representam uma parcela alta das suas ações ofensivas. Observe se isso acompanha boas oportunidades de troca e apoio à equipe.','Assists make up a large share of your offensive actions. Consider whether this comes with good trade opportunities and team support.','Las asistencias representan una parte alta de tus acciones ofensivas. Observa si esto acompaña buenas oportunidades de intercambio y apoyo al equipo.')
      :assistPct>=25
        ?_t('Sua participação combina baixas diretas e assistências de forma relativamente equilibrada.','Your contribution combines direct kills and assists in a relatively balanced way.','Tu participación combina bajas directas y asistencias de forma relativamente equilibrada.')
        :_t('A maior parte das suas ações ofensivas vem de baixas diretas. Compare esse dado com o KD e o resultado das partidas para avaliar o impacto real.','Most offensive actions come from direct kills. Compare this with K/D and match results to assess the real impact.','La mayoría de tus acciones ofensivas proviene de bajas directas. Compara este dato con el K/D y los resultados para evaluar el impacto real.');

    return ListView(padding:const EdgeInsets.all(14),children:[
      _SectionTitle(strings('analysis')),const SizedBox(height:12),
      _group(const Key('analysis-overview'),_t('1. VISÃO GERAL','1. OVERVIEW','1. VISIÓN GENERAL'),_t('Resumo do desempenho e índice competitivo.','Performance summary and competitive index.','Resumen del rendimiento e índice competitivo.'),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(_t('ÍNDICE DE DESEMPENHO COMPETITIVO','COMPETITIVE PERFORMANCE INDEX','ÍNDICE DE RENDIMIENTO COMPETITIVO'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Indicador experimental de 0 a 100, calculado somente com métricas disponíveis no histórico.','Experimental 0–100 indicator, calculated only from metrics available in your history.','Indicador experimental de 0 a 100, calculado solo con métricas disponibles en el historial.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        _Panel(child:index==null
          ?Text(_t('Registre partidas com dados válidos para calcular o índice.','Record matches with valid data to calculate the index.','Registra partidas con datos válidos para calcular el índice.'),key:const Key('analysis-index-empty'),style:const TextStyle(color:CodmColors.muted))
          :Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              Column(children:[
                Text(_t('ÍNDICE EXPERIMENTAL','EXPERIMENTAL INDEX','ÍNDICE EXPERIMENTAL'),style:const TextStyle(color:CodmColors.muted,fontSize:9)),
                Text(_f(index,1),style:const TextStyle(color:CodmColors.accent,fontSize:34,fontWeight:FontWeight.w900)),
                Text(_t('DE 100','OUT OF 100','DE 100'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
              ]),
              const SizedBox(width:18),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(index>=75?_t('Desempenho forte','Strong performance','Rendimiento alto'):index>=55?_t('Desempenho intermediário','Intermediate performance','Rendimiento intermedio'):_t('Desempenho em desenvolvimento','Developing performance','Rendimiento en desarrollo'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
                Text(_t('Calculado com ${components.length} de 5 componentes possíveis.','Calculated from ${components.length} of 5 possible components.','Calculado con ${components.length} de 5 componentes posibles.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
                Text(_t('Amostra: ${all.length} partida(s) no histórico.','Sample: ${all.length} match(es) in history.','Muestra: ${all.length} partida(s) en el historial.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
              ])),
            ]),
            const SizedBox(height:10),
            ...components.map((c)=>_MetricLine(c.key,'${_f(c.value,1)} ${_t('pontos','points','puntos')}')),
            const SizedBox(height:8),
            Text(_t('Metodologia: média simples dos componentes disponíveis, com pesos iguais. KD é normalizado por referência de 2,00; Impacto por referência de 200; Precisão e taxa de vitórias usam escala de 0 a 100. Consistência exige pelo menos 3 KDs válidos: 100 − (coeficiente de variação × 1,25), limitada entre 0 e 100.','Method: simple average of available equally weighted components. K/D is normalized against 2.00; Impact against 200; Accuracy and win rate use a 0–100 scale. Consistency requires at least 3 valid K/D values: 100 − (coefficient of variation × 1.25), bounded from 0 to 100.','Método: promedio simple de componentes disponibles con el mismo peso. K/D se normaliza con referencia 2,00; Impacto con 200; Precisión y victorias usan escala de 0 a 100. La consistencia requiere al menos 3 K/D válidos: 100 − (coeficiente de variación × 1,25), limitada entre 0 y 100.'),style:const TextStyle(color:CodmColors.muted,fontSize:10,height:1.4)),
            Text(_t('Este índice é experimental, não é uma classificação oficial do CODM e não altera o KD normal. Componentes indisponíveis são excluídos.','This index is experimental, not an official CODM rating, and does not change normal K/D. Unavailable components are excluded.','Este índice es experimental, no es una clasificación oficial de CODM y no modifica el K/D normal. Se excluyen componentes no disponibles.'),style:const TextStyle(color:CodmColors.muted,fontSize:10,height:1.4)),
          ])),
      ]),initiallyExpanded:false),
      const SizedBox(height:10),
      _group(const Key('analysis-individual'),_t('2. DESEMPENHO INDIVIDUAL','2. INDIVIDUAL PERFORMANCE','2. RENDIMIENTO INDIVIDUAL'),_t('Participação no combate e partidas que merecem atenção.','Combat contribution and matches worth reviewing.','Participación en combate y partidas que merecen atención.'),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(_t('PARTICIPAÇÃO NO COMBATE','COMBAT CONTRIBUTION','PARTICIPACIÓN EN COMBATE'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Mostra como baixas e assistências compõem sua participação ofensiva e como as mortes se relacionam com essas ações.','Shows how kills and assists make up your offensive contribution and how deaths relate to those actions.','Muestra cómo bajas y asistencias componen tu participación ofensiva y cómo las muertes se relacionan con esas acciones.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        if(byKd.isEmpty)Text(_t('Não há partidas com baixas, mortes e assistências válidas.','No matches have valid kills, deaths and assists.','No hay partidas con bajas, muertes y asistencias válidas.'),style:const TextStyle(color:CodmColors.muted))
        else ...[
          Wrap(spacing:18,runSpacing:12,children:[
            _stat(_t('Partidas válidas','Valid matches','Partidas válidas'),byKd.length.toString()),
            _stat(_t('BAIXAS','KILLS','BAJAS'),'$totalK',_t('Média ${_f(totalK/byKd.length)}/jogo','Avg. ${_f(totalK/byKd.length)}/match','Prom. ${_f(totalK/byKd.length)}/partida')),
            _stat(_t('ASSISTÊNCIAS','ASSISTS','ASISTENCIAS'),'$totalA',_t('Média ${_f(totalA/byKd.length)}/jogo','Avg. ${_f(totalA/byKd.length)}/match','Prom. ${_f(totalA/byKd.length)}/partida')),
            _stat(_t('MORTES','DEATHS','MUERTES'),'$totalD',_t('Média ${_f(totalD/byKd.length)}/jogo','Avg. ${_f(totalD/byKd.length)}/match','Prom. ${_f(totalD/byKd.length)}/partida')),
            _stat(_t('KD de participação','Contribution K/D','K/D de participación'),CodmStatsCalculator.formatKd(contributionKd)),
          ]),
          const SizedBox(height:12),
          Text(_t('COMPOSIÇÃO DAS AÇÕES OFENSIVAS','OFFENSIVE ACTIONS BREAKDOWN','COMPOSICIÓN DE ACCIONES OFENSIVAS'),style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),
          const SizedBox(height:6),
          Row(children:[Expanded(flex:killPct.round().clamp(1,100).toInt(),child:Container(height:11,color:CodmColors.accent)),Expanded(flex:assistPct.round().clamp(1,100).toInt(),child:Container(height:11,color:const Color(0xFF4B9BD8)))]),
          Text('${killPct.round()}% ${_t('baixas','kills','bajas')} / ${assistPct.round()}% ${_t('assistências','assists','asistencias')}',style:const TextStyle(color:CodmColors.text,fontSize:11,fontWeight:FontWeight.w700)),
          const SizedBox(height:8),
          _stat(_t('Mortes por ação ofensiva','Deaths per offensive action','Muertes por acción ofensiva'),_f(deathsPerAction)),
          const SizedBox(height:8),
          Text(interpretation,style:const TextStyle(color:CodmColors.muted,fontSize:11,height:1.4)),
          Text(_t('KD de participação = (baixas + assistências) ÷ mortes. Métrica descritiva, não oficial do CODM. Usa os registros válidos disponíveis no histórico local.','Contribution K/D = (kills + assists) ÷ deaths. Descriptive, not an official CODM metric. Uses valid records in local history.','K/D de participación = (bajas + asistencias) ÷ muertes. Métrica descriptiva, no oficial de CODM. Usa registros válidos del historial local.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
        ],
        const SizedBox(height:16),
        Text(_t('PARTIDAS DE DESTAQUE E ALERTA','HIGHLIGHT AND ALERT MATCHES','PARTIDAS DESTACADAS Y DE ALERTA'),style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900)),
        const SizedBox(height:5),
        Text(_t('Encontra suas melhores e piores partidas registradas, separando KD e Impacto para não misturar indicadores diferentes.','Finds your best and worst recorded matches, keeping K/D and Impact separate.','Encuentra tus mejores y peores partidas registradas, separando K/D e Impacto.'),style:const TextStyle(color:CodmColors.muted,fontSize:11)),
        const SizedBox(height:10),
        if(kdRows.isEmpty&&impactRows.isEmpty)Text(_t('Não há partidas com KD ou Impacto numérico suficiente para esta análise.','There are no matches with enough numeric K/D or Impact data.','No hay partidas con datos numéricos suficientes de K/D o Impacto.'),style:const TextStyle(color:CodmColors.muted))
        else GridView.count(key:const Key('analysis-highlights-grid'),crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:1.55,children:[
          _HudIntro(child:_highlight(_t('Maior KD','Highest K/D','K/D más alto'),kdRows.isEmpty?null:kdRows.first.r,kdRows.isEmpty?null:CodmStatsCalculator.formatKd(kdRows.first.v))),
          _HudIntro(child:_highlight(_t('Menor KD','Lowest K/D','K/D más bajo'),kdRows.isEmpty?null:kdRows.last.r,kdRows.isEmpty?null:CodmStatsCalculator.formatKd(kdRows.last.v))),
          _HudIntro(child:_highlight(_t('Maior Impacto','Highest Impact','Impacto más alto'),impactRows.isEmpty?null:impactRows.first,impactRows.isEmpty?null:impactRows.first.impact.toString())),
          _HudIntro(child:_highlight(_t('Menor Impacto','Lowest Impact','Impacto más bajo'),impactRows.isEmpty?null:impactRows.last,impactRows.isEmpty?null:impactRows.last.impact.toString())),
        ]),
        const SizedBox(height:8),
        Text(_t('Partidas válidas: ${all.length} registros lidos · KD calculável: ${byKd.length} · Impacto preenchido: ${impacts.length}. KD = (baixas + assistências) ÷ mortes.','Valid matches: ${all.length} records · Calculable K/D: ${byKd.length} · Impact entered: ${impacts.length}. K/D = (kills + assists) ÷ deaths.','Partidas válidas: ${all.length} registros · K/D calculable: ${byKd.length} · Impacto registrado: ${impacts.length}. K/D = (bajas + asistencias) ÷ muertes.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
        Text(_t('Empates podem resultar em mais de uma partida com o mesmo valor; a tela destaca uma delas. Menor KD ou Impacto não significa necessariamente pior atuação: considere mapa, modo, função e contexto.','Ties may produce multiple matches with the same value; one is highlighted. Lower K/D or Impact does not necessarily mean worse performance: consider map, mode, role and context.','Los empates pueden producir varias partidas con el mismo valor; se destaca una. Un K/D o Impacto menor no significa necesariamente peor rendimiento: considera mapa, modo, función y contexto.'),style:const TextStyle(color:CodmColors.muted,fontSize:10)),
      ]),initiallyExpanded:false),
      const SizedBox(height:10),
      _group(const Key('analysis-maps'),strings('maps'),_t('Estatísticas consolidadas por mapa, sem separar por modo.','Consolidated statistics by map, regardless of mode.','Estadísticas consolidadas por mapa, sin separar por modo.'),allMapPerformance.isEmpty?Text(strings('noMapData'),style:const TextStyle(color:CodmColors.muted)):Column(children:[
        if(allMapPerformance.length>3)Align(alignment:Alignment.centerRight,child:TextButton(
          key:const Key('analysis-maps-toggle'),
          onPressed:()=>setState(() {_showAllMaps=!_showAllMaps;_mapPage=0;_mapQuery='';_mapSort='recent';}),
          child:Text(_showAllMaps?_t('VER MENOS','SHOW LESS','VER MENOS'):_t('VER TODOS','VIEW ALL','VER TODOS'),
            style:const TextStyle(color:CodmColors.accent,fontWeight:FontWeight.w900,fontSize:11,letterSpacing:.6)),
        )),
        if(_showAllMaps)Padding(
          padding:const EdgeInsets.only(bottom:10),
          child:Column(children:[
            TextField(
              key:const Key('analysis-map-search'),
              onChanged:(value)=>setState(() {_mapQuery=value;_mapPage=0;}),
              style:const TextStyle(color:CodmColors.text,fontSize:12),
              decoration:InputDecoration(
                hintText:_t('PESQUISAR MAPA','SEARCH MAP','BUSCAR MAPA'),
                prefixIcon:const Icon(Icons.search,color:CodmColors.muted,size:18),
                isDense:true,filled:true,fillColor:CodmColors.panel2,
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:BorderSide(color:CodmColors.line)),
                enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:BorderSide(color:CodmColors.line)),
              ),
            ),
            const SizedBox(height:8),
            DropdownButtonFormField<String>(
              key:const Key('analysis-map-sort'),
              initialValue:_mapSort,
              dropdownColor:CodmColors.panel2,
              decoration:InputDecoration(
                labelText:_t('ORDENAR MAPAS','SORT MAPS','ORDENAR MAPAS'),
                isDense:true,filled:true,fillColor:CodmColors.panel2,
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(10)),
              ),
              items:[
                DropdownMenuItem(value:'recent',child:Text(_t('MAIS RECENTES','MOST RECENT','MÁS RECIENTES'))),
                DropdownMenuItem(value:'kdHigh',child:Text(_t('MAIOR KD','HIGHEST K/D','MAYOR K/D'))),
                DropdownMenuItem(value:'kdLow',child:Text(_t('MENOR KD','LOWEST K/D','MENOR K/D'))),
                DropdownMenuItem(value:'matches',child:Text(_t('MAIS PARTIDAS','MOST MATCHES','MÁS PARTIDAS'))),
              ],
              onChanged:(value)=>setState(() {_mapSort=value??'recent';_mapPage=0;}),
            ),
            const SizedBox(height:7),
            Align(alignment:Alignment.centerLeft,child:Text(
              _t('${searchedMaps.length} mapas encontrados','${searchedMaps.length} maps found','${searchedMaps.length} mapas encontrados'),
              style:const TextStyle(color:CodmColors.muted,fontSize:10))),
          ]),
        ),
        LayoutBuilder(builder:(context,constraints){
          final mapCards=pagedMaps;
          return Column(
            key:const Key('analysis-maps-grid'),
            crossAxisAlignment:CrossAxisAlignment.stretch,
            children:List.generate(mapCards.length,(index){
              final m=mapCards[index];
              final incompleteCount=incompleteByMap[m.map]?.length??0;
              final complete=records.where((r)=>r.isComplete&&r.map==m.map).toList();
              final wins=complete.where((r)=>_win(r.outcome)).length;
              final losses=complete.where((r)=>_known(r.outcome)&&!_win(r.outcome)).length;
              final resultCount=wins+losses;
              final winRate=resultCount==0?0:(wins/resultCount*100).round();
              double avg(int Function(MatchRecord) f)=>complete.isEmpty?0:complete.fold<int>(0,(sum,r)=>sum+f(r))/complete.length;
              final expanded=_expandedAnalysisMap==m.map;
              final kdColor=m.matches<=0
                ?const Color(0xFF64748B)
                :m.mapKd<1.30?const Color(0xFFFF294F)
                :m.mapKd<1.60?const Color(0xFFFFD52A)
                :const Color(0xFF00EF83);
              return Padding(
                padding:EdgeInsets.only(bottom:index==mapCards.length-1?0:10),
                child:Column(
                  crossAxisAlignment:CrossAxisAlignment.stretch,
                  children:[
                    SizedBox(
                      height:90,
                      child:InkWell(
                        key:Key('analysis-map-card-${m.map}'),
                        onTap:()=>setState(()=>_expandedAnalysisMap=expanded?null:m.map),
                        child:_HudIntro(child:_MapCardNeonFrame(child:Stack(
                          fit:StackFit.expand,
                          children:[
                            FutureBuilder<Uint8List?>(
                              future:_MapArtwork.imageFor(m.map),
                              builder:(context,snapshot)=>snapshot.data==null
                                ?const ColoredBox(color:Color(0xFF071521),
                                    child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))
                                :Image.memory(snapshot.data!,fit:BoxFit.cover),
                            ),
                            const DecoratedBox(decoration:BoxDecoration(
                              gradient:LinearGradient(
                                begin:Alignment.topCenter,end:Alignment.bottomCenter,
                                colors:[Color(0x20020A12),Color(0xF5020A12)],
                                stops:[.12,1],
                              ),
                            )),
                            Positioned(
                              left:12,right:108,top:7,
                              child:Text(m.map.toUpperCase(),maxLines:1,
                                overflow:TextOverflow.ellipsis,
                                style:const TextStyle(color:Color(0xFFF7FBFF),
                                  fontWeight:FontWeight.w900,fontSize:14,letterSpacing:.2,
                                  shadows:[Shadow(color:Colors.black,blurRadius:3)])),
                            ),
                            Positioned(
                              left:12,right:108,bottom:6,
                              child:Row(children:[
                                SizedBox(width:25,height:16,child:Row(
                                  crossAxisAlignment:CrossAxisAlignment.end,
                                  children:[
                                    Container(width:4,height:6,color:const Color(0xFF00DFFF)),
                                    const SizedBox(width:3),
                                    Container(width:4,height:10,color:const Color(0xFF00DFFF)),
                                    const SizedBox(width:3),
                                    Container(width:4,height:14,color:const Color(0xFF00DFFF)),
                                  ],
                                )),
                                const SizedBox(width:5),
                                Text('KD ${CodmStatsCalculator.formatKd(m.mapKd)}',
                                  style:const TextStyle(color:Color(0xFFEAF8FF),
                                    fontSize:10,fontWeight:FontWeight.w900,
                                    shadows:[Shadow(color:Colors.black,blurRadius:3)])),
                                Container(width:1,height:11,
                                  margin:const EdgeInsets.symmetric(horizontal:6),
                                  color:const Color(0xFFB9D8E8).withValues(alpha:.75)),
                                Expanded(child:Text(
                                  '${m.matches} ${strings('matches')}${incompleteCount>0?' · $incompleteCount ${strings('incompleteMatches')}':''}',
                                  maxLines:1,overflow:TextOverflow.ellipsis,
                                  style:const TextStyle(color:Color(0xFFEAF8FF),
                                    fontSize:9,fontWeight:FontWeight.w800,
                                    shadows:[Shadow(color:Colors.black,blurRadius:3)]))),
                              ]),
                            ),
                            Positioned(right:57,top:0,bottom:0,
                              child:Center(child:_MapKdBars(map:m.map,color:kdColor))),
                            const Positioned(right:3,top:0,bottom:0,
                              child:SizedBox(width:30,child:Center(child:Text('»',
                                style:TextStyle(color:Color(0xFFF0FBFF),
                                  fontSize:29,height:1,fontWeight:FontWeight.w400))))),
                          ],
                        ))),
                      ),
                    ),
                    if(incompleteCount>0)Padding(
                      padding:const EdgeInsets.only(top:3),
                      child:Text('$incompleteCount ${strings('incompleteMatches')}',
                        key:Key('analysis-map-incomplete-${m.map}'),
                        style:const TextStyle(color:CodmColors.indicatorMedium,fontSize:8)),
                    ),
                    if(expanded)Container(
                      key:Key('analysis-map-details-${m.map}'),
                      width:double.infinity,margin:const EdgeInsets.only(top:5),
                      padding:const EdgeInsets.all(8),
                      decoration:BoxDecoration(color:CodmColors.panel2,
                        borderRadius:BorderRadius.circular(9),
                        border:Border.all(color:CodmColors.line)),
                      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Wrap(spacing:5,runSpacing:5,children:[
                          _MapDetailChip(label:strings('wins'),value:wins.toString(),color:CodmColors.good),
                          _MapDetailChip(label:strings('losses'),value:losses.toString(),color:CodmColors.loss),
                          _MapDetailChip(label:strings('winRate'),value:'$winRate%'),
                          _MapDetailChip(label:strings('totalKills'),value:avg((r)=>r.kills).toStringAsFixed(1)),
                          _MapDetailChip(label:strings('totalDeaths'),value:avg((r)=>r.deaths).toStringAsFixed(1)),
                          _MapDetailChip(label:strings('totalAssists'),value:avg((r)=>r.assists).toStringAsFixed(1)),
                        ]),
                        const SizedBox(height: 8),
                        Text('${strings('accumulatedKd')}: ${CodmStatsCalculator.formatKd(m.mapKd)}',
                          style:const TextStyle(color:CodmColors.accent,fontSize:10,fontWeight:FontWeight.w900)),
                        if(incompleteCount>0)Text('$incompleteCount partida(s) incompleta(s), fora dos cálculos.'),
                      ]),
                    ),
                  ],
                ),
              );
            }),
          );
        }),
        if(_showAllMaps&&searchedMaps.isNotEmpty)Padding(
          padding:const EdgeInsets.only(top:12),
          child:Row(children:[
            TextButton(
              key:const Key('analysis-maps-previous'),
              onPressed:_mapPage>0?()=>setState(()=>_mapPage--):null,
              child:Text(_t('ANTERIOR','PREVIOUS','ANTERIOR')),
            ),
            Expanded(child:Text(
              '${_mapPage*12+1}–${(_mapPage*12+pagedMaps.length)} ${_t('de','of','de')} ${searchedMaps.length}',
              textAlign:TextAlign.center,
              style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800))),
            TextButton(
              key:const Key('analysis-maps-next'),
              onPressed:(_mapPage+1)<mapPageCount?()=>setState(()=>_mapPage++):null,
              child:Text(_t('PRÓXIMA','NEXT','SIGUIENTE')),
            ),
          ]),
        ),
        if(_showAllMaps&&searchedMaps.isEmpty)Padding(
          padding:const EdgeInsets.all(12),
          child:Text(_t('Nenhum mapa encontrado.','No maps found.','No se encontraron mapas.'),style:const TextStyle(color:CodmColors.muted))),
      ])), 
      const SizedBox(height:10),
      _group(const Key('analysis-recent-matches'),_t('ÚLTIMAS PARTIDAS','RECENT MATCHES','ÚLTIMAS PARTIDAS'),_t('Registros completos mais recentes do histórico.','Most recent complete records in your history.','Registros completos más recientes del historial.'),recent.isEmpty?Text(strings('noRecentMatches'),style:const TextStyle(color:CodmColors.muted)):Column(children:recent.take(5).map((r)=>_AnalysisMatchCard(
        key:Key('analysis-card-${r.id}'),
        record:r, strings:strings, won:_win(r.outcome), keyPrefix:'analysis',
        onEdit:null,
      )).toList())),
    ]);
  }

  Widget _group(Key key,String title,String desc,Widget child,{bool initiallyExpanded=true})=>_Panel(padding:EdgeInsets.zero,child:Material(color:Colors.transparent,child:ExpansionTile(key:key,initiallyExpanded:initiallyExpanded,tilePadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),childrenPadding:const EdgeInsets.fromLTRB(13,0,13,14),collapsedIconColor:CodmColors.muted,iconColor:CodmColors.accent,title:Text(title,style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900,fontSize:13)),subtitle:Text(desc,style:const TextStyle(color:CodmColors.muted,fontSize:10)),children:[child])));
  Widget _stat(String label,String value,[String? sub])=>SizedBox(width:140,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:CodmColors.muted,fontSize:10)),Text(value,style:const TextStyle(color:CodmColors.text,fontSize:19,fontWeight:FontWeight.w900)),if(sub!=null)Text(sub,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
  Widget _highlight(String title,MatchRecord? r,String? value)=>_Panel(padding:const EdgeInsets.all(9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),Text(value??'—',style:const TextStyle(color:CodmColors.accent,fontSize:20,fontWeight:FontWeight.w900)),Text(r?.map??_t('Sem dados válidos.','No valid data.','Sin datos válidos.'),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.text,fontSize:10,fontWeight:FontWeight.w800)),if(r!=null)Text('${r.date.day.toString().padLeft(2,'0')}/${r.date.month.toString().padLeft(2,'0')}/${r.date.year} · ${r.outcome}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
}

class _AnalysisMatchCard extends StatelessWidget {
  const _AnalysisMatchCard({super.key, required this.record, required this.strings,
    required this.won, this.onEdit, this.keyPrefix = 'analysis'});
  final MatchRecord record;
  final AppStrings strings;
  final bool won;
  final VoidCallback? onEdit;
  final String keyPrefix;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  Widget _stat(IconData icon, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 11, color: const Color(0xFF58DFF8)),
      const SizedBox(width: 3),
      Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFFB8CAD5), fontSize: 9,
          height: 1.1))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final complete = record.isComplete;
    final accent = !complete ? CodmColors.medium
        : won ? const Color(0xFF00E96B) : const Color(0xFFFF3157);
    final resultLabel = !complete ? strings('incomplete').toUpperCase()
        : won ? strings('win').toUpperCase() : strings('loss').toUpperCase();
    final kd = CodmStatsCalculator.formatKd(
      (record.kills + record.assists) / (record.deaths > 0 ? record.deaths : 1));
    final thumb = _MapThumbnail(
      key: Key('${keyPrefix}-map-${record.id}'),
      map: record.map,
      width: 72,
      height: 82,
    );
    return _HudIntro(child: Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF031522),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent, width: 1.6),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .22),
            blurRadius: 9, spreadRadius: .4)],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          thumb,
          const SizedBox(width: 7),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resultLabel,
                style: TextStyle(color: accent, fontSize: 12,
                  fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('${record.map.toUpperCase()}  ·  ${strings.modeName(record.mode)}  ·  ${record.score}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFE5F4FB),
                  fontSize: 9, height: 1.15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Wrap(spacing: 7, runSpacing: 4, children: [
                _stat(Icons.analytics_outlined, 'K/D $kd'),
                _stat(Icons.gps_fixed, '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
                _stat(Icons.sports_martial_arts, 'B ${record.kills}'),
                _stat(Icons.close, 'M ${record.deaths}'),
                _stat(Icons.group_outlined, 'A ${record.assists}'),
              ]),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 3, children: [
                _stat(Icons.calendar_month, _date(record.date)),
                _stat(Icons.schedule, strings.mapAddedLabel(record.mapAddedAt ?? record.date)),
                _stat(Icons.adjust, '${strings('impact').toUpperCase()} ${record.impact ?? 0}'),
              ]),
            ],
          )),
          const SizedBox(width: 3),
          SizedBox(width: 54, child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onEdit != null) OutlinedButton(
                key: Key('${keyPrefix}-edit-${record.id}'),
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF55DFFF),
                  side: const BorderSide(color: Color(0xFF00CFFF), width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.edit_outlined, size: 12),
                  const SizedBox(height: 2),
                  Text(strings('edit').toUpperCase(),
                    style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.w900)),
                ]),
              ),
            ],
          )),
        ]),
      ),
    ));
  }
}

double _sqrt(double value) {
  if(value<=0)return 0;
  var x=value, next=(x+1)/2;
  while((next-x).abs()>0.0000001){x=next;next=(x+value/x)/2;}
  return next;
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

  String _todayFileName() {
    final now = DateTime.now();
    final date = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return 'codm-stats-backup-$date.json';
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final backup = jsonEncode(widget.repository.createLegacyBackup());
      final bytes = Uint8List.fromList(utf8.encode(backup));
      final saved = await PublicFileSaver().save(
        bytes: bytes,
        fileName: _todayFileName(),
        mimeType: 'application/json',
        subDir: 'CODM STATS',
      );
      if (!mounted) return;
      if (saved?.isSuccess == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupExported'))),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupFailed'))),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.strings('backupFailed')}: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final bytes = result.files.single.bytes;
      if (bytes == null || bytes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.strings('backupInvalid'))),
        );
        return;
      }
      final source = utf8.decode(bytes, allowMalformed: false);
      final decoded = jsonDecode(source);
      if (decoded is! Map || decoded['format'] != 'codm-stats-backup' ||
          decoded['schemaVersion'] != 1 || decoded['data'] is! Map) {
        throw const FormatException('Invalid backup envelope');
      }
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: CodmColors.panel,
          title: Text(widget.strings('backupRestore')),
          content: Text(widget.strings('backupConfirm'),
            style: const TextStyle(color: CodmColors.muted)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(widget.strings('backupCancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(widget.strings('backupRestore')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final restored = await widget.repository.restoreLegacyBackup(source);
      if (!mounted) return;
      if (restored) await widget.onRestored();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings(restored ? 'backupRestored' : 'backupInvalid'))),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings('backupInvalid'))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings('backupFailed'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
          Text(widget.strings('backupHint'),
            style: const TextStyle(color: CodmColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FilledButton(
              onPressed: _busy ? null : _exportBackup,
              child: Text(widget.strings('backupExport')),
            )),
            const SizedBox(width: 8),
            Expanded(child: FilledButton(
              onPressed: _busy ? null : _restoreBackup,
              child: Text(widget.strings('backupRestore')),
            )),
          ]),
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

  Widget _notice(BuildContext context, String titleKey, List<String> paragraphKeys) {
    final maxHeight = MediaQuery.sizeOf(context).height * .28;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: CodmColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF1B5269), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
          title: Text(strings(titleKey), style: const TextStyle(
            color: CodmColors.accent, fontSize: 13, fontWeight: FontWeight.w900)),
          iconColor: CodmColors.accent,
          collapsedIconColor: CodmColors.accent,
          children: [
            SizedBox(
              height: maxHeight.clamp(145.0, 280.0),
              child: Builder(builder: (context) {
                final scrollController = ScrollController();
                return Scrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.only(right: 8),
                    children: paragraphKeys.map((key) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _aboutRichText(strings(key)),
                    )).toList(),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aboutRichText(String value) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'<b>(.*?)</b>', dotAll: true, caseSensitive: false);
    var cursor = 0;
    for (final match in pattern.allMatches(value)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: value.substring(cursor, match.start)));
      }
      spans.add(TextSpan(text: match.group(1), style: const TextStyle(
        color: CodmColors.text, fontWeight: FontWeight.w900)));
      cursor = match.end;
    }
    if (cursor < value.length) spans.add(TextSpan(text: value.substring(cursor)));
    return Text.rich(TextSpan(children: spans), style: const TextStyle(
      color: CodmColors.muted, fontSize: 12, height: 1.5));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      _SectionTitle(strings('about')),
      const SizedBox(height: 12),
      _notice(context, 'legalTitle', ['legalP1', 'legalP2', 'legalP3', 'legalP4']),
      _notice(context, 'privacyTitle', ['privacyP1', 'privacyP2']),
      _notice(context, 'connectionTitle', ['connectionP1', 'connectionP2']),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(
    color: CodmColors.text, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: .8));
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14), this.radius = 14});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: padding,
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line.withValues(alpha:.65)),
      borderRadius: BorderRadius.circular(radius)),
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
    this.numeric = false, this.hint, this.fieldVerticalPadding = 12});
  final TextEditingController controller;
  final String label;
  final bool numeric;
  final String? hint;
  final double fieldVerticalPadding;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _FieldLabel(label),
      TextField(controller: controller,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal:true) : TextInputType.text,
        decoration: InputDecoration(hintText: hint, isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: fieldVerticalPadding))),
    ]);
}

Color _indicatorColor(IndicatorLevel level) => switch (level) {
  IndicatorLevel.bad => CodmColors.indicatorBad,
  IndicatorLevel.medium => CodmColors.indicatorMedium,
  IndicatorLevel.good => CodmColors.indicatorGood,
  IndicatorLevel.noData => CodmColors.noData,
};


class _MetricLine extends StatelessWidget {
  const _MetricLine(this.label, this.value);
  final String label; final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: CodmColors.muted, fontSize: 11),
        softWrap: true)),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.end,
        style: const TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800))),
    ]));
}
