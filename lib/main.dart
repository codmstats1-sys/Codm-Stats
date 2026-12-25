import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:flutter/material.dart';

String _mapDisplayName(String value, String unknownLabel) {
  final normalized = value.trim().toUpperCase();
  if (normalized.isEmpty || RegExp(
    r'^(DESCONHECIDO|UNKNOWN|MAPA DESCONHECIDO|MAPA NÃO IDENTIFICADO|NÃO IDENTIFICADO|MAP NOT IDENTIFIED)
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'i18n/app_strings.dart';
import 'models/match_record.dart';
import 'repositories/match_repository.dart';
import 'services/codm_stats_calculator.dart';
import 'widgets/match_batch_queue.dart' show MatchBatchQueue;
import 'theme/codm_theme.dart';
import 'package:public_file_saver/public_file_saver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep Android status bar and navigation controls visible throughout the app.
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: const [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  runApp(const CodmStartupGate());
}

class CodmStartupGate extends StatefulWidget {
  const CodmStartupGate({super.key});

  @override
  State<CodmStartupGate> createState() => _CodmStartupGateState();
}

class _CodmStartupGateState extends State<CodmStartupGate>
    with TickerProviderStateMixin, WidgetsBindingObserver {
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
  bool _online = false;
  bool _connectionChecked = false;
  bool _checkingConnection = false;
  Timer? _connectionMonitor;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Immersive mode is restricted to the startup screen only.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _progress.forward();
    _initialize();
  }

  Future<bool> _hasInternetAccess() async {
    for (final uri in <Uri>[
      Uri.parse('https://www.google.com/generate_204'),
      Uri.parse('https://www.cloudflare.com/cdn-cgi/trace'),
    ]) {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      try {
        final request = await client.getUrl(uri).timeout(const Duration(seconds: 5));
        request.followRedirects = true;
        final response = await request.close().timeout(const Duration(seconds: 5));
        await response.drain<void>();
        if (response.statusCode >= 200 && response.statusCode < 400) {
          client.close(force: true);
          return true;
        }
      } catch (_) {
        // Try the second independent endpoint before blocking access.
      } finally {
        client.close(force: true);
      }
    }
    return false;
  }

  Future<void> _initialize() async {
    if (_checkingConnection) return;
    setState(() => _checkingConnection = true);
    final online = await _hasInternetAccess();
    if (!mounted) return;
    setState(() {
      _online = online;
      _connectionChecked = true;
      _checkingConnection = false;
    });
    if (!online) return;

    final startedAt = DateTime.now();
    final preferencesFuture = SharedPreferences.getInstance();
    final packageInfoFuture = PackageInfo.fromPlatform();

    // Keep the branded startup visible long enough to be perceived. Progress
    // advances through real initialization milestones, with a short minimum
    // presentation time to avoid an almost instantaneous flash on fast devices.
    await _progress.animateTo(.18,
      duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
    final preferences = await preferencesFuture;
    _preferences = preferences;
    if (!mounted) return;

    await _progress.animateTo(.48,
      duration: const Duration(milliseconds: 620), curve: Curves.easeInOut);
    final packageInfo = await packageInfoFuture;
    _appVersion = packageInfo.version;
    if (!mounted) return;

    await _progress.animateTo(.86,
      duration: const Duration(milliseconds: 760), curve: Curves.easeInOut);
    final elapsed = DateTime.now().difference(startedAt);
    const minimumSplash = Duration(milliseconds: 2800);
    if (elapsed < minimumSplash) {
      await Future<void>.delayed(minimumSplash - elapsed);
    }
    if (!mounted) return;
    await _progress.animateTo(1,
      duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    if (!mounted) return;
    // Restore Android status and navigation bars before showing the main app.
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    if (!mounted) return;
    setState(() => _ready = true);
    _connectionMonitor?.cancel();
    _connectionMonitor = Timer.periodic(const Duration(seconds: 30), (_) async {
      final onlineNow = await _hasInternetAccess();
      if (mounted && onlineNow != _online) setState(() => _online = onlineNow);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectionMonitor?.cancel();
    _progress.dispose();
    _rings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences;
    if (_ready && !_online) {
      return MaterialApp(
        title: 'RIVAL',
        debugShowCheckedModeBanner: false,
        theme: CodmTheme.dark,
        home: CodmOfflineAccessScreen(
          checking: _checkingConnection,
          onRetry: _initialize,
        ),
      );
    }
    if (_ready && preferences != null) {
      return CodmStatsApp(preferences: preferences);
    }
    if (_connectionChecked && !_online) {
      return MaterialApp(
        title: 'RIVAL',
        debugShowCheckedModeBanner: false,
        theme: CodmTheme.dark,
        home: CodmOfflineAccessScreen(
          checking: _checkingConnection,
          onRetry: _initialize,
        ),
      );
    }
    return MaterialApp(
      title: 'RIVAL',
      debugShowCheckedModeBanner: false,
      theme: CodmTheme.dark,
      home: CodmStartupScreen(
        progress: _progress,
        rings: _rings,
        version: _appVersion,
      ),
    );
  }
}

class CodmOfflineAccessScreen extends StatelessWidget {
  const CodmOfflineAccessScreen({
    super.key, required this.checking, required this.onRetry,
  });
  final bool checking;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF010305),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                  color: Color(0xFF00CFFF), size: 58),
                const SizedBox(height: 20),
                const Text('INTERNET CONNECTION REQUIRED',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                const Text(
                  'Connect to the internet to access RIVAL. Offline access is disabled.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF91A9B8), fontSize: 13)),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: checking ? null : onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00CFFF),
                    foregroundColor: const Color(0xFF00131D),
                    minimumSize: const Size(190, 48)),
                  child: checking
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('RETRY CONNECTION',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class CodmStartupScreen extends StatelessWidget {
  const CodmStartupScreen({super.key, required this.progress, required this.rings, required this.version});
  final Animation<double> progress, rings;
  final String version;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF010305),
    body: AnimatedBuilder(
      animation: Listenable.merge([progress, rings]),
      builder: (context, _) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final p = progress.value.clamp(0.0, 1.0);
        return Stack(fit: StackFit.expand, children: [
          Positioned.fill(
            child: Image.asset(
              'assets/rival_loading_reference.webp',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
            ),
          ),
          // The reference artwork supplies every static element and the exact
          // approved layout. Only the sample percentage and bar fill are live.
          Positioned(
            left: w * .36,
            right: w * .36,
            // Center the live value in the clear gap below CARREGANDO...
            // and above the progress track in the 841x1870 reference.
            top: h * .758,
            height: h * .024,
            child: Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${(p * 100).round()}',
                      style: const TextStyle(
                        color: Color(0xFFDDE2E8),
                        shadows: [
                          Shadow(color: Color(0x667F8C9B), blurRadius: 3),
                        ],
                      ),
                    ),
                    const TextSpan(
                      text: '%',
                      style: TextStyle(
                        color: Color(0xFFDDE2E8),
                        shadows: [
                          Shadow(color: Color(0x667F8C9B), blurRadius: 3),
                        ],
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: w * .036,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          // Clear the progress fill baked into the reference artwork.
          // The original track outline and glow remain untouched.
          Positioned(
            left: w * .155,
            right: w * .158,
            top: h * .7973,
            height: h * .0033,
            child: const ColoredBox(color: Color(0xFF010305)),
          ),
          // Draw the single animated fill inside the original track.
          Positioned(
            left: w * .155,
            right: w * .158,
            top: h * .7973,
            height: h * .0033,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: p,
                  child: SizedBox.expand(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00AFCF),
                          Color(0xFF00E7F5),
                          Color(0xFFB5F6FF),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00DFFF).withValues(
                            alpha: .42 + rings.value * .2,
                          ),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    ),
  );
}


class CodmStatsApp extends StatelessWidget {
  const CodmStatsApp({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RIVAL',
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
  int _hudReplayVersion = 0;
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

  Future<bool> _deleteMatches(List<String> ids) async {
    if (ids.isEmpty) return true;
    final deletedIds = ids.toSet();
    final remaining = widget.repository.getAll()
        .where((record) => !deletedIds.contains(record.id))
        .toList();
    final ok = await widget.repository.replaceAll(remaining);
    if (!mounted) return false;
    if (ok) await _refresh();
    return ok;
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
      _HudReplayScope(
        version: _selectedIndex == 0 ? _hudReplayVersion : 0,
        child: MatchEntryScreen(
        strings: s, records: _records, onSave: _saveMatch,
        onSaveBatch: _saveMatchesBatch,
        onEdit: _updateMatch, onDelete: _deleteMatch,
        onDeleteAll: _deleteAllMatches,
        onDeleteMany: _deleteMatches,
      )),
      ProfileScreen(strings: s, name: _playerName, records: _records,
          animationVersion: _profileIntroVersion,
          onNameChanged: _setName, avatarId: _avatarId, onAvatarChanged: _setAvatar,
          language: _language, onLanguageChanged: _setLanguage,
          kdGoal: _kdGoal, onKdGoalChanged: _setKdGoal,
          onEditMatch: _updateMatch, onDeleteMatch: _deleteMatch),
      _HudReplayScope(
        version: _selectedIndex == 2 ? _hudReplayVersion : 0,
        child: AnalysisScreen(strings: s, records: _records, onEditMatch: _updateMatch),
      ),
      BackupScreen(strings: s, repository: widget.repository, onRestored: _afterBackupRestore),
      AboutScreen(strings: s),
    ];

    // Dimensão final aprovada no HTML: cabeçalho compacto de 64 px em mobile.
    final headerHeight = MediaQuery.sizeOf(context).width <= 600 ? 64.0 : 110.0;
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
            _hudReplayVersion++;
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

class _CardPressFeedback extends StatefulWidget {
  const _CardPressFeedback({required this.child});
  final Widget child;

  @override
  State<_CardPressFeedback> createState() => _CardPressFeedbackState();
}

class _CardPressFeedbackState extends State<_CardPressFeedback> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _setPressed(true),
    onPointerUp: (_) => _setPressed(false),
    onPointerCancel: (_) => _setPressed(false),
    child: AnimatedScale(
      scale: _pressed ? .99 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

class _HudReplayScope extends InheritedWidget {
  const _HudReplayScope({required this.version, required super.child});
  final int version;

  static int versionOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HudReplayScope>()?.version ?? 0;

  @override
  bool updateShouldNotify(_HudReplayScope oldWidget) => version != oldWidget.version;
}

class _HudIntro extends StatefulWidget {
  const _HudIntro({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 480),
    this.enabled = true,
  });
  final Widget child;
  final Duration delay;
  final Duration duration;
  final bool enabled;

  @override
  State<_HudIntro> createState() => _HudIntroState();
}

class _HudIntroState extends State<_HudIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(
    vsync: this, duration: widget.duration);
  int _scopeVersion = 0;
  bool _started = false;
  Timer? _entryDelayTimer;

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .0, end: 1.0).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _verticalOffset = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 26.0, end: -3.0).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: -3.0, end: 0.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .94, end: 1.018).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.018, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _brightness = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .72, end: 1.18).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.18, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);

  @override
  void initState() {
    super.initState();
    _startEntry();
  }

  void _startEntry() {
    _entryDelayTimer?.cancel();
    _entryDelayTimer = null;
    _entry.stop();
    _entry.value = 0;
    if (!widget.enabled) {
      _entry.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _entry.forward(from: 0);
    } else {
      _entryDelayTimer = Timer(widget.delay, () {
        _entryDelayTimer = null;
        if (mounted) _entry.forward(from: 0);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextVersion = _HudReplayScope.versionOf(context);
    if (_started && nextVersion != _scopeVersion && nextVersion > 0) {
      _startEntry();
    }
    _scopeVersion = nextVersion;
    _started = true;
  }

  @override
  void didUpdateWidget(covariant _HudIntro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.delay != widget.delay ||
        oldWidget.duration != widget.duration ||
        oldWidget.enabled != widget.enabled) {
      _entry.duration = widget.duration;
      _startEntry();
    }
  }

  @override
  void dispose() {
    _entryDelayTimer?.cancel();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _entry,
    child: widget.child,
    builder: (context, child) {
      final brightness = _brightness.value;
      final matrix = <double>[
        brightness, 0, 0, 0, 0,
        0, brightness, 0, 0, 0,
        0, 0, brightness, 0, 0,
        0, 0, 0, 1, 0,
      ];
      return Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _verticalOffset.value),
          child: Transform.scale(
            scale: _scale.value,
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(matrix),
              child: child,
            ),
          ),
        ),
      );
    },
  );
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
        borderRadius: BorderRadius.circular(10),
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
    // Reproduz as regras finais do HTML oficial: 64 px mobile e 110 px desktop.
    final height = width <= 600 ? 64.0 : 110.0;

    return SizedBox(
      key: const Key('codm-header'),
      height: height,
      width: double.infinity,
      child: Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Color(0xFF030A11)),
        Image.asset(
          'assets/RIVAL_header_banner_final.webp',
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fill,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const ColoredBox(
            color: Color(0xFF030A11),
          ),
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x22000000), Color(0x00000000), Color(0x44000000)],
        ))),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            key: const Key('codm-header-controls'),
            padding: const EdgeInsets.only(right: 6, bottom: 4),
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

enum _MetricIconKind { kills, deaths, assists, impact, accuracy }

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.kind, this.white = false, this.size = 16});
  final _MetricIconKind kind;
  final bool white;
  final double size;

  static const _png = <_MetricIconKind, String>{
    _MetricIconKind.kills: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAFNElEQVR42q2XS2xUZRiGn38unZYi4VbuGsGgSBDUREFXsKIGEWNCdCMaDBGjUTeuXJSNK0KiSQ3RlRs3asQEL7DCnRtIsFCQEnuhM3POmTOde6/Tc14Xc+Z0Sju9CH/SzZmv73f7v/f9fsNyj2SA+t+sXwBhjJYDZ5bpOBI48Rex8ZcaSGzJjo3xAA+AIW0BNpNgDWCoUiKKDSQDO5CiSwlk4QC6VM/YI6X1JHiVKkeI8AxiGxHiCEML0/hksOklo8tMcQFjhoNAIk0rtmALpCjGeNxUC+s5SYQPibGHdmACqDDJNAZhSDBNgjbagXFgggEM55nma7aasRBryecHRQG4ox3kdIGcREXCko2r78joTZI6SVpl0vKw9BGWjpLReVIapiRRkHB1mX49FVZiiZet5jynvWTUS1nC1hi2uikGYADD2oetCpZ8LB0Kv+f1OLbOYqlEWcJVH3k9Owt7Aee1KDPaia0+ihKWkrg6FtpcVRwpSlYvYquCLR9Hh5GiSPHQLq1OHPVTkrDVh6MnFq6EZJAipLSCjC5RlHB0j6L2NziOhFkM6wApVUjJZ0SdYYY1nFiQyPM46qciYetXBtQa2jTtu61PyMknqxK2XguA43OqNKjd5FUkJzGsA3NKXP+flA7jqkBeHiM6NX8r6hENajNJ/Rv0vTvMfP5qGQo6Tk7vhID3Z1avhKVzVCTSukFeq+fa1gHSOk1eIqkMST0ZtuX/nlrLDLZ2kFKaEYmM3mr0WQf3a7NKJyuAFv5gK3cDojJN+1b7Hl1gmgzXiHGeQWL8ziqgymGQCbSjoafD2oatu8HNP87DPrZepyRh6To3tbbOtDF+DNjQYwMxNjJKlQhbcHUInwQeBp8ptvIXME7ECC2iHX8SZTv7SbAa4WOYxONRKlSJso01bABynGnsv6WDuBpjSFNY8nAkHIm0PCrysXUWgCuKLUpirt6mrCpWgOFIpOQzrClclbFnpmYGLIrfoOzjgIcwmDDf4jIKXsanALSGvY5gmCYBGOIzGhQLDSYp0MIkceIYPibOVSZoqREKVYboBeCQmW6+XQSC02F+IanbRFiFB0SZYpq9JPgWnyrjlOupxhqE2QbSrGQ3Y0yy1vQ8wPgZjLkz69s97aCNVsYZpIpb/1zTasmwiSw+f9MKGI4EMxwLR205Y2iMQtquYRja6KQd8OnhGtkgSH/25cnqBDkJS1lKevqBiagrIKK8tpNUmoKEpXfn0nE9u6LWkdStQPu/maHThuzrtlcVJ6PPcfUF19U+LxXXadzSOcoSad2mqHXz2oYR2TpFXh5ZVcjqjTl6ULcb0HO4mgo0/2BTMXLUiasCBXm4er/5XlArd5Q+JXD0c6DjKRy9HAbR1SDHSb1EWiUsVXFmyXEkFKGCXsDRQBDkxYXluJGWU3oMRz0BdaZmLSQKFpJhHQg3IkedcxYSV0exNURJwlEveW1f2mpW3wtS2oWr64E0j+LoKzLaGdo52oetMpb8sAU1x7uw1Y2tUUoSGfUyoj3NSm+aVsIYn9t6nA6+xHCMBFDCJs5v+FwC2vHoBtqAz4hgE+MVqnSykg6qgLhIlU/ZZPoXW8+b83qfErj6AEe3yEtMSRQl0ppgSFMMqYqlKiWJSYmcREY3cHWaK2pd2jK62BwD9GgjWb2HpZ9w9A+GimQ0iqsKtkawdQNL35PVCVJaH17sroV7bpZEqzNPM4JlczNlOmjlEaL4TFCkBZctxr2vgos+zR724zQSYD7Ex2kjv4PXQM9m1tP8DCzvktXOf7d34v/MxvwuAAAAAElFTkSuQmCC',
    _MetricIconKind.deaths: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAEiUlEQVR42rWX24tVdRTHP79zzngfsQy0QiqswOwiJAZS+FBSD0VCEPVU1IuBT0VvwRRUhIV/gAVBEIWXHrIgkNKIisQQIsMSGXXmXPY+l7mrcznn08PZZzvjzJk53n6w2fC7rPv6rrUC17I0AK2vtRqEIDd9aQbNtDnLXi253FUyzxJCHYDY+wncSZ0ciylzidOEMJZYhxtvjX2JdrHbKHmAsgVipayUHCb2V4Z85WbYPKQmL/gWkRe5kDLOU/Q8RSe5oNSUmnvJuyxxVbiRmr9OxQaxEnuYos9xzvUUvIvYJ4j9krwNRpSKn0wL1usMOIDI9eQtMaBEfoUum/N+wd2UbFBynNhtM2hcowBN7Uu+w6hS9D9GXAPAcbvSjNAcPWb420WU/IWLSsG9nQiQWyDXG2iOiK10ITn20x2iJBsmZ2BAc2+CkgeRxwlsouJKQhhGQ7usmN88IUgfK4G1jBOoc3Jev2ogSy/jANwKdLcotXuysH+WMQVMkQUCixe8P8GKBCMnmGIKgHfbX8/Mq71mWM0odc7ShcDWxJSzNfqTDCFIlq0sQeQsa6jSY4b38PqCMPY1akpklSG3pmf7zCZB2LxX8TEiYwaVyF0AHDF3PVkQ0EDkCor+xqgSeYqK22fdrbmNov8wrJQ8wTlvaQbf/CxCR1gQQoPITeT4hsXcwxAXyXKIKY6TQRbxCBM8z0q6uUSRpexgeTiWvr0BFbBp4n43UfUINaWhTCrjyb+qDHmUgo9eDQCFDpnPrPU1n2OCp5B1ZFhCgzyL+JE+DrEpjM2omjNxZVaVXAiIMimhkg+RYwuXuI9RlpBjKRm+oI/v2TwNlI7bdQVIzWQ+DyjNDr6m2Z9k0P30O8ygMpGYXGXYP+gxh2bRQK+rLjNM3rdccdwuIld02m4106fqB1QcS8tv3rNU/J6ynzPiZ8Q+O80tu5j0BJGvpq5rxc4pb6PmAWr+TsUN7WOkqXkW7aLspwwljCN/JvZlRr2dnisetgQe8FumlNgLVN2Znve7mrKHGVTGNBV6zvattRn5NgNKQam6h7Ldc/aFmkkFqriByJNESuw4ZXdyxjVU/ImKJt3T+2kVbVv7z/sgkXHa3Vw+z7UtRK39ohspeZqaUnKAYiJQTYndPSu+5hQg9iNGlYJnOO261C2dYsWQ9xN7jH7r5J2i4CSxHyawnb2SeWZa8WlQtps628kgcJD7Qh9HmZ3Tc639iXa95IEBskiDSTI0kH5eDHWgTQq2tC/5MH2OUFbK7kBD2hN2kjm9rqLsD9SUvBP0O0BRqXqJsm/M6DHnFKDgMxStc96xjiG15dNeV1Hxu0T4ps+LbiHyv6SRHU+zYxbNlv+KvkRFOecIhTRfw4ICHDFHxa8ZTKK96p60DFfdSNl/KStVJ6n69HSeLUlafullKUMs5wxTRB0XqzvJEriDxdTJ8DGrw5scTfrJ1eEkF3kB+YtFDDGZdEn72/lx0M0Meu9VDqow4N3kfZqeZCBp7e9LsWUtBR/ojFhrIrr2yXnuGOtoWGm1Wdc2NWfbMuiZe6r+H7GJdwuWjGnuAAAAAElFTkSuQmCC',
    _MetricIconKind.assists: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAFbklEQVR42u2XW4hdZxXHf98+ZyZJkybp0HilSYsVa9IL2haLoUV8qPpQCsWKVAWLmKoP9fYgoeAEqfdKRUVE7EOsICTiS8ViwI4P3krSWkgrTUjMTGbOZZ99bnM9M+fMOT8fzj63SdKkor7ogsPZfPv71lrfWv//WmvD/2WjaGDKLBpd8X7NpL8IDRfZE6HZi767rPLLGd4ok0YcGVq/jNHsBRtfYYzr+CBwihBOoYEQvOBkd61N3WtYYg8RY2Sps4szhNBJdWYIoU3V3QTuYCfPAqtD50du1PU69gFaStU/kvNaNOKEY0yZ5YgZpswyacSM11DwIIknSVyjrCRWSPwNRe9Hu5cruJWiv0Wl6IERW8AgPEfM8JHQJvb7ZHiUNQJZXiWiBGQJiETpqRZNJtjJzTSBFn+nzQqBPUywi0WgyZ/I8AodbqXNXYwhcJhd4WE06kVpkIIH6YZtnBtpAYHTdHg7Y9xEB4iAJm06BCBiO7DMiwQO0uRFlmmynWuZ537aPMJm9rOV/awAy/yDdfawmbcxZZYQ1kcj0MvzeScY52/IDprs52oiGuzo7mGJLHfS5hBbeAttjrGFT7ItFC7Ax3knuJp30eCtjFNgkTk28RwwziK38o6QG8VWj3J57yC2Q8W/jCC5++4eyp5iRUn8JWW3p0zYxKRRSsOxizIDoOLvqSkl7x6xOQKKoh+npcQ+la53U5T4EBWXWFFKPoFmGSbXn92ygfMh/e861dX9I9aVnJ8ettk18IdUXYd9ZAA5CUAU1ql6N/Az2ozT4Mvs4kkgQiD2XuRhIq4jNkeHXxDCM336dQ31XDtJAGTfiE1CWjw0IvYZlpSa7+/fqOxPWVPm/FJ/7ZybqTpJyQ5NpeIqq0pFKfiV/g2Hi1Xee5hXEn/Xp7KGQS7O+AZizxJb57w39o2V/DkNO8z4CJqh6C2U/BVrSmydnJ+n4M3M+TkSF1lQSj42lI6uA9PeQGyFkjNM++YBDnobZr2NxCYlj/Oy2/ogLHgfdTsUbZL4V4ouoFL2JSruHwFawfsoW2dJiX0cDGkPiMh5FYnPU7HFjLcPcDCVAi32wzSVooeHGlJI0/Apap4iZ5uSM5T9LrFvGgFqT2I/QMUSK0rVbwGpDQNFn6KpFHxwaL2fo2/Sts2sXwTgZcdHesSUO5l2L3UnLmBP4u1U/FB/veb7KJtnVan6ZN/JvF+nZZu83xicHyj5Hm0l9jhVbxl4uJGz6cHTbkIjzrmZeZ+nYZuCj/b3zPseKk6zohQ9SuzT5F1kXSn51WEHumisupvEZ1lTar5K7G0jIdYwQO4GZ4oeoGqLslL0C0PpeC+xOSrKvFJ2msRDxG4bbdW9hxNeRZzSruw5Eu+8wIluUXkjdR+j5Lv7xhI/Q9UmZTuUhpwo+zQLtpn1EKUU/ZcYMKL+jUr+kIZS9RxF7+o70UtXxY+iUvMM1TRSPScqrlJUCn6Nog9RME/JNnn3pnrGLj2kmBYkzVL2CVaVsvmh+t09XHMnOY/SUCqepuK+vo6iPyaxQ01paQrE76DZPqZeU4bzXPLbNJSaeQppdTyR1vaqO4g9xoKSeJK870yR/gMWlDmfI/YnVP3EAMRXOhNq4EhaSmMfZzmddmZTqr3k1jTkByjbpqwUnCP21xTskLjMQhryK5gLX9uJblgnWVQSa+R9IH2/hZxHqSlzHqdshRVl3hmKfizdM37J9vy6Ru4upQ6yqORtUfQwBY+ls8FZCl5P4k3E3stZd//rt76cE4mfpe4sDWVRqfoC8ylLLjbgXoGE1/F9EAihQ8Hrkb1ErNHgBW4I9aFK2e34vbH8P/DVlLlk/fgvfrpFaafM/Pvy/L8s/wQOUC08StOkgAAAAABJRU5ErkJggg==',
    _MetricIconKind.impact: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAD9ElEQVR42r2WXYhUdRjGf2dmFl3XMAQ/6EOj7OMiK5BugqC0G8ughIwgs6DLLroIAwu8sC/LIgi86cKrwA8IM+qmYG9EiFZIKqqNVRp3z5lzZnZmd11rdmZnfl3M7HGyXTWb2ffucM75v+/zPs//fd6AboUGQGbuiSBosqgRzFvQIsReM61kBiRuY9zXKHrP4iTXIE1ecj9lm/yllBym4m297UQreYZBc8Qe4E8lcoxRf2RKid3e/i7bW+SJB7iolCwQ+wKxv5BY4ax396YDc8iPmqXgB0wrRSsU3Uzep6kpkccvFdkT5EDB95lWxi0SuQ2A0CPMKGO+3P32dyJPfI9pJbZM6OMA/OEdhMbEjvO7G9r/ZLqbvIV8PxeUcUskbk2vYuhOZpTIz9Ecmk079r/omEuuGcJ28sQK532i/b4PDSh6mJoSu/OKM+OyyF3DeA0IgiaRb7Oc3dQoA7u4NfiKIfsIgjoFb6fJFkqUaDJC2XXMkAWkCiwjR5Vx1geV60EeEPkWU0riBKM+2X6fS0VW8kUuKmNWiSwTOUHkBKGTRE4x6iQTniH2ocu1kbsG5PsY4A3qVKjzErcEX6I5gmA2PajJGZqcJMdqsjTbdiQBGWCaOutYyn3U2QWcmsc5/oU8SwCMuY9JJXGSvE+lyOeLo/aTdyXnvJGyKxh2FT84QOSzlIwo2yDxuatfzzlUoXuZUsadJEzHal8qyE5BXa7wueeSj5FYYloJfYejZlNa50U+52wF32RCKZmkQ+bqogkIgCH7AEh8mJIhF5XYDxcay0FHC7PsCBoUfZ6AQ8wyTY13qXMcuYEMs/S1v82QZZYZvuNXdgSNDhBZgqBB3gfp5xgDrGeag+R5lU002ouKLMBhi5fYT6kro84QeYGCEtpgzCaRDSKbnLdGwSoTvp4iG2xrI/JeYoepKomH+NolVzKlS4J6hlZldQ5SZTVLWJOuV5fYzpCjRpO1DLCBGhsBOE2OR4M6iXchh7mROylzjJhX2EoNzfzHFc0Mp+xn2CUMupRBl3LKfoZcxpDLCP2iLaztKbIx1xE5RFWJPcGIK67Pjm2LaaExes4HSKwSOcI51wKQ92YSTzKjxH5L3pX/oLUrMXdYwT00lNBPAJhyFbHfMKMknqToTd11ws42tgbLEBWl4BZ+cjmxJ6gqBU9Tdj1AKsguFpBpK3wzE0rB7xl2FZGftS3453QT7iryzvvdKuBjZm0Su5vYj6grRX+j4MbeLqAAI66h6DCxZQoeYVIpmid0U++Sdx6cuJXYBmetECvjhh322qPknZzG3k/FuL2ChxTc0hvBXYmG8z5C2T2UU84zLFosZLmLGi0/z3YT+d8F9heBAdtFYQAAAABJRU5ErkJggg==',
    _MetricIconKind.accuracy: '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',
  };

  @override
  Widget build(BuildContext context) => Image.memory(
    base64Decode(_png[kind]!),
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    color: white ? Colors.white : null,
    colorBlendMode: white ? BlendMode.srcIn : null,
  );
}


const Map<_MetricIconKind, String> _officialMetricPng = {
  _MetricIconKind.kills: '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',
  _MetricIconKind.deaths: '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',
  _MetricIconKind.assists: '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',
  _MetricIconKind.impact: 'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAE5UlEQVR42u1bT2vbSBR/o1EM8mZBqOAPkMJeeix78KGwUJseelhCcQu5pzkUem0vS1r6DQxZ2O7dsA1pKbQH07oUesipX6CH/QCFCMF2PZBInj3YE8ajGWkkzUjy0gETW55I83vv9968P2OA76OlgwLyz+JtoG8xu+SfxdumH4Pahts/i7ejK+63LLDRFfebqec5bQPP/w1O6bmKHTwzNp4BKm1HHhytzSPwwDQTWimAyEW74MEf0rn/0J5JIbTCBKKPr4kOeMaKvQDP/zdOkLf3v28497LAy1iw0QzYeXPRYe+V4GN6bHMNbpNaD/NoT+AAAAG4MLIlEKcp8KAB3o/pK9iig7XrF+j9cIbJRu4CRcHLvjdp/7UyoLDmASClfQv+wGkteNng6L+xPkAXfOSiXXDRaE2QMX31uRvjjRCAGNfngd/5tPiLfRw9lgQ6K/qHfdSJAvdfUwkRaivtox/RV3HeaOpM3t1MPJPZIGqrzYsCMO39rZlAWfAMVHBKz8UskPf+UTA16gRR2zSvoj+bb1L7RhlQBXweqMytUeFwaxeAVkqrAM9nhFn0ZyDFlygE2XuryZDuViezef5/wz7qiHs/XKD3ABQAAIYzTF7chcXVN/HW9bmbvLgLi/v7gJ7/uZxwf39p0lvPASaabEBN0z5XeAQOSq1NtrVKTM1t2uaZCfTGmESPkkFKJxoFEqlJxjDga4i9MSaRKR9QeqsLpsS0F1cbNxpFHhyxyvKXpygx4gR/OqS4KHjmIP3wlqe67+AJ0KW9mxVC2EedrB0CNUH71Dg5wf4vv3qX9xTT4AKAi9YPizlBcaEZiQ2TvI4ARMH2xpjEP8c47KNOcErP2V9+Dn9/ZUE1psc7H+g+m1taAEU0L4LXsfmqPb/Ig6M87avW4pim/TJdXTo7XYfH5oov2bzh7CVJrUcCXtw+VWtBTYW3pcbhoeM//K1rcj2O9TKWoZgdAGB07RoyrQxkEjxzWPx7/ppOZGYj3C4VCq89UExPC2peNfYCPP8doYVp8NHH1wTu3ElKZ4NrDxSzs9X2clm3rzAmYdK3LATfXHM1IcurcfZxc51QyHdXa/120m6d5pbBWZmitJphyPFt0cBlwsCqN+JldU30vNjpkcToF5IfxD5kmGNNj8bhM2dhDSwB7AZ5PwqRbVduqRie7v3g6TBd8laBLywdUBQ8A6UYngQO28EmYdKNgSuoGr5UMsXN7eUxZm0PfYj+85fFBUF6jI7X1ivG9AD4KpgTQ7aSqXnIZkCdhaeKyWljYR53RYzxPxQuczxjOXpKi4PlnWHOCRoulkkaHtGago/kVWzaiOaoqVIh5etWc3qoJVGFA2EcdnVMeuuBtDOvNUXmjoxx4GzUGa6FwcErPZclS3imQOsHbzwUy6K+K7+sED2DxoGRWny/7YGQ9wK0wgNn/cIaJiv4mqzmtNYF3NxNPGvoaqCu2VgC53l+V1tZVUbYtALbo3hgTaRlNk/Z1gjfqBBkDvj5M9Opx4rkf2sxvF8wxYPxsnkn/DM37Z/E2oNUxkJqHlVNiquguy+HVTX3jAsjNABU2bzKza5UALpnAvifwQOwSNQncqgnw+QDf228beOv1gBQjgikBuL1oyuHVO05OsCgQGz9+/j4qjv8AotAR5FsG5TIAAAAASUVORK5CYII=',
  _MetricIconKind.accuracy: 'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAJfUlEQVR42u1bQWgcVxKt6pEttTIT0dGYYFhB5uCLMfgk0Mlh9qDLbrIghMHRIQgddJIxOvgUjCNy2oMxOycdjHcPyhwiBInxxYSI1UkgMBjEXvYwARmssBZC0mha8kz334Oneqt/1+/+M9Pxblh/GCxZf/r/ql/16v2qaoD34/974Lta6OoVVXi1okbPppSTNm9kG0Oa41cKR79pBXj1sKQLPLKNIf1c3IFz+rk5CcP0s/6dcg39vQfOm9+EAiaWw4uvl5SrCxydqgszWc9wfdjgiuIKqUw7zX/8E4P/OQXw0+ZC+y7MwKi6AUNwHS7gNauHtdUudOAFAAC0cIsUwhWRl3vkogC3EYxx/42EdnEuF+221S4cY01XRB6ugXme+mFVzcKHasn6pPsZvlpzD/BOXmCJeZz6YVXN9nTi3MRpDMF1AAAr5XUtwtvE9UGVgAML/4fwL5mC+2oNWrhFAKdHAx3orHGjaw2DRAvsx+QjXx9XD43Ca35b3IHz5iQMm3gAPfOLb5yTR48wpGiSiSeaNfxqIXNiObzoNoIxrx6WYD+Yh1bnObSDN4lPq/Mc9oN5rx6Wrl5RBbcRjPGPjXXxjwKFE8vhRdgP5uG481hcsx28oTXdRjA2sRxezNUCEv4+DqvixANY9DZxfeZHPP32q7AkmaVEjnQr4P7M1wYAsFm/F1zAXIRvq133F6yWa+gTCZKE0H3/8j1sAQCcfKYKnA1GAnxSOAYExZ/xxTfOybdfhSWj+zElDKwA3WT9j9VmApQMYUkXurgD55FyUtggZ4GxEHvLObEG4B6UgNan/6fw75Lw3lPntm5yotnaskEKkS3c8jZxPWYR2vPLNfT37oerCSV0LXIg1kgg5NXDkgg+x53HBDr8tGPfywKurA8DVB1IY4DXw/56UkAkhLAx/eH0O/07kOAZilhYeGsRtL5RCew7PbkAj/cJ0xfMKzbflg631W7sdxsGyHybogsXLoFR/bpC6unvB/MLC8qhhRMmn3aSx53HsB/Mc3OOWRK5jIljGOJ99LO0PnMFa7YXbUjfyHHnMREiK2Wx79Em6fuSAhYWlEPkKfV5Gi7E9iG4QuyQBjn9mI9rrC3Nd3WhTUyNz4kUYbIGzb9je+sBC8z5uQ/Vkh7yyjX0KbaSNke2MfQ/VpsmcuRt4jonR36lcNSchGGd8nr1sER/L9fQbzwLiwAA3vfOp+CrNWl/FB7dRjDmVwpHhA2J+dpcowLcRjAWAZkOSi3c0vN2ERnR5zLwIYUROeIx/GbFOalMO83KtNM8m3qLK149LO09cN4QYJ1NKcd76txOCHUBr/nj6qF+q6S9Jua6MCPNRVEBOsNqq13ve+dTfvoROfkd/Cthyi/hks7r6dnECCU2yImPFcp31+JsMZJBj16MtBmjQXRCOpDsB/ORT2YADvd5SoeT32fyg26U4JjRK8q7jWDsS1BOYp1W5znHl1QAykJdY5RgBImHKKsQmQFaaWtycKUrtAnEdWaYyNknTLOtdl0fNs6mlFOZdpqxebrvszQXN9/UK6w0xmH1sKpmR7Yx5JutTDtNOMaa5N8AAK+XlOtXCkcf1VWRMk8xHBdwwMncTAde0Jey8vHuAd7R0XZkG8NEROGpMgnhDcj9akWNSoLp12wC6ATbFEZSAaPqhtUp6fPYYn6lcDSyjWG5hr4YUdpq130Jl7ynzm3vqXPbfQmXRJR3YaZcQ5+eaRTMtGc98SrMc2xk/fwWnvZiKbEkp6Ao9xesUpQgodwDvCMJxkOvUbABRrYCWrj107IaShQvKY3NBq/1RRkefV5XUZwfRATGQjB9jVhKPWteXwrIKFymDdNc4+Z0AjME1/VnlJ7IONTLvnpWAOXuJMAxKSqaJxRAaB4PSc1JGE64SwdeEAbQeLWiRrPcT9qLlQLEkxlVN0yL9oUdF/DaYVXNlmvol2voj2xjeLPinBxW1WwitdXCLdOJ9zv0w3QSWtPN0NaEXZzTw9YPdfUBr9zwOL93P1zdu6vmDqtq9m/HwSOJJ7g+bNCliNibCX/Eoc9r4ZZ+mI7NQ3T/MilKClvlGvpwAIuSwmAcVmEcVk2ZXSJefqVwRIoQCRjbC90FzqaUY5Nlcnhd7WxKOQmiwW5SdAUW5xnC1usl5XqbuG4kPAaC5G3iOgkdwxQhlvO9+D9vnRZ34Fy6bEl1SYdT1+iPAoO6fA9b/CY1so1hQigX5ziF9SuFoz/uvL3qildak/B0a/t565TXGM6mlJOwFl+t8bDqfnLjg9ITDExEjbhHugsIDIr7Di0o+jejvW4jGPvuJgY0P8b62mo39vHVmvsSLk3cdxYjxletdjil9sfVw7TQSTjxakWNSvyDu1Qu6bC0nLx+peXPv3pFFfjtUiqk8oKszVWYvp+WzJXSYo5EKLxNXNfdQNJ+cxKGRStwcW7vrpojQKRFCRgbz8JidMrdNRvPwuLINobEDr16WHq9pNxyDf29u2pOjBJsbbqoFXfgXKTf3RutVVLUpHE9u5p51++eUC8VGt0yjM/WEi+xNXpIjaOpKCKmu4S0kjGNphVPyzX00xokdJaZ2oAh1CTT9kFpM8n/0WQFRqEOYJHCCUfozHaZbpuM68MGuUZzEoY5qYqyx2mdJ0z4RB5QSrz4am3ivrNIyRKr0lhWuYkSpGJpLKtniFV/E3d1i54g6eTTKthpp99/eUyovMZygb3k//rIE+pRIi1B21NZzKgEy4fryclcKsSsrKZninutYA/UISJ2hxzA4sSfcU1viyGfzASzDEaoN0lQrYBcLjVEWpq+dY+Q78KMmNk1NCZx34wVQ3iMJrbGmScDSh41xO4Qg/C5tciIJTNpQQ2cpJ4e+v/Pb+HpT8tqiAtH1nL5HrZOPlMF3m1ubLtJ6Q8iq8ylS8y6U4zFe0kAqTApcQCqPxCz4zdQerZNhxg/hFyGdSNEtwFCL4n3gsT6d7+EbkNGxrrS/SMXCzBagqkVhrXJEunhVmEzEtiR1nbTR4NkXwqQzDgT4RkDJKF+/wA7O1cAeYPk5XvYoiu39TsHWo9iP2Y/cLt8hMa2jVHsTRCxamP7ZskAp56LAnQlWJlqHkMD20HBDvMAR169bTwLi7kroms5ekvuf/2VGZMiOInp66Up7dLk+rBBytV5xqAj99fmdOJD4JZ4bU7P2vDUNgPM2DX5rysn8PXXYZ77facvTpJQVO2hKFB6ggGPCHrS5Nd8g/SdvTprwwTfldDvx/vxn/FvAoPm1HWjM+IAAAAASUVORK5CYII=',
};

class _OfficialMetricIcon extends StatelessWidget {
  const _OfficialMetricIcon({required this.kind, this.size = 16, this.white = false});
  final _MetricIconKind kind;
  final double size;
  final bool white;

  @override
  Widget build(BuildContext context) {
    // O PNG de Impacto no pacote Base64 legado está truncado. Até substituir
    // o arquivo binário pela fonte íntegra, reutiliza o ícone vetorial/PNG
    // legado já validado, sem interromper a renderização dos demais quatro.
    if (kind == _MetricIconKind.impact) {
      return _MetricIcon(kind: kind, white: white, size: size);
    }
    final icon = Image.memory(
      base64Decode(_officialMetricPng[kind]!),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
    );
    return white
        ? ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            child: icon,
          )
        : icon;
  }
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
    this.onDeleteMany,
  });
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onSave;
  final Future<bool> Function(List<MatchRecord>) onSaveBatch;
  final Future<void> Function(MatchRecord) onEdit;
  final Future<void> Function(String) onDelete;
  final Future<bool> Function() onDeleteAll;
  final Future<bool> Function(List<String>)? onDeleteMany;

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
    'NÃO IDENTIFICADO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS','MELTDOWN',
    'HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL',
  ];

  final _historySearchController = TextEditingController();
  final Map<String, int> _historyVisibleCounts = {};

  @override
  void dispose() {
    _score.dispose(); _kills.dispose(); _deaths.dispose(); _assists.dispose();
    _accuracy.dispose(); _impact.dispose(); _historySearchController.dispose(); super.dispose();
  }

  String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  String _modeForMap(String map) => MatchRecord.modeForMap(map);

  Future<void> _editHistoryMatch(MatchRecord record) async {
    final edited = await _showProfileMatchEditor(
      context, widget.strings, record, showMetricIcons: true);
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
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

  Future<void> _deleteHistoryMonth(String monthKey) async {
    // Always delete every record from the selected calendar month, even if
    // the history search field is currently filtering the visible cards.
    final monthRecords = widget.records.where((record) {
      final key = '${record.date.year.toString().padLeft(4, '0')}-'
          '${record.date.month.toString().padLeft(2, '0')}';
      return key == monthKey;
    }).toList();
    if (monthRecords.isEmpty) return;
    final monthLabel = _historyMonthLabel(monthKey, widget.strings.language);
    final count = monthRecords.length;
    final confirmationText = widget.strings.language == 'en'
        ? 'Delete all $count matches from $monthLabel? This action cannot be undone.'
        : widget.strings.language == 'es'
            ? '¿Eliminar las $count partidas de $monthLabel? Esta acción no se puede deshacer.'
            : 'Excluir as $count partidas de $monthLabel? Esta ação não pode ser desfeita.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('confirmDelete')),
        content: Text(confirmationText),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            key: const Key('history-month-delete-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: CodmColors.loss,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ids = monthRecords.map((record) => record.id).toList();
    var ok = true;
    if (widget.onDeleteMany != null) {
      ok = await widget.onDeleteMany!(ids);
    } else {
      for (final id in ids) {
        await widget.onDelete(id);
      }
    }
    if (!mounted) return;
    final message = widget.strings.language == 'en'
        ? (ok ? '$count matches deleted from $monthLabel.' : 'Could not delete this month.')
        : widget.strings.language == 'es'
            ? (ok ? 'Se eliminaron $count partidas de $monthLabel.' : 'No se pudo eliminar este mes.')
            : (ok ? '$count partidas de $monthLabel excluídas.' : 'Não foi possível excluir este mês.');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
    ));
  }

  Future<void> _deleteAllHistory() async {
    if (widget.records.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('deleteAllTitle')),
        content: Text(widget.strings('deleteAllWarning')),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('deleteAll')),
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
    if (_map.isEmpty || _map == 'DESCONHECIDO' || _map == 'NÃO IDENTIFICADO') missing.add('map');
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

  Widget _manualGroup(IconData icon, String title, Widget child) => Container(
    key: ValueKey('manual-group-$title'),
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFF04111D),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFF10445D), width: 1),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Icon(icon, color: CodmColors.accent, size: 19),
        const SizedBox(width: 7),
        Expanded(child: Text(title,
          softWrap: true,
          style: const TextStyle(color: Colors.white,
            fontSize: 11, height: 1.15, fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 5),
      const Divider(color: CodmColors.accent, thickness: 1, height: 1),
      const SizedBox(height: 7),
      child,
    ]),
  );

  Widget _manualField(TextEditingController controller, String label,
      {String? hint, Key? key}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FieldLabel(label),
      TextField(
        key: key,
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: CodmColors.line.withValues(alpha:.9)),
          ),
        ),
      ),
    ],
  );

  Widget _manualMetricField(TextEditingController controller, String label,
      Color accent, {String? hint, Key? key}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFF071B2A),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF10445D)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _OfficialMetricIcon(
          kind: label == widget.strings('kills') ? _MetricIconKind.kills
            : label == widget.strings('deaths') ? _MetricIconKind.deaths
            : label == widget.strings('assists') ? _MetricIconKind.assists
            : label == widget.strings('impact') ? _MetricIconKind.impact
            : _MetricIconKind.accuracy,
          size: 16,
          white: true,
        ),
        const SizedBox(width: 4),
        Flexible(child: Text(label,
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CodmColors.muted,
            fontSize: 8, height: 1.05, fontWeight: FontWeight.w800))),
      ]),
      SizedBox(
        height: 38,
        child: TextField(
          key: key,
          controller: controller,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: const TextInputType.numberWithOptions(decimal:true),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
          decoration: InputDecoration(
            hintText: hint,
            isDense: false,
            filled: true,
            fillColor: const Color(0xFF0B2230),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1B5269), width: 1)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1B5269), width: 1)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: accent, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
        ),
      ),
    ]),
  );

  Widget _manualOutcomeButton(String value, String label, bool isWin) {
    final selected = _outcome == value;
    final color = isWin ? const Color(0xFF00C853) : const Color(0xFFFF416C);
    return InkWell(
      key: Key(isWin ? 'manual-entry-result-win' : 'manual-entry-result-loss'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _outcome = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha:.14) : const Color(0xFF071522),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : color.withValues(alpha:.55), width: selected ? 1.6 : 1),
        ),
        child: Row(children: [
          Icon(isWin ? Icons.emoji_events : Icons.dangerous, color: color, size: 17),
          const SizedBox(width: 5),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: selected ? color : Colors.white,
              fontSize: 11, fontWeight: FontWeight.w900))),
          Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? color : CodmColors.muted, size: 16),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return ListView(padding: const EdgeInsets.all(11), children: [
      _SectionTitle(s('matches'), sectionKey: 'matches'),
      const SizedBox(height: 7),

      MatchBatchQueue(
        strings: s,
        onSave: widget.onSave,
        onSaveBatch: widget.onSaveBatch,
        metricIconBuilder: (kind, size) => _OfficialMetricIcon(
          kind: switch (kind) {
            'kills' => _MetricIconKind.kills,
            'deaths' => _MetricIconKind.deaths,
            'assists' => _MetricIconKind.assists,
            'impact' => _MetricIconKind.impact,
            'accuracy' => _MetricIconKind.accuracy,
            _ => _MetricIconKind.kills,
          },
          size: size,
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 1),
        child: Row(children: [
          const Icon(Icons.assignment_add, color: CodmColors.accent, size: 24),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s('manualEntryTitle'), style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900,
            )),
            Text(s('manualEntrySubtitle'), style: const TextStyle(
              color: CodmColors.muted, fontSize: 11, fontWeight: FontWeight.w600,
            )),
          ])),
        ]),
      ),
      Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _manualGroup(Icons.sports_esports, s('matchInformation'), Column(
            children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _FieldLabel(s('date')),
                  SizedBox(height: 42, child: FilledButton.icon(
                    key: const Key('manual-entry-date'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0B1D35),
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final value = await showDatePicker(
                        context: context, initialDate: _date ?? DateTime.now(),
                        firstDate: DateTime(2018), lastDate: DateTime.now(),
                        builder: (pickerContext, child) => Theme(
                          data: Theme.of(pickerContext).copyWith(
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                                foregroundColor: Colors.white,
                                textStyle: const TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (value != null) setState(() => _date = value);
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(_date == null ? s('chooseDate') : _dateText(_date!)),
                  )),
                ])),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _FieldLabel(s('map')),
                  SizedBox(height: 42, child: DropdownButtonFormField<String>(
                    key: const Key('manual-entry-map'),
                    isExpanded: true,
                    initialValue: _map.isEmpty ? null : _map,
                    dropdownColor: CodmColors.panel2,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: CodmColors.line.withValues(alpha:.9)),
                      ),
                    ),
                    items: _maps.map((m) => DropdownMenuItem(value: m,
                      child: Text(_mapDisplayName(m, s('unknownMap')),
                        overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                    )).toList(),
                    onChanged: (v) { if (v != null) setState(() => _map = v); },
                  )),
                ])),
              ]),
              const SizedBox(height: 3),
              _manualField(_score, s('score'), hint: '250-200', key: const Key('manual-entry-score')),
            ],
          )),
          const SizedBox(height: 7),
          _manualGroup(Icons.bar_chart_rounded, s('playerPerformance'), Row(children: [
            Expanded(child: _manualMetricField(_kills, s('kills'), const Color(0xFF00E676),
              key: const Key('manual-entry-kills'))),
            const SizedBox(width: 6),
            Expanded(child: _manualMetricField(_deaths, s('deaths'), const Color(0xFFFF416C),
              key: const Key('manual-entry-deaths'))),
            const SizedBox(width: 8),
            Expanded(child: _manualMetricField(_assists, s('assists'), CodmColors.accent,
              key: const Key('manual-entry-assists'))),
          ])),
          const SizedBox(height: 10),
          _manualGroup(Icons.track_changes, s('matchStatistics'), Row(children: [
            Expanded(child: _manualMetricField(_impact, s('impact'), CodmColors.accent,
              key: const Key('manual-entry-impact'))),
            const SizedBox(width: 7),
            Expanded(child: _manualMetricField(_accuracy, s('accuracy'), CodmColors.accent,
              hint: '20.9', key: const Key('manual-entry-accuracy'))),
          ])),
          const SizedBox(height: 10),
          _manualGroup(Icons.flag_rounded, s('result'), Row(children: [
            Expanded(child: _manualOutcomeButton('VITÓRIA', s('win'), true)),
            const SizedBox(width: 9),
            Expanded(child: _manualOutcomeButton('DERROTA', s('loss'), false)),
          ])),
          const SizedBox(height: 9),
          SizedBox(height: 48, child: OutlinedButton.icon(
            key: const Key('manual-entry-save'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFF020B15),
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF15506A), width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
            ),
            onPressed: _save,
            icon: const Icon(Icons.save_outlined, color: CodmColors.accent, size: 19),
            label: Text(s('save')),
          )),
          const SizedBox(height: 8),
          Text(s('required'), style: const TextStyle(color: CodmColors.muted, fontSize: 10)),
        ],
      )),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: _SectionTitle(s('history'), sectionKey: 'history')),
        if (widget.records.isNotEmpty)
          TextButton.icon(
            key: const Key('history-delete-all'),
            onPressed: _deleteAllHistory,
            style: TextButton.styleFrom(foregroundColor: CodmColors.loss,
              visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 7)),
            icon: const Icon(Icons.delete_sweep_outlined, size: 17),
            label: Text(s('deleteAll'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
          ),
      ]),
      const SizedBox(height: 8),
      if (widget.records.isNotEmpty)
        Padding(padding: const EdgeInsets.only(bottom: 9), child: TextField(
          key: const Key('history-search'), controller: _historySearchController,
          onChanged: (_) => setState(() => _historyVisibleCounts.clear()),
          style: const TextStyle(color: CodmColors.text, fontSize: 12),
          decoration: InputDecoration(
            hintText: s.language == 'en' ? 'SEARCH MAP, MODE OR RESULT' : s.language == 'es' ? 'BUSCAR MAPA, MODO O RESULTADO' : 'BUSCAR MAPA, MODO OU RESULTADO',
            prefixIcon: const Icon(Icons.search, color: CodmColors.accent, size: 18), isDense: true, filled: true, fillColor: CodmColors.panel,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CodmColors.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CodmColors.line)),
          ),
        )),
      if (widget.records.isEmpty)
        _Panel(child: Text(s('noMatches'), style: const TextStyle(color: CodmColors.muted)))
      else ..._buildHistoryGroups(context, s),
    ]);
  }

  List<Widget> _buildHistoryGroups(BuildContext context, AppStrings s) {
    final query = _historySearchController.text.trim().toLowerCase();
    final ordered = widget.records.where((record) => query.isEmpty ||
      record.map.toLowerCase().contains(query) ||
      record.mode.toLowerCase().contains(query) ||
      record.outcome.toLowerCase().contains(query) ||
      record.score.toLowerCase().contains(query)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final groups = <String, List<MatchRecord>>{};
    for (final record in ordered) {
      final monthKey = '${record.date.year.toString().padLeft(4, '0')}-${record.date.month.toString().padLeft(2, '0')}';
      groups.putIfAbsent(monthKey, () => <MatchRecord>[]).add(record);
    }
    final monthKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    if (groups.isEmpty) {
      return [_Panel(child: Text(
        s.language == 'en' ? 'NO MATCHES FOUND' : s.language == 'es' ? 'NO SE ENCONTRARON PARTIDAS' : 'NENHUMA PARTIDA ENCONTRADA',
        style: const TextStyle(color: CodmColors.muted)))];
    }
    return [
      for (var groupIndex = 0; groupIndex < monthKeys.length; groupIndex++)
        _Panel(
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: PageStorageKey<String>('history-month-${monthKeys[groupIndex]}'),
                initiallyExpanded: groupIndex == 0,
                tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
                childrenPadding: const EdgeInsets.fromLTRB(13, 0, 13, 14),
                leading: const Icon(Icons.calendar_month, color: CodmColors.accent, size: 17),
                title: Text(_historyMonthLabel(monthKeys[groupIndex], s.language),
                  style: const TextStyle(color: CodmColors.text, fontSize: 11, fontWeight: FontWeight.w900)),
                subtitle: Text('${groups[monthKeys[groupIndex]]!.length} ${s('matches').toLowerCase()}',
                  style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MatchActionButton(
                      key: Key('history-month-delete-${monthKeys[groupIndex]}'),
                      tooltip: s.language == 'en' ? 'DELETE MONTH'
                          : s.language == 'es' ? 'ELIMINAR MES' : 'EXCLUIR MÊS',
                      onPressed: () {
                        _deleteHistoryMonth(monthKeys[groupIndex]);
                      },
                      icon: Icons.delete_rounded,
                      color: CodmColors.loss,
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.expand_more, color: CodmColors.muted, size: 20),
                  ],
                ),
                children: [
                  for (var index = 0; index < (groups[monthKeys[groupIndex]]!.length < (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30) ? groups[monthKeys[groupIndex]]!.length : (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30)); index++)
                    _AnalysisMatchCard(
                      key: Key('history-card-${groups[monthKeys[groupIndex]]![index].id}'),
                      record: groups[monthKeys[groupIndex]]![index],
                      strings: s,
                      won: RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY', caseSensitive: false)
                        .hasMatch(groups[monthKeys[groupIndex]]![index].outcome),
                      keyPrefix: 'history',
                      entryDelay: Duration(milliseconds: index * 70),
                      entryDuration: const Duration(milliseconds: 640),
                      animateEntry: index < 8,
                      onEdit: () => _editHistoryMatch(groups[monthKeys[groupIndex]]![index]),
                      onDelete: () => _deleteHistoryMatch(groups[monthKeys[groupIndex]]![index]),
                    ),
                  if (groups[monthKeys[groupIndex]]!.length > (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30))
                    Padding(padding: const EdgeInsets.only(top: 7), child: OutlinedButton.icon(
                      key: Key('history-load-more-${monthKeys[groupIndex]}'),
                      onPressed: () => setState(() => _historyVisibleCounts[monthKeys[groupIndex]] = (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30) + 30),
                      icon: const Icon(Icons.expand_more, size: 17),
                      label: Text(s.language == 'en' ? 'LOAD 30 MORE' : s.language == 'es' ? 'CARGAR 30 MÁS' : 'CARREGAR MAIS 30'),
                      style: OutlinedButton.styleFrom(foregroundColor: CodmColors.accent, side: const BorderSide(color: CodmColors.line)),
                    )),
                ],
              ),
            ),
          ),
        ),
    ];
  }
}

String _historyMonthLabel(String key, String language) {
  final parts = key.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  const pt = ['JANEIRO','FEVEREIRO','MARÇO','ABRIL','MAIO','JUNHO','JULHO','AGOSTO','SETEMBRO','OUTUBRO','NOVEMBRO','DEZEMBRO'];
  const en = ['JANUARY','FEBRUARY','MARCH','APRIL','MAY','JUNE','JULY','AUGUST','SEPTEMBER','OCTOBER','NOVEMBER','DECEMBER'];
  const es = ['ENERO','FEBRERO','MARZO','ABRIL','MAYO','JUNIO','JULIO','AGOSTO','SEPTIEMBRE','OCTUBRE','NOVIEMBRE','DICIEMBRE'];
  final names = language == 'en' ? en : language == 'es' ? es : pt;
  return '${names[month - 1]} $year';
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
    // Taxa de vitórias: abaixo de 50% = vermelho; exatamente 50% = amarelo; acima de 50% = verde.
    final winRateColor = roundedRate < 50
        ? CodmColors.indicatorBad
        : roundedRate == 50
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
                  value: ((kd ?? 0) / 2).clamp(0.0, 1.0), label: strings('kd'),
                  display: CodmStatsCalculator.formatKd(kd ?? 0), color: kdColor),
              const SizedBox(width: 18),
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-impact'),
                  value: (impactKd / 2).clamp(0.0, 1.0), label: strings('impactKd'),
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
                ('0.00–1.29', CodmColors.indicatorBad),
                ('1.30–1.49', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.50 OR HIGHER' : strings.language == 'es' ? '1.50 O MÁS' : '1.50 OU MAIS', CodmColors.indicatorGood),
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
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(ctx), child: Text(strings('cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(ctx, controller.text), child: Text(strings('saveName')),
        ),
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
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3200));
  late final AnimationController _edge = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 2400));
  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      _pulse.repeat(reverse: true);
      _edge.repeat(reverse: true);
    }
  }
  @override
  void dispose() { _pulse.dispose(); _edge.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_pulse, _edge]),
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final edgePhase = Curves.easeInOut.transform(_edge.value);
      final border = Color.lerp(
        const Color(0xFF087DA5), const Color(0xFF27EAFF), phase)!;
      final glow = .30 + phase * .42;
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF071521),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(color: const Color(0xFF00BEFF).withValues(alpha: glow),
              blurRadius: 6 + phase * 4),
            BoxShadow(color: const Color(0xFF00BEFF).withValues(alpha: .08 + phase * .09),
              blurRadius: 23),
            const BoxShadow(color: Color(0x59000000), blurRadius: 15,
              offset: Offset(0, 7)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _MapCardEdgePainter(phase: edgePhase)),
                ),
              ),
            ],
          ),
        ),
      );
    },
    child: widget.child,
  );
}

class _MapCardEdgePainter extends CustomPainter {
  const _MapCardEdgePainter({required this.phase});
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    final opacity = .72 + phase * .28;
    final rect = Rect.fromLTWH(5, 1, size.width - 10, 2);
    final paint = Paint()
      ..color = const Color(0xFF00E8FF).withValues(alpha: opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + phase * 3);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);
    final bright = Paint()
      ..color = Colors.white.withValues(alpha: .20 + phase * .55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 1, size.width - 16, 1), const Radius.circular(1)), bright);
  }
  @override
  bool shouldRepaint(covariant _MapCardEdgePainter old) => old.phase != phase;
}
class _MapKdBars extends StatefulWidget {
  const _MapKdBars({required this.map, required this.color});
  final String map;
  final Color color;
  @override
  State<_MapKdBars> createState() => _MapKdBarsState();
}
class _MapKdBarsState extends State<_MapKdBars>
    with TickerProviderStateMixin {
  late final List<AnimationController> _pulses = List.generate(5, (_) =>
    AnimationController(vsync: this, duration: const Duration(milliseconds: 1800)));

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      for (var index = 0; index < _pulses.length; index++) {
        Future<void>.delayed(Duration(milliseconds: index * 150), () {
          if (mounted) _pulses[index].repeat(reverse: true);
        });
      }
    }
  }

  @override
  void dispose() {
    for (final pulse in _pulses) { pulse.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = Color.lerp(widget.color, Colors.white, .48)!;
    return Transform(
      key: Key('analysis-map-kd-bars-${widget.map}'),
      transform: Matrix4.skewX(-.466),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) =>
        AnimatedBuilder(
          animation: _pulses[index],
          builder: (context, child) {
            final phase = Curves.easeInOut.transform(_pulses[index].value);
            return Padding(
              padding: EdgeInsets.only(right: index == 4 ? 0 : 4),
              child: ClipRRect(
                key: Key('analysis-map-kd-bar-${widget.map}-$index'),
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 8,
                  height: 22,
                  child: Stack(fit: StackFit.expand, children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.lerp(widget.color, Colors.white, phase * .42)!
                        .withValues(alpha: .84 + phase * .16),
                      border: Border.all(color: border),
                      boxShadow: [BoxShadow(
                        color: widget.color.withValues(alpha: .62 + phase * .38),
                        blurRadius: 6 + phase * 8,
                        spreadRadius: phase * .45,
                      )],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1, -1.2 + phase * 2.4),
                        end: Alignment(1, -.2 + phase * 2.4),
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: .10 + phase * .34),
                          Colors.transparent,
                        ],
                        stops: const [0, .5, 1],
                      ),
                    ),
                  ),
                  ]),
                ),
              ),
            );
          },
        ),
      )),
    );
  }
}

class _MapArrowContinuousRight extends StatefulWidget {
  const _MapArrowContinuousRight();

  @override
  State<_MapArrowContinuousRight> createState() => _MapArrowContinuousRightState();
}

class _MapArrowContinuousRightState extends State<_MapArrowContinuousRight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1650));
  // Deslocamento menor e linear para a direita; o fade nas extremidades
  // esconde o retorno do ciclo e evita o salto visual da seta.
  late final Animation<double> _slide = Tween<double>(begin: 0, end: 3.5).animate(
    CurvedAnimation(parent: _motion, curve: Curves.linear));
  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: .18, end: .92)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 18,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: .92, end: .92),
      weight: 64,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: .92, end: .18)
          .chain(CurveTween(curve: Curves.easeIn)),
      weight: 18,
    ),
  ]).animate(_motion);

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) _motion.repeat();
  }

  @override
  void dispose() { _motion.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    builder: (context, child) => Opacity(
      opacity: _opacity.value,
      child: Transform.translate(
        offset: Offset(_slide.value, 0),
        child: const Text('»', style: TextStyle(
          color: Color(0xFFF0FBFF), fontSize: 29, height: 1,
          fontWeight: FontWeight.w400,
          shadows: [Shadow(color: Color(0xFF00DFFF), blurRadius: 8),
            Shadow(color: Color(0xAA00DFFF), blurRadius: 16)],
        )),
      ),
    ),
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
    this.fillHeight = false,
    this.fallbackOnDecodeError = false,
  });

  final String map;
  final double width;
  final double height;
  final bool fillHeight;
  final bool fallbackOnDecodeError;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: fillHeight
        ? const BorderRadius.only(
            topLeft: Radius.circular(14),
            bottomLeft: Radius.circular(14),
          )
        : BorderRadius.circular(6),
    child: SizedBox(
      key: Key('map-thumbnail-${map.trim().toUpperCase()}'),
      width: width,
      height: fillHeight ? double.infinity : height,
      child: FutureBuilder<Uint8List?>(
        future: _MapArtwork.imageFor(map),
        builder: (context, snapshot) => snapshot.data == null
          ? const ColoredBox(
              color: Color(0xFF071521),
              child: Icon(Icons.map_outlined, color: Colors.white),
            )
          : Image.memory(
              snapshot.data!,
              key: Key('map-thumbnail-image-${map.trim().toUpperCase()}'),
              fit: BoxFit.cover,
              errorBuilder: fallbackOnDecodeError
                ? (context, error, stackTrace) => const ColoredBox(
                    color: Color(0xFF071521),
                    child: Icon(Icons.map_outlined, color: Colors.white),
                  )
                : null,
            ),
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

    // Usa uma cópia Base64 versionada da arte oficial do HTML. Isso evita
    // depender da declaração JavaScript externa durante o carregamento nativo.
    try {
      final unknownEncoded = await rootBundle.loadString(
        'assets/maps/unknown-map.jpg.b64',
      );
      final unknownImage = base64Decode(unknownEncoded.trim());
      for (final alias in [
        'MAPA NÃO IDENTIFICADO',
        'DESCONHECIDO',
        'UNKNOWN',
        'MAP NOT IDENTIFIED',
        'MAPA NO IDENTIFICADO',
        'DESCONOCIDO',
      ]) {
        images[alias] = unknownImage;
      }
    } on FormatException {
      // Mantém o fallback visual caso a arte esteja inválida.
    } on FlutterError {
      // Mantém o fallback visual se o asset não estiver disponível.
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
                : Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(color: CodmColors.panel),
                  ),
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
              Text(record == null ? '—' : _mapDisplayName(record.map, strings('unknownMap')),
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
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings('cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(strings('saveName')),
        ),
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
    required this.label, required this.display, required this.color,
    });
  final Key? circleKey;
  final int animationVersion;
  final double value;
  final String label;
  final String display;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 68.0 : 72.0;
    final ringId = circleKey is ValueKey<String>
        ? (circleKey as ValueKey<String>).value
        : label;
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
            builder: (context, progress, _) => Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: IgnorePointer(child: CustomPaint(
                key: Key('profile-ring-glow-$ringId'),
                painter: _ProfileRingGlowPainter(
                  progress: progress, color: color, trackColor: CodmColors.ringTrack),
              ))),
              SizedBox.expand(child: CircularProgressIndicator(
                value: 1, strokeWidth: 5,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation(CodmColors.ringTrack))),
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
      ]),
    );
  }
}

class _ProfileRingGlowPainter extends CustomPainter {
  const _ProfileRingGlowPainter({
    required this.progress, required this.color, required this.trackColor,
  });
  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ringRect = rect.deflate(3.5);
    final start = -1.57079632679;
    void drawGlow(Color tone, double sweep, double blur, double opacity) {
      if (sweep <= 0) return;
      final paint = Paint()
        ..color = tone.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawArc(ringRect, start, sweep, false, paint);
    }
    drawGlow(trackColor, 6.28318530718, 5.5, .72);
    drawGlow(trackColor, 6.28318530718, 2.2, .38);
    final sweep = 6.28318530718 * progress.clamp(0.0, 1.0);
    drawGlow(color, sweep, 7.0, .82);
    drawGlow(color, sweep, 3.0, .58);
  }

  @override
  bool shouldRepaint(covariant _ProfileRingGlowPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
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
      child: _HudIntro(child: Container(decoration: BoxDecoration(color: CodmColors.panel2,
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
                      : Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(color: CodmColors.panel,
                              child: Icon(Icons.map_outlined,
                                color: CodmColors.muted)),
                        )))),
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
                      value: average((r) => r.kills).toStringAsFixed(1), metric: _MetricIconKind.kills),
                    _MapDetailChip(label: strings('totalDeaths'),
                      value: average((r) => r.deaths).toStringAsFixed(1), metric: _MetricIconKind.deaths),
                    _MapDetailChip(label: strings('totalAssists'),
                      value: average((r) => r.assists).toStringAsFixed(1), metric: _MetricIconKind.assists),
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
        ]))));
  }
}

class _MapDetailChip extends StatelessWidget {
  const _MapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text, this.metric});
  final String label;
  final String value;
  final Color color;
  final _MetricIconKind? metric;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        if (metric != null) _MetricIcon(kind: metric!, white: true, size: 11),
        if (metric != null) const SizedBox(width: 3),
        Text(value, style: TextStyle(color: color, fontSize: 11,
          fontWeight: FontWeight.w900)),
      ]),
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings('cancel')),
          ),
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
            child: _HudIntro(child: Container(decoration: BoxDecoration(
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
                          Text(strings.outcomeName(record.outcome),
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
              ])))),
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

Future<void> _showMatchDetails(
  BuildContext context, AppStrings strings, MatchRecord record) async {
  final kd = CodmStatsCalculator.formatKd(
    CodmStatsCalculator.normalKd(
      kills: record.kills, assists: record.assists, deaths: record.deaths) ?? 0);
  final date = '${record.date.day.toString().padLeft(2, '0')}/'
      '${record.date.month.toString().padLeft(2, '0')}/${record.date.year}';
  final title = strings.language == 'en'
      ? 'MATCH DETAILS'
      : strings.language == 'es'
          ? 'DETALLES DE LA PARTIDA'
          : 'DETALHES DA PARTIDA';
  final modeLabel = strings.language == 'en'
      ? 'MODE'
      : strings.language == 'es' ? 'MODO' : 'MODO';
  Widget detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 112, child: Text(label,
        style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
      Expanded(child: Text(value,
        style: const TextStyle(color: CodmColors.text, fontSize: 11,
          fontWeight: FontWeight.w800))),
    ]),
  );
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('analysis-match-view-dialog'),
      backgroundColor: CodmColors.panel,
      title: Text(title, style: const TextStyle(
        color: CodmColors.text, fontWeight: FontWeight.w900, fontSize: 14)),
      content: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          detail(strings('map'), _mapDisplayName(record.map, strings('unknownMap'))),
          detail(modeLabel, strings.modeName(record.mode)),
          detail(strings('score'), record.score),
          detail('KD', kd),
          detail(strings('kills'), record.kills.toString()),
          detail(strings('deaths'), record.deaths.toString()),
          detail(strings('assists'), record.assists.toString()),
          detail(strings('accuracy'), '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
          detail(strings('impact'), (record.impact ?? 0).toString()),
          detail(strings('result'), strings.outcomeName(record.outcome)),
          detail(strings('date'), date),
          detail(strings.mapAddedLabel(record.mapAddedAt ?? record.date), ''),
        ],
      )),
      actions: [
        FilledButton(
          key: const Key('analysis-match-view-close'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings('cancel')),
        ),
      ],
    ),
  );
}

Future<MatchRecord?> _showProfileMatchEditor(
  BuildContext context, AppStrings strings, MatchRecord record,
  {bool showMetricIcons = false}) async {
  final score = TextEditingController(text: record.score);
  final kills = TextEditingController(text: record.kills.toString());
  final deaths = TextEditingController(text: record.deaths.toString());
  final assists = TextEditingController(text: record.assists.toString());
  final accuracy = TextEditingController(text: (record.accuracy ?? 0).toString());
  final impact = TextEditingController(text: (record.impact ?? 0).toString());
  const maps = ['DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS',
    'MELTDOWN','HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL'];
  const navy = Color(0xFF0B1D2B), field = Color(0xFF0D2233);
  const cyan = Color(0xFF00CFFF), line = Color(0xFF1B5269);
  const muted = Color(0xFF91A9B8);
  var map = maps.contains(record.map) ? record.map : 'NÃO IDENTIFICADO';
  var outcome = record.outcome;
  var date = record.date.millisecondsSinceEpoch > 0 ? record.date : DateTime.now();
  MatchRecord? result;

  InputDecoration decoration(String label, {
    double size = 11, _MetricIconKind? metric,
  }) => InputDecoration(
    labelText: label, isDense: true, filled: true, fillColor: field,
    prefixIcon: showMetricIcons && metric != null
        ? Padding(
            padding: const EdgeInsets.all(12),
            child: _OfficialMetricIcon(kind: metric, size: 19),
          )
        : null,
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
    labelStyle: TextStyle(color: muted, fontSize: size, fontWeight: FontWeight.w800),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: cyan, width: 1.35)),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: line)),
  );
  final buttonStyle = FilledButton.styleFrom(
    backgroundColor: navy, foregroundColor: Colors.white,
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFF24465D))),
  );

  await showDialog<void>(context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => Dialog(
        backgroundColor: CodmColors.panel,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * .88),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Icon(Icons.edit_note_rounded, color: cyan, size: 31),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings('editMatch').toUpperCase(),
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    const Text('UPDATE MATCH INFORMATION',
                      style: TextStyle(color: muted, fontSize: 9,
                        fontWeight: FontWeight.w800, letterSpacing: .35)),
                  ])),
                IconButton(key: const Key('edit-match-close'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded, color: muted, size: 23)),
              ]),
              const SizedBox(height: 10),
              Container(height: 1, color: line),
              const SizedBox(height: 12),
              Expanded(child: SingleChildScrollView(child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (((record.printPartida ?? record.printIncompleto)?.toString() ?? '').isNotEmpty &&
                      File((record.printPartida ?? record.printIncompleto).toString()).existsSync()) ...[
                    Row(children: [
                      const Icon(Icons.image_outlined, color: cyan, size: 16),
                      const SizedBox(width: 7),
                      Expanded(child: Text(strings('originalMatchPrint').toUpperCase(),
                        style: const TextStyle(color: Colors.white,
                          fontSize: 10, fontWeight: FontWeight.w900))),
                    ]),
                    const SizedBox(height: 8),
                    InkWell(key: Key('edit-match-print-\u0024{record.id}'),
                      onTap: () => _showStoredMatchPrint(dialogContext, record),
                      borderRadius: BorderRadius.circular(13),
                      child: ClipRRect(borderRadius: BorderRadius.circular(13),
                        child: Container(height: 142, width: double.infinity,
                          decoration: BoxDecoration(color: field,
                            border: Border.all(color: line),
                            borderRadius: BorderRadius.circular(13)),
                          child: Image.file(
                            File((record.printPartida ?? record.printIncompleto).toString()),
                            fit: BoxFit.contain))),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      key: const Key('edit-match-map'), initialValue: map,
                      isExpanded: true, decoration: decoration(strings('map')),
                      dropdownColor: CodmColors.panel2,
                      items: maps.map((m) => DropdownMenuItem(value: m,
                        child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white,
                            fontWeight: FontWeight.w800)))).toList(),
                      onChanged: (v) { if (v != null) setDialogState(() => map = v); })),
                    const SizedBox(width: 9),
                    Expanded(child: TextField(key: const Key('edit-match-score'),
                      controller: score,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('score')))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(key: const Key('edit-match-kills'),
                      controller: kills, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('kills'), metric: _MetricIconKind.kills))),
                    const SizedBox(width: 7),
                    Expanded(child: TextField(key: const Key('edit-match-deaths'),
                      controller: deaths, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('deaths'), metric: _MetricIconKind.deaths))),
                    const SizedBox(width: 7),
                    Expanded(child: TextField(key: const Key('edit-match-assists'),
                      controller: assists, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('assists'), metric: _MetricIconKind.assists))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(key: const Key('edit-match-impact'),
                      controller: impact, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('impact'), metric: _MetricIconKind.impact))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(key: const Key('edit-match-accuracy'),
                      controller: accuracy,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('accuracy'), metric: _MetricIconKind.accuracy))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      key: const Key('edit-match-result'), initialValue: outcome,
                      isExpanded: true, decoration: decoration(strings('result')),
                      dropdownColor: CodmColors.panel2,
                      items: [
                        DropdownMenuItem(value: 'VITÓRIA',
                          child: Text(strings('win'), style: const TextStyle(
                            color: Color(0xFF00D85A), fontWeight: FontWeight.w900))),
                        DropdownMenuItem(value: 'DERROTA',
                          child: Text(strings('loss'), style: const TextStyle(
                            color: Color(0xFFFF4965), fontWeight: FontWeight.w900))),
                      ],
                      onChanged: (v) { if (v != null) setDialogState(() => outcome = v); })),
                    const SizedBox(width: 8),
                    Expanded(child: FilledButton.icon(
                      key: const Key('edit-match-date'), style: buttonStyle,
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext, initialDate: date,
                          firstDate: DateTime(2018), lastDate: DateTime.now(),
                          builder: (pickerContext, child) => Theme(
                            data: Theme.of(pickerContext).copyWith(
                              textButtonTheme: TextButtonThemeData(
                                style: TextButton.styleFrom(backgroundColor: navy,
                                  foregroundColor: Colors.white,
                                  textStyle: const TextStyle(fontWeight: FontWeight.w900)))),
                            child: child!));
                        if (picked != null) setDialogState(() => date = picked);
                      },
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: Text(_profileDate(date), maxLines: 1,
                        overflow: TextOverflow.ellipsis))),
                  ]),
                ],
              ))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: FilledButton(key: const Key('edit-match-cancel'),
                  style: buttonStyle, onPressed: () => Navigator.pop(dialogContext),
                  child: Text(strings('cancel').toUpperCase()))),
                const SizedBox(width: 9),
                Expanded(child: FilledButton(key: const Key('edit-match-save'),
                  style: buttonStyle, onPressed: () {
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
                  }, child: Text(strings('save').toUpperCase()))),
              ]),
            ]),
          ),
        ),
      ),
    ),
  );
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
      _SectionTitle(strings('analysis'), sectionKey: 'analysis'),const SizedBox(height:12),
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
            _stat(_t('BAIXAS','KILLS','BAJAS'),'$totalK',_t('Média ${_f(totalK/byKd.length)}/jogo','Avg. ${_f(totalK/byKd.length)}/match','Prom. ${_f(totalK/byKd.length)}/partida'),_MetricIconKind.kills),
            _stat(_t('ASSISTÊNCIAS','ASSISTS','ASISTENCIAS'),'$totalA',_t('Média ${_f(totalA/byKd.length)}/jogo','Avg. ${_f(totalA/byKd.length)}/match','Prom. ${_f(totalA/byKd.length)}/partida'),_MetricIconKind.assists),
            _stat(_t('MORTES','DEATHS','MUERTES'),'$totalD',_t('Média ${_f(totalD/byKd.length)}/jogo','Avg. ${_f(totalD/byKd.length)}/match','Prom. ${_f(totalD/byKd.length)}/partida'),_MetricIconKind.deaths),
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
      _HudIntro(
        duration:const Duration(milliseconds:480),
        child:_group(const Key('analysis-maps'),strings('maps'),_t('Estatísticas consolidadas por mapa, sem separar por modo.','Consolidated statistics by map, regardless of mode.','Estadísticas consolidadas por mapa, sin separar por modo.'),allMapPerformance.isEmpty?Text(strings('noMapData'),style:const TextStyle(color:CodmColors.muted)):Column(children:[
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
                      child:_HudIntro(
                        delay:Duration(milliseconds:index*105),
                        duration:const Duration(milliseconds:640),
                        child:InkWell(
                        key:Key('analysis-map-card-${m.map}'),
                        onTap:()=>setState(()=>_expandedAnalysisMap=expanded?null:m.map),
                        child:_CardPressFeedback(child:_MapCardNeonFrame(child:Stack(
                          fit:StackFit.expand,
                          children:[
                            FutureBuilder<Uint8List?>(
                              future:_MapArtwork.imageFor(m.map),
                              builder:(context,snapshot)=>snapshot.data==null
                                ?const ColoredBox(color:Color(0xFF071521),
                                    child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))
                                :Image.memory(snapshot.data!,fit:BoxFit.cover,errorBuilder:(context,error,stackTrace)=>const ColoredBox(color:Color(0xFF071521),child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))),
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
                              child:Text(_mapDisplayName(m.map, strings('unknownMap')),maxLines:1,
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
                              child:SizedBox(width:30,child:Center(
                                child:_MapArrowContinuousRight()))),
                          ],
                        ))),
                      ),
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
                          _AnalysisMapDetailChip(label:strings('wins'),value:wins.toString(),color:CodmColors.good),
                          _AnalysisMapDetailChip(label:strings('losses'),value:losses.toString(),color:CodmColors.loss),
                          _AnalysisMapDetailChip(label:strings('winRate'),value:'$winRate%'),
                          _AnalysisMapDetailChip(label:strings('totalKills'),value:avg((r)=>r.kills).toStringAsFixed(1),metric:_MetricIconKind.kills),
                          _AnalysisMapDetailChip(label:strings('totalDeaths'),value:avg((r)=>r.deaths).toStringAsFixed(1),metric:_MetricIconKind.deaths),
                          _AnalysisMapDetailChip(label:strings('totalAssists'),value:avg((r)=>r.assists).toStringAsFixed(1),metric:_MetricIconKind.assists),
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
      ),
      const SizedBox(height:10),
      _group(const Key('analysis-recent-matches'),_t('ÚLTIMAS PARTIDAS','RECENT MATCHES','ÚLTIMAS PARTIDAS'),_t('Registros completos mais recentes do histórico.','Most recent complete records in your history.','Registros completos más recientes del historial.'),recent.isEmpty?Text(strings('noRecentMatches'),style:const TextStyle(color:CodmColors.muted)):Column(children:recent.take(5).toList().asMap().entries.map((entry){
        final r=entry.value;
        return _AnalysisMatchCard(
          key:Key('analysis-card-${r.id}'),
          record:r, strings:strings, won:_win(r.outcome), keyPrefix:'analysis',
          entryDelay:Duration(milliseconds:entry.key*110),
          entryDuration:const Duration(milliseconds:640),
          onEdit:null,
          onView: () => _showMatchDetails(context, strings, r),
        );
      }).toList())),
    ]);
  }

  Widget _group(Key key,String title,String desc,Widget child,{bool initiallyExpanded=true})=>_Panel(padding:EdgeInsets.zero,child:Material(color:Colors.transparent,child:ExpansionTile(key:key,initiallyExpanded:initiallyExpanded,tilePadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),childrenPadding:const EdgeInsets.fromLTRB(13,0,13,14),collapsedIconColor:CodmColors.muted,iconColor:CodmColors.accent,title:Text(title,style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900,fontSize:13)),subtitle:Text(desc,style:const TextStyle(color:CodmColors.muted,fontSize:10)),children:[child])));
  Widget _stat(String label,String value,[String? sub, _MetricIconKind? metric])=>SizedBox(width:140,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[if(metric!=null)_OfficialMetricIcon(kind:metric,size:13,white:true),if(metric!=null)const SizedBox(width:4),Flexible(child:Text(label,style:const TextStyle(color:CodmColors.muted,fontSize:10)))]),Text(value,style:const TextStyle(color:CodmColors.text,fontSize:19,fontWeight:FontWeight.w900)),if(sub!=null)Text(sub,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
  Widget _highlight(String title,MatchRecord? r,String? value)=>_Panel(padding:const EdgeInsets.all(9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),Text(value??'—',style:const TextStyle(color:CodmColors.accent,fontSize:20,fontWeight:FontWeight.w900)),Text(r == null ? _t('Sem dados válidos.','No valid data.','Sin datos válidos.') : _mapDisplayName(r.map, strings('unknownMap')),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.text,fontSize:10,fontWeight:FontWeight.w800)),if(r!=null)Text('${r.date.day.toString().padLeft(2,'0')}/${r.date.month.toString().padLeft(2,'0')}/${r.date.year} · ${strings.outcomeName(r.outcome)}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
}

class _AnalysisMapDetailChip extends StatelessWidget {
  const _AnalysisMapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text, this.metric});
  final String label;
  final String value;
  final Color color;
  final _MetricIconKind? metric;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(
        spacing: 3,
        runSpacing: 1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (metric != null) _OfficialMetricIcon(kind: metric!, size: 11, white: true),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900)),
        ],
      ),
      Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: CodmColors.muted, fontSize: 7)),
    ]));
}

class _MatchActionButton extends StatelessWidget {
  const _MatchActionButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    required this.color,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 34,
        height: 34,
        child: Material(
          color: const Color(0xFF071522),
          shape: CircleBorder(side: BorderSide(color: color.withValues(alpha: .78))),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: color.withValues(alpha: .16), blurRadius: 9, spreadRadius: .3)],
              ),
              child: Center(child: Icon(icon, color: color, size: 17)),
            ),
          ),
        ),
      ),
    ),
  );
}
// Paleta de resultado dos cards de partidas, compartilhada por Histórico e Análise.
// Paleta verde-esmeralda e vermelho-sangue para os cards de partidas.
const Color matchCardVictoryBaseColor = Color(0xFF00B85A);
const Color matchCardVictoryPeakColor = Color(0xFF39F28B);
const Color matchCardDefeatBaseColor = Color(0xFF8A0303);
const Color matchCardDefeatPeakColor = Color(0xFFC1121F);

class _MatchCardContinuousNeon extends StatefulWidget {
  const _MatchCardContinuousNeon({required this.child, required this.won, required this.enabled});
  final Widget child;
  final bool won;
  final bool enabled;
  @override
  State<_MatchCardContinuousNeon> createState() => _MatchCardContinuousNeonState();
}

class _MatchCardContinuousNeonState extends State<_MatchCardContinuousNeon>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this,
    duration: const Duration(milliseconds: 2600));
  late final AnimationController _rotation = AnimationController(vsync: this,
    duration: Duration(milliseconds: widget.won ? 3200 : 2800));

  @override
  void initState() {
    super.initState();
    if (!kDebugMode && widget.enabled) {
      _pulse.repeat();
      _rotation.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _MatchCardContinuousNeon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.won != widget.won) {
      _rotation.duration = Duration(milliseconds: widget.won ? 3200 : 2800);
      if (!kDebugMode && widget.enabled) {
        _rotation..stop()..repeat();
      }
    }
    if (oldWidget.enabled != widget.enabled) {
      if (!kDebugMode && widget.enabled) {
        _pulse.repeat();
        _rotation.repeat();
      } else {
        _pulse.stop();
        _rotation.stop();
      }
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = !widget.enabled ? CodmColors.medium
        : widget.won ? matchCardVictoryBaseColor : matchCardDefeatBaseColor;
    final peak = widget.won ? matchCardVictoryPeakColor : matchCardDefeatPeakColor;
    return AnimatedBuilder(
      animation: Listenable.merge([_pulse, _rotation]),
      child: widget.child,
      builder: (context, child) {
        final phase = Curves.easeInOut.transform(_pulse.value);
        final border = Color.lerp(base, peak, phase)!;
        return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                child!,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: widget.enabled
                        ? _MatchCardNeonPainter(color: peak, progress: _rotation.value)
                        : _MatchCardStaticBorderPainter(color: border),
                    ),
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

// O único elemento animado percorre o caminho arredondado do contorno.
// Não há feixe horizontal nem qualquer desenho atravessando o interior do card.
class _MatchCardNeonPainter extends CustomPainter {
  const _MatchCardNeonPainter({required this.color, required this.progress});
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Desenha exclusivamente traços finos sobre o perímetro. Não existe
    // preenchimento, shader, blur ou camada translúcida sobre a face do card.
    // O recorte externo mantém os pixels dos cantos dentro do raio do card.
    final bounds = Offset.zero & size;
    final cardRadius = Radius.circular(16);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(bounds, cardRadius));

    final borderPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        bounds.deflate(.75), const Radius.circular(15.25)));
    final metric = borderPath.computeMetrics().first;
    final length = metric.length;
    const segmentFraction = .19;
    final segmentLength = length * segmentFraction;
    final start = length * progress;
    final end = start + segmentLength;
    final movingSegment = Path();
    if (end <= length) {
      movingSegment.addPath(metric.extractPath(start, end), Offset.zero);
    } else {
      movingSegment.addPath(metric.extractPath(start, length), Offset.zero);
      movingSegment.addPath(metric.extractPath(0, end - length), Offset.zero);
    }

    // A trilha e o segmento têm espessura de borda; sem glow externo/interno.
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = color.withValues(alpha: .28);
    canvas.drawPath(borderPath, trackPaint);

    final segmentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = 1.25
      ..color = color;
    canvas.drawPath(movingSegment, segmentPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MatchCardNeonPainter old) =>
      old.progress != progress || old.color != color;
}

class _MatchCardStaticBorderPainter extends CustomPainter {
  const _MatchCardStaticBorderPainter({required this.color});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.2);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = color;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(14.8)), paint);
  }
  @override
  bool shouldRepaint(covariant _MatchCardStaticBorderPainter old) => old.color != color;
}

class _AnalysisMatchCard extends StatelessWidget {
  const _AnalysisMatchCard({super.key, required this.record, required this.strings,
    required this.won, this.onEdit, this.onDelete, this.onView,
    this.keyPrefix = 'analysis', this.entryDelay = Duration.zero,
    this.entryDuration = const Duration(milliseconds: 640),
    this.animateEntry = true});
  final MatchRecord record;
  final AppStrings strings;
  final bool won;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onView;
  final String keyPrefix;
  final Duration entryDelay;
  final Duration entryDuration;
  final bool animateEntry;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  Widget _stat(IconData icon, String value, {bool compact = false, bool readable = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: compact ? (readable ? 12 : 10) : 12, color: Colors.white),
      SizedBox(width: compact ? (readable ? 4 : 3) : 5),
      Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.white,
          fontSize: compact ? (readable ? 10 : 8) : 10, height: 1.02))),
    ],
  );

  Widget _metricStat(_MetricIconKind kind, String value) => SizedBox(
    width: 116,
    child: ClipRect(child: Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        SizedBox(width: 12, height: 12,
          child: _OfficialMetricIcon(kind: kind, size: 12, white: true)),
        const SizedBox(width: 5),
        Flexible(child: Text(value, maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.02))),
      ],
    )),
  );

  Widget _deathStat() => _metricStat(
    _MetricIconKind.deaths, '${record.deaths} DEATHS');

  Widget _kdHighlight(String kd) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      const Text('K/D', style: TextStyle(color: Colors.white,
        fontSize: 10, fontWeight: FontWeight.w900, height: 1.0,
        shadows: [Shadow(color: Color(0x55FFFFFF), blurRadius: 2)])),
      const SizedBox(width: 3),
      Text(kd, style: const TextStyle(color: Colors.white,
        fontSize: 11, fontWeight: FontWeight.w900, height: 1.0,
        shadows: [Shadow(color: Color(0x66FFFFFF), blurRadius: 3)])),
    ],
  );

  Widget _impactStat() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const _OfficialMetricIcon(kind: _MetricIconKind.impact, size: 12, white: true),
      const SizedBox(width: 3),
      Flexible(child: Text('${strings('impact').toUpperCase()} ${record.impact ?? 0}',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.02))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final complete = record.isComplete;
    final resultLabel = !complete ? strings('incomplete').toUpperCase()
        : won ? strings('win').toUpperCase() : strings('loss').toUpperCase();
    final resultColor = !complete ? Colors.white
        : won ? matchCardVictoryPeakColor : matchCardDefeatPeakColor;
    final kd = CodmStatsCalculator.formatKd(
      (record.kills + record.assists) / (record.deaths > 0 ? record.deaths : 1));
    final thumb = _MapThumbnail(
      key: Key('${keyPrefix}-map-${record.id}'),
      map: record.map,
      width: 64,
      height: 92,
      fillHeight: true,
      fallbackOnDecodeError: true,
    );
    return _CardPressFeedback(child: _HudIntro(
      delay: entryDelay, duration: entryDuration,
      enabled: animateEntry, child: Padding(
      key: Key('match-card-spacing-$keyPrefix-${record.id}'),
      padding: const EdgeInsets.only(bottom: 14),
      child: _MatchCardContinuousNeon(
        won: won,
        enabled: complete,
        child: Container(
        padding: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF031522),
          borderRadius: BorderRadius.circular(16),
        ),
        child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          thumb,
          const SizedBox(width: 7),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resultLabel,
                style: TextStyle(color: resultColor, fontSize: 15,
                  fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('${_mapDisplayName(record.map, strings('unknownMap'))}  ·  ${strings.modeName(record.mode)}  ·  ${record.score}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFE5F4FB),
                  fontSize: 10, height: 1.02, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Wrap(spacing: 6, runSpacing: 2, children: [
                _metricStat(_MetricIconKind.kills, '${record.kills} KILLS'),
                _deathStat(),
                _metricStat(_MetricIconKind.assists, '${record.assists} ASSISTS'),
              ]),
              const SizedBox(height: 2),
              _kdHighlight(kd),
              const SizedBox(height: 2),
              _metricStat(_MetricIconKind.accuracy, '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
              const SizedBox(height: 3),
              Wrap(spacing: 6, runSpacing: 2, children: [
                _stat(Icons.calendar_month, _date(record.date)),
                _impactStat(),
              ]),
              const SizedBox(height: 1),
              _stat(Icons.schedule, strings.mapAddedLabel(record.mapAddedAt ?? record.date), compact: true, readable: true),
            ],
          )),
          const SizedBox(width: 3),
          // Keep a fixed action rail on both History and Analysis cards.
          // The statistics column therefore retains identical width and placement;
          // only the available actions differ between the two screens.
          SizedBox(width: 34, child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onEdit != null) _MatchActionButton(
                key: Key('${keyPrefix}-edit-${record.id}'),
                tooltip: strings('edit'),
                onPressed: onEdit!,
                icon: Icons.edit_rounded,
                color: const Color(0xFF55DFFF),
              ),
              if (onDelete != null) _MatchActionButton(
                key: Key('${keyPrefix}-delete-${record.id}'),
                tooltip: strings('delete'),
                onPressed: onDelete!,
                icon: Icons.delete_rounded,
                color: const Color(0xFFFF3157),
              ),
              if (onView != null) Align(
                alignment: Alignment.center,
                child: IconButton(
                  key: Key('${keyPrefix}-view-${record.id}'),
                  onPressed: onView,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.visibility_rounded, color: Colors.white, size: 19),
                ),
              ),
            ],
          )),
        ]),
      ),
      ),
    ))));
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
    return 'rival-backup-$date.json';
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final backup = jsonEncode(await widget.repository.createLegacyBackup());
      final bytes = Uint8List.fromList(utf8.encode(backup));
      final saved = await PublicFileSaver().save(
        bytes: bytes,
        fileName: _todayFileName(),
        mimeType: 'application/json',
        subDir: 'RIVAL',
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
          backgroundColor: const Color(0xFF0B1D35),
          title: Text(widget.strings('backupRestore'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          content: Text(widget.strings('backupConfirm'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(widget.strings('backupCancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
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
      _SectionTitle(widget.strings('backups'), sectionKey: 'backups'),
      const SizedBox(height: 12),
      _Panel(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.strings('backupHint'),
            style: const TextStyle(color: CodmColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FilledButton(
              key: const Key('backup-export-button'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              onPressed: _busy ? null : _exportBackup,
              child: Text(widget.strings('backupExport')),
            )),
            const SizedBox(width: 8),
            Expanded(child: FilledButton(
              key: const Key('backup-restore-button'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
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
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white,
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
      _SectionTitle(strings('about'), sectionKey: 'about'),
      const SizedBox(height: 12),
      _notice(context, 'legalTitle', ['legalP1', 'legalP2', 'legalP3', 'legalP4']),
      _notice(context, 'privacyTitle', ['privacyP1', 'privacyP2']),
      _notice(context, 'connectionTitle', ['connectionP1', 'connectionP2']),
      _notice(context, 'appVersionTitle', ['appNameInfo', 'appVersionInfo']),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value, {required this.sectionKey});
  final String value;
  final String sectionKey;

  @override
  Widget build(BuildContext context) => Row(
    key: Key('section-title-$sectionKey'),
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        key: Key('section-title-bar-$sectionKey'),
        width: 5,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7BEAFF), Color(0xFF00BCE9), Color(0xFF078DBB)],
          ),
          boxShadow: [
            BoxShadow(color: Color(0x8800CFFF), blurRadius: 12, spreadRadius: 1),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(value, style: const TextStyle(
        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900,
        letterSpacing: .8,
      ))),
    ],
  );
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
  ).hasMatch(normalized)) return unknownLabel;
  return normalized;
}


import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'i18n/app_strings.dart';
import 'models/match_record.dart';
import 'repositories/match_repository.dart';
import 'services/codm_stats_calculator.dart';
import 'widgets/match_batch_queue.dart' show MatchBatchQueue;
import 'theme/codm_theme.dart';
import 'package:public_file_saver/public_file_saver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep Android status bar and navigation controls visible throughout the app.
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: const [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  runApp(const CodmStartupGate());
}

class CodmStartupGate extends StatefulWidget {
  const CodmStartupGate({super.key});

  @override
  State<CodmStartupGate> createState() => _CodmStartupGateState();
}

class _CodmStartupGateState extends State<CodmStartupGate>
    with TickerProviderStateMixin, WidgetsBindingObserver {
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
  bool _online = false;
  bool _connectionChecked = false;
  bool _checkingConnection = false;
  Timer? _connectionMonitor;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Immersive mode is restricted to the startup screen only.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _progress.forward();
    _initialize();
  }

  Future<bool> _hasInternetAccess() async {
    for (final uri in <Uri>[
      Uri.parse('https://www.google.com/generate_204'),
      Uri.parse('https://www.cloudflare.com/cdn-cgi/trace'),
    ]) {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      try {
        final request = await client.getUrl(uri).timeout(const Duration(seconds: 5));
        request.followRedirects = true;
        final response = await request.close().timeout(const Duration(seconds: 5));
        await response.drain<void>();
        if (response.statusCode >= 200 && response.statusCode < 400) {
          client.close(force: true);
          return true;
        }
      } catch (_) {
        // Try the second independent endpoint before blocking access.
      } finally {
        client.close(force: true);
      }
    }
    return false;
  }

  Future<void> _initialize() async {
    if (_checkingConnection) return;
    setState(() => _checkingConnection = true);
    final online = await _hasInternetAccess();
    if (!mounted) return;
    setState(() {
      _online = online;
      _connectionChecked = true;
      _checkingConnection = false;
    });
    if (!online) return;

    final startedAt = DateTime.now();
    final preferencesFuture = SharedPreferences.getInstance();
    final packageInfoFuture = PackageInfo.fromPlatform();

    // Keep the branded startup visible long enough to be perceived. Progress
    // advances through real initialization milestones, with a short minimum
    // presentation time to avoid an almost instantaneous flash on fast devices.
    await _progress.animateTo(.18,
      duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
    final preferences = await preferencesFuture;
    _preferences = preferences;
    if (!mounted) return;

    await _progress.animateTo(.48,
      duration: const Duration(milliseconds: 620), curve: Curves.easeInOut);
    final packageInfo = await packageInfoFuture;
    _appVersion = packageInfo.version;
    if (!mounted) return;

    await _progress.animateTo(.86,
      duration: const Duration(milliseconds: 760), curve: Curves.easeInOut);
    final elapsed = DateTime.now().difference(startedAt);
    const minimumSplash = Duration(milliseconds: 2800);
    if (elapsed < minimumSplash) {
      await Future<void>.delayed(minimumSplash - elapsed);
    }
    if (!mounted) return;
    await _progress.animateTo(1,
      duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    if (!mounted) return;
    // Restore Android status and navigation bars before showing the main app.
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    if (!mounted) return;
    setState(() => _ready = true);
    _connectionMonitor?.cancel();
    _connectionMonitor = Timer.periodic(const Duration(seconds: 30), (_) async {
      final onlineNow = await _hasInternetAccess();
      if (mounted && onlineNow != _online) setState(() => _online = onlineNow);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectionMonitor?.cancel();
    _progress.dispose();
    _rings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences;
    if (_ready && !_online) {
      return MaterialApp(
        title: 'RIVAL',
        debugShowCheckedModeBanner: false,
        theme: CodmTheme.dark,
        home: CodmOfflineAccessScreen(
          checking: _checkingConnection,
          onRetry: _initialize,
        ),
      );
    }
    if (_ready && preferences != null) {
      return CodmStatsApp(preferences: preferences);
    }
    if (_connectionChecked && !_online) {
      return MaterialApp(
        title: 'RIVAL',
        debugShowCheckedModeBanner: false,
        theme: CodmTheme.dark,
        home: CodmOfflineAccessScreen(
          checking: _checkingConnection,
          onRetry: _initialize,
        ),
      );
    }
    return MaterialApp(
      title: 'RIVAL',
      debugShowCheckedModeBanner: false,
      theme: CodmTheme.dark,
      home: CodmStartupScreen(
        progress: _progress,
        rings: _rings,
        version: _appVersion,
      ),
    );
  }
}

class CodmOfflineAccessScreen extends StatelessWidget {
  const CodmOfflineAccessScreen({
    super.key, required this.checking, required this.onRetry,
  });
  final bool checking;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF010305),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                  color: Color(0xFF00CFFF), size: 58),
                const SizedBox(height: 20),
                const Text('INTERNET CONNECTION REQUIRED',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                const Text(
                  'Connect to the internet to access RIVAL. Offline access is disabled.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF91A9B8), fontSize: 13)),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: checking ? null : onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00CFFF),
                    foregroundColor: const Color(0xFF00131D),
                    minimumSize: const Size(190, 48)),
                  child: checking
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('RETRY CONNECTION',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class CodmStartupScreen extends StatelessWidget {
  const CodmStartupScreen({super.key, required this.progress, required this.rings, required this.version});
  final Animation<double> progress, rings;
  final String version;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF010305),
    body: AnimatedBuilder(
      animation: Listenable.merge([progress, rings]),
      builder: (context, _) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final p = progress.value.clamp(0.0, 1.0);
        return Stack(fit: StackFit.expand, children: [
          Positioned.fill(
            child: Image.asset(
              'assets/rival_loading_reference.webp',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
            ),
          ),
          // The reference artwork supplies every static element and the exact
          // approved layout. Only the sample percentage and bar fill are live.
          Positioned(
            left: w * .36,
            right: w * .36,
            // Center the live value in the clear gap below CARREGANDO...
            // and above the progress track in the 841x1870 reference.
            top: h * .758,
            height: h * .024,
            child: Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${(p * 100).round()}',
                      style: const TextStyle(
                        color: Color(0xFFDDE2E8),
                        shadows: [
                          Shadow(color: Color(0x667F8C9B), blurRadius: 3),
                        ],
                      ),
                    ),
                    const TextSpan(
                      text: '%',
                      style: TextStyle(
                        color: Color(0xFFDDE2E8),
                        shadows: [
                          Shadow(color: Color(0x667F8C9B), blurRadius: 3),
                        ],
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: w * .036,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          // Clear the progress fill baked into the reference artwork.
          // The original track outline and glow remain untouched.
          Positioned(
            left: w * .155,
            right: w * .158,
            top: h * .7973,
            height: h * .0033,
            child: const ColoredBox(color: Color(0xFF010305)),
          ),
          // Draw the single animated fill inside the original track.
          Positioned(
            left: w * .155,
            right: w * .158,
            top: h * .7973,
            height: h * .0033,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: p,
                  child: SizedBox.expand(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00AFCF),
                          Color(0xFF00E7F5),
                          Color(0xFFB5F6FF),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00DFFF).withValues(
                            alpha: .42 + rings.value * .2,
                          ),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    ),
  );
}


class CodmStatsApp extends StatelessWidget {
  const CodmStatsApp({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RIVAL',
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
  int _hudReplayVersion = 0;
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

  Future<bool> _deleteMatches(List<String> ids) async {
    if (ids.isEmpty) return true;
    final deletedIds = ids.toSet();
    final remaining = widget.repository.getAll()
        .where((record) => !deletedIds.contains(record.id))
        .toList();
    final ok = await widget.repository.replaceAll(remaining);
    if (!mounted) return false;
    if (ok) await _refresh();
    return ok;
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
      _HudReplayScope(
        version: _selectedIndex == 0 ? _hudReplayVersion : 0,
        child: MatchEntryScreen(
        strings: s, records: _records, onSave: _saveMatch,
        onSaveBatch: _saveMatchesBatch,
        onEdit: _updateMatch, onDelete: _deleteMatch,
        onDeleteAll: _deleteAllMatches,
        onDeleteMany: _deleteMatches,
      )),
      ProfileScreen(strings: s, name: _playerName, records: _records,
          animationVersion: _profileIntroVersion,
          onNameChanged: _setName, avatarId: _avatarId, onAvatarChanged: _setAvatar,
          language: _language, onLanguageChanged: _setLanguage,
          kdGoal: _kdGoal, onKdGoalChanged: _setKdGoal,
          onEditMatch: _updateMatch, onDeleteMatch: _deleteMatch),
      _HudReplayScope(
        version: _selectedIndex == 2 ? _hudReplayVersion : 0,
        child: AnalysisScreen(strings: s, records: _records, onEditMatch: _updateMatch),
      ),
      BackupScreen(strings: s, repository: widget.repository, onRestored: _afterBackupRestore),
      AboutScreen(strings: s),
    ];

    // Dimensão final aprovada no HTML: cabeçalho compacto de 64 px em mobile.
    final headerHeight = MediaQuery.sizeOf(context).width <= 600 ? 64.0 : 110.0;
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
            _hudReplayVersion++;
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

class _CardPressFeedback extends StatefulWidget {
  const _CardPressFeedback({required this.child});
  final Widget child;

  @override
  State<_CardPressFeedback> createState() => _CardPressFeedbackState();
}

class _CardPressFeedbackState extends State<_CardPressFeedback> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _setPressed(true),
    onPointerUp: (_) => _setPressed(false),
    onPointerCancel: (_) => _setPressed(false),
    child: AnimatedScale(
      scale: _pressed ? .99 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

class _HudReplayScope extends InheritedWidget {
  const _HudReplayScope({required this.version, required super.child});
  final int version;

  static int versionOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HudReplayScope>()?.version ?? 0;

  @override
  bool updateShouldNotify(_HudReplayScope oldWidget) => version != oldWidget.version;
}

class _HudIntro extends StatefulWidget {
  const _HudIntro({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 480),
    this.enabled = true,
  });
  final Widget child;
  final Duration delay;
  final Duration duration;
  final bool enabled;

  @override
  State<_HudIntro> createState() => _HudIntroState();
}

class _HudIntroState extends State<_HudIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(
    vsync: this, duration: widget.duration);
  int _scopeVersion = 0;
  bool _started = false;
  Timer? _entryDelayTimer;

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .0, end: 1.0).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _verticalOffset = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 26.0, end: -3.0).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: -3.0, end: 0.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .94, end: 1.018).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.018, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);
  late final Animation<double> _brightness = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: .72, end: 1.18).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.18, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 35,
    ),
  ]).animate(_entry);

  @override
  void initState() {
    super.initState();
    _startEntry();
  }

  void _startEntry() {
    _entryDelayTimer?.cancel();
    _entryDelayTimer = null;
    _entry.stop();
    _entry.value = 0;
    if (!widget.enabled) {
      _entry.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _entry.forward(from: 0);
    } else {
      _entryDelayTimer = Timer(widget.delay, () {
        _entryDelayTimer = null;
        if (mounted) _entry.forward(from: 0);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextVersion = _HudReplayScope.versionOf(context);
    if (_started && nextVersion != _scopeVersion && nextVersion > 0) {
      _startEntry();
    }
    _scopeVersion = nextVersion;
    _started = true;
  }

  @override
  void didUpdateWidget(covariant _HudIntro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.delay != widget.delay ||
        oldWidget.duration != widget.duration ||
        oldWidget.enabled != widget.enabled) {
      _entry.duration = widget.duration;
      _startEntry();
    }
  }

  @override
  void dispose() {
    _entryDelayTimer?.cancel();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _entry,
    child: widget.child,
    builder: (context, child) {
      final brightness = _brightness.value;
      final matrix = <double>[
        brightness, 0, 0, 0, 0,
        0, brightness, 0, 0, 0,
        0, 0, brightness, 0, 0,
        0, 0, 0, 1, 0,
      ];
      return Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _verticalOffset.value),
          child: Transform.scale(
            scale: _scale.value,
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(matrix),
              child: child,
            ),
          ),
        ),
      );
    },
  );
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
        borderRadius: BorderRadius.circular(10),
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
    // Reproduz as regras finais do HTML oficial: 64 px mobile e 110 px desktop.
    final height = width <= 600 ? 64.0 : 110.0;

    return SizedBox(
      key: const Key('codm-header'),
      height: height,
      width: double.infinity,
      child: Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Color(0xFF030A11)),
        Image.asset(
          'assets/RIVAL_header_banner_final.webp',
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fill,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const ColoredBox(
            color: Color(0xFF030A11),
          ),
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x22000000), Color(0x00000000), Color(0x44000000)],
        ))),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            key: const Key('codm-header-controls'),
            padding: const EdgeInsets.only(right: 6, bottom: 4),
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

enum _MetricIconKind { kills, deaths, assists, impact, accuracy }

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.kind, this.white = false, this.size = 16});
  final _MetricIconKind kind;
  final bool white;
  final double size;

  static const _png = <_MetricIconKind, String>{
    _MetricIconKind.kills: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAFNElEQVR42q2XS2xUZRiGn38unZYi4VbuGsGgSBDUREFXsKIGEWNCdCMaDBGjUTeuXJSNK0KiSQ3RlRs3asQEL7DCnRtIsFCQEnuhM3POmTOde6/Tc14Xc+Z0Sju9CH/SzZmv73f7v/f9fsNyj2SA+t+sXwBhjJYDZ5bpOBI48Rex8ZcaSGzJjo3xAA+AIW0BNpNgDWCoUiKKDSQDO5CiSwlk4QC6VM/YI6X1JHiVKkeI8AxiGxHiCEML0/hksOklo8tMcQFjhoNAIk0rtmALpCjGeNxUC+s5SYQPibGHdmACqDDJNAZhSDBNgjbagXFgggEM55nma7aasRBryecHRQG4ox3kdIGcREXCko2r78joTZI6SVpl0vKw9BGWjpLReVIapiRRkHB1mX49FVZiiZet5jynvWTUS1nC1hi2uikGYADD2oetCpZ8LB0Kv+f1OLbOYqlEWcJVH3k9Owt7Aee1KDPaia0+ihKWkrg6FtpcVRwpSlYvYquCLR9Hh5GiSPHQLq1OHPVTkrDVh6MnFq6EZJAipLSCjC5RlHB0j6L2NziOhFkM6wApVUjJZ0SdYYY1nFiQyPM46qciYetXBtQa2jTtu61PyMknqxK2XguA43OqNKjd5FUkJzGsA3NKXP+flA7jqkBeHiM6NX8r6hENajNJ/Rv0vTvMfP5qGQo6Tk7vhID3Z1avhKVzVCTSukFeq+fa1gHSOk1eIqkMST0ZtuX/nlrLDLZ2kFKaEYmM3mr0WQf3a7NKJyuAFv5gK3cDojJN+1b7Hl1gmgzXiHGeQWL8ziqgymGQCbSjoafD2oatu8HNP87DPrZepyRh6To3tbbOtDF+DNjQYwMxNjJKlQhbcHUInwQeBp8ptvIXME7ECC2iHX8SZTv7SbAa4WOYxONRKlSJso01bABynGnsv6WDuBpjSFNY8nAkHIm0PCrysXUWgCuKLUpirt6mrCpWgOFIpOQzrClclbFnpmYGLIrfoOzjgIcwmDDf4jIKXsanALSGvY5gmCYBGOIzGhQLDSYp0MIkceIYPibOVSZoqREKVYboBeCQmW6+XQSC02F+IanbRFiFB0SZYpq9JPgWnyrjlOupxhqE2QbSrGQ3Y0yy1vQ8wPgZjLkz69s97aCNVsYZpIpb/1zTasmwiSw+f9MKGI4EMxwLR205Y2iMQtquYRja6KQd8OnhGtkgSH/25cnqBDkJS1lKevqBiagrIKK8tpNUmoKEpXfn0nE9u6LWkdStQPu/maHThuzrtlcVJ6PPcfUF19U+LxXXadzSOcoSad2mqHXz2oYR2TpFXh5ZVcjqjTl6ULcb0HO4mgo0/2BTMXLUiasCBXm4er/5XlArd5Q+JXD0c6DjKRy9HAbR1SDHSb1EWiUsVXFmyXEkFKGCXsDRQBDkxYXluJGWU3oMRz0BdaZmLSQKFpJhHQg3IkedcxYSV0exNURJwlEveW1f2mpW3wtS2oWr64E0j+LoKzLaGdo52oetMpb8sAU1x7uw1Y2tUUoSGfUyoj3NSm+aVsIYn9t6nA6+xHCMBFDCJs5v+FwC2vHoBtqAz4hgE+MVqnSykg6qgLhIlU/ZZPoXW8+b83qfErj6AEe3yEtMSRQl0ppgSFMMqYqlKiWJSYmcREY3cHWaK2pd2jK62BwD9GgjWb2HpZ9w9A+GimQ0iqsKtkawdQNL35PVCVJaH17sroV7bpZEqzNPM4JlczNlOmjlEaL4TFCkBZctxr2vgos+zR724zQSYD7Ex2kjv4PXQM9m1tP8DCzvktXOf7d34v/MxvwuAAAAAElFTkSuQmCC',
    _MetricIconKind.deaths: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAEiUlEQVR42rWX24tVdRTHP79zzngfsQy0QiqswOwiJAZS+FBSD0VCEPVU1IuBT0VvwRRUhIV/gAVBEIWXHrIgkNKIisQQIsMSGXXmXPY+l7mrcznn08PZZzvjzJk53n6w2fC7rPv6rrUC17I0AK2vtRqEIDd9aQbNtDnLXi253FUyzxJCHYDY+wncSZ0ciylzidOEMJZYhxtvjX2JdrHbKHmAsgVipayUHCb2V4Z85WbYPKQmL/gWkRe5kDLOU/Q8RSe5oNSUmnvJuyxxVbiRmr9OxQaxEnuYos9xzvUUvIvYJ4j9krwNRpSKn0wL1usMOIDI9eQtMaBEfoUum/N+wd2UbFBynNhtM2hcowBN7Uu+w6hS9D9GXAPAcbvSjNAcPWb420WU/IWLSsG9nQiQWyDXG2iOiK10ITn20x2iJBsmZ2BAc2+CkgeRxwlsouJKQhhGQ7usmN88IUgfK4G1jBOoc3Jev2ogSy/jANwKdLcotXuysH+WMQVMkQUCixe8P8GKBCMnmGIKgHfbX8/Mq71mWM0odc7ShcDWxJSzNfqTDCFIlq0sQeQsa6jSY4b38PqCMPY1akpklSG3pmf7zCZB2LxX8TEiYwaVyF0AHDF3PVkQ0EDkCor+xqgSeYqK22fdrbmNov8wrJQ8wTlvaQbf/CxCR1gQQoPITeT4hsXcwxAXyXKIKY6TQRbxCBM8z0q6uUSRpexgeTiWvr0BFbBp4n43UfUINaWhTCrjyb+qDHmUgo9eDQCFDpnPrPU1n2OCp5B1ZFhCgzyL+JE+DrEpjM2omjNxZVaVXAiIMimhkg+RYwuXuI9RlpBjKRm+oI/v2TwNlI7bdQVIzWQ+DyjNDr6m2Z9k0P30O8ygMpGYXGXYP+gxh2bRQK+rLjNM3rdccdwuIld02m4106fqB1QcS8tv3rNU/J6ynzPiZ8Q+O80tu5j0BJGvpq5rxc4pb6PmAWr+TsUN7WOkqXkW7aLspwwljCN/JvZlRr2dnisetgQe8FumlNgLVN2Znve7mrKHGVTGNBV6zvattRn5NgNKQam6h7Ldc/aFmkkFqriByJNESuw4ZXdyxjVU/ImKJt3T+2kVbVv7z/sgkXHa3Vw+z7UtRK39ohspeZqaUnKAYiJQTYndPSu+5hQg9iNGlYJnOO261C2dYsWQ9xN7jH7r5J2i4CSxHyawnb2SeWZa8WlQtps628kgcJD7Qh9HmZ3Tc639iXa95IEBskiDSTI0kH5eDHWgTQq2tC/5MH2OUFbK7kBD2hN2kjm9rqLsD9SUvBP0O0BRqXqJsm/M6DHnFKDgMxStc96xjiG15dNeV1Hxu0T4ps+LbiHyv6SRHU+zYxbNlv+KvkRFOecIhTRfw4ICHDFHxa8ZTKK96p60DFfdSNl/KStVJ6n69HSeLUlafullKUMs5wxTRB0XqzvJEriDxdTJ8DGrw5scTfrJ1eEkF3kB+YtFDDGZdEn72/lx0M0Meu9VDqow4N3kfZqeZCBp7e9LsWUtBR/ojFhrIrr2yXnuGOtoWGm1Wdc2NWfbMuiZe6r+H7GJdwuWjGnuAAAAAElFTkSuQmCC',
    _MetricIconKind.assists: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAFbklEQVR42u2XW4hdZxXHf98+ZyZJkybp0HilSYsVa9IL2haLoUV8qPpQCsWKVAWLmKoP9fYgoeAEqfdKRUVE7EOsICTiS8ViwI4P3krSWkgrTUjMTGbOZZ99bnM9M+fMOT8fzj63SdKkor7ogsPZfPv71lrfWv//WmvD/2WjaGDKLBpd8X7NpL8IDRfZE6HZi767rPLLGd4ok0YcGVq/jNHsBRtfYYzr+CBwihBOoYEQvOBkd61N3WtYYg8RY2Sps4szhNBJdWYIoU3V3QTuYCfPAqtD50du1PU69gFaStU/kvNaNOKEY0yZ5YgZpswyacSM11DwIIknSVyjrCRWSPwNRe9Hu5cruJWiv0Wl6IERW8AgPEfM8JHQJvb7ZHiUNQJZXiWiBGQJiETpqRZNJtjJzTSBFn+nzQqBPUywi0WgyZ/I8AodbqXNXYwhcJhd4WE06kVpkIIH6YZtnBtpAYHTdHg7Y9xEB4iAJm06BCBiO7DMiwQO0uRFlmmynWuZ537aPMJm9rOV/awAy/yDdfawmbcxZZYQ1kcj0MvzeScY52/IDprs52oiGuzo7mGJLHfS5hBbeAttjrGFT7ItFC7Ax3knuJp30eCtjFNgkTk28RwwziK38o6QG8VWj3J57yC2Q8W/jCC5++4eyp5iRUn8JWW3p0zYxKRRSsOxizIDoOLvqSkl7x6xOQKKoh+npcQ+la53U5T4EBWXWFFKPoFmGSbXn92ygfMh/e861dX9I9aVnJ8ettk18IdUXYd9ZAA5CUAU1ql6N/Az2ozT4Mvs4kkgQiD2XuRhIq4jNkeHXxDCM336dQ31XDtJAGTfiE1CWjw0IvYZlpSa7+/fqOxPWVPm/FJ/7ZybqTpJyQ5NpeIqq0pFKfiV/g2Hi1Xee5hXEn/Xp7KGQS7O+AZizxJb57w39o2V/DkNO8z4CJqh6C2U/BVrSmydnJ+n4M3M+TkSF1lQSj42lI6uA9PeQGyFkjNM++YBDnobZr2NxCYlj/Oy2/ogLHgfdTsUbZL4V4ouoFL2JSruHwFawfsoW2dJiX0cDGkPiMh5FYnPU7HFjLcPcDCVAi32wzSVooeHGlJI0/Apap4iZ5uSM5T9LrFvGgFqT2I/QMUSK0rVbwGpDQNFn6KpFHxwaL2fo2/Sts2sXwTgZcdHesSUO5l2L3UnLmBP4u1U/FB/veb7KJtnVan6ZN/JvF+nZZu83xicHyj5Hm0l9jhVbxl4uJGz6cHTbkIjzrmZeZ+nYZuCj/b3zPseKk6zohQ9SuzT5F1kXSn51WEHumisupvEZ1lTar5K7G0jIdYwQO4GZ4oeoGqLslL0C0PpeC+xOSrKvFJ2msRDxG4bbdW9hxNeRZzSruw5Eu+8wIluUXkjdR+j5Lv7xhI/Q9UmZTuUhpwo+zQLtpn1EKUU/ZcYMKL+jUr+kIZS9RxF7+o70UtXxY+iUvMM1TRSPScqrlJUCn6Nog9RME/JNnn3pnrGLj2kmBYkzVL2CVaVsvmh+t09XHMnOY/SUCqepuK+vo6iPyaxQ01paQrE76DZPqZeU4bzXPLbNJSaeQppdTyR1vaqO4g9xoKSeJK870yR/gMWlDmfI/YnVP3EAMRXOhNq4EhaSmMfZzmddmZTqr3k1jTkByjbpqwUnCP21xTskLjMQhryK5gLX9uJblgnWVQSa+R9IH2/hZxHqSlzHqdshRVl3hmKfizdM37J9vy6Ru4upQ6yqORtUfQwBY+ls8FZCl5P4k3E3stZd//rt76cE4mfpe4sDWVRqfoC8ylLLjbgXoGE1/F9EAihQ8Hrkb1ErNHgBW4I9aFK2e34vbH8P/DVlLlk/fgvfrpFaafM/Pvy/L8s/wQOUC08StOkgAAAAABJRU5ErkJggg==',
    _MetricIconKind.impact: 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAD9ElEQVR42r2WXYhUdRjGf2dmFl3XMAQ/6EOj7OMiK5BugqC0G8ughIwgs6DLLroIAwu8sC/LIgi86cKrwA8IM+qmYG9EiFZIKqqNVRp3z5lzZnZmd11rdmZnfl3M7HGyXTWb2ffucM75v+/zPs//fd6AboUGQGbuiSBosqgRzFvQIsReM61kBiRuY9zXKHrP4iTXIE1ecj9lm/yllBym4m297UQreYZBc8Qe4E8lcoxRf2RKid3e/i7bW+SJB7iolCwQ+wKxv5BY4ax396YDc8iPmqXgB0wrRSsU3Uzep6kpkccvFdkT5EDB95lWxi0SuQ2A0CPMKGO+3P32dyJPfI9pJbZM6OMA/OEdhMbEjvO7G9r/ZLqbvIV8PxeUcUskbk2vYuhOZpTIz9Ecmk079r/omEuuGcJ28sQK532i/b4PDSh6mJoSu/OKM+OyyF3DeA0IgiaRb7Oc3dQoA7u4NfiKIfsIgjoFb6fJFkqUaDJC2XXMkAWkCiwjR5Vx1geV60EeEPkWU0riBKM+2X6fS0VW8kUuKmNWiSwTOUHkBKGTRE4x6iQTniH2ocu1kbsG5PsY4A3qVKjzErcEX6I5gmA2PajJGZqcJMdqsjTbdiQBGWCaOutYyn3U2QWcmsc5/oU8SwCMuY9JJXGSvE+lyOeLo/aTdyXnvJGyKxh2FT84QOSzlIwo2yDxuatfzzlUoXuZUsadJEzHal8qyE5BXa7wueeSj5FYYloJfYejZlNa50U+52wF32RCKZmkQ+bqogkIgCH7AEh8mJIhF5XYDxcay0FHC7PsCBoUfZ6AQ8wyTY13qXMcuYEMs/S1v82QZZYZvuNXdgSNDhBZgqBB3gfp5xgDrGeag+R5lU002ouKLMBhi5fYT6kro84QeYGCEtpgzCaRDSKbnLdGwSoTvp4iG2xrI/JeYoepKomH+NolVzKlS4J6hlZldQ5SZTVLWJOuV5fYzpCjRpO1DLCBGhsBOE2OR4M6iXchh7mROylzjJhX2EoNzfzHFc0Mp+xn2CUMupRBl3LKfoZcxpDLCP2iLaztKbIx1xE5RFWJPcGIK67Pjm2LaaExes4HSKwSOcI51wKQ92YSTzKjxH5L3pX/oLUrMXdYwT00lNBPAJhyFbHfMKMknqToTd11ws42tgbLEBWl4BZ+cjmxJ6gqBU9Tdj1AKsguFpBpK3wzE0rB7xl2FZGftS3453QT7iryzvvdKuBjZm0Su5vYj6grRX+j4MbeLqAAI66h6DCxZQoeYVIpmid0U++Sdx6cuJXYBmetECvjhh322qPknZzG3k/FuL2ChxTc0hvBXYmG8z5C2T2UU84zLFosZLmLGi0/z3YT+d8F9heBAdtFYQAAAABJRU5ErkJggg==',
    _MetricIconKind.accuracy: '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',
  };

  @override
  Widget build(BuildContext context) => Image.memory(
    base64Decode(_png[kind]!),
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    color: white ? Colors.white : null,
    colorBlendMode: white ? BlendMode.srcIn : null,
  );
}


const Map<_MetricIconKind, String> _officialMetricPng = {
  _MetricIconKind.kills: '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',
  _MetricIconKind.deaths: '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',
  _MetricIconKind.assists: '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',
  _MetricIconKind.impact: 'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAE5UlEQVR42u1bT2vbSBR/o1EM8mZBqOAPkMJeeix78KGwUJseelhCcQu5pzkUem0vS1r6DQxZ2O7dsA1pKbQH07oUesipX6CH/QCFCMF2PZBInj3YE8ajGWkkzUjy0gETW55I83vv9968P2OA76OlgwLyz+JtoG8xu+SfxdumH4Pahts/i7ejK+63LLDRFfebqec5bQPP/w1O6bmKHTwzNp4BKm1HHhytzSPwwDQTWimAyEW74MEf0rn/0J5JIbTCBKKPr4kOeMaKvQDP/zdOkLf3v28497LAy1iw0QzYeXPRYe+V4GN6bHMNbpNaD/NoT+AAAAG4MLIlEKcp8KAB3o/pK9iig7XrF+j9cIbJRu4CRcHLvjdp/7UyoLDmASClfQv+wGkteNng6L+xPkAXfOSiXXDRaE2QMX31uRvjjRCAGNfngd/5tPiLfRw9lgQ6K/qHfdSJAvdfUwkRaivtox/RV3HeaOpM3t1MPJPZIGqrzYsCMO39rZlAWfAMVHBKz8UskPf+UTA16gRR2zSvoj+bb1L7RhlQBXweqMytUeFwaxeAVkqrAM9nhFn0ZyDFlygE2XuryZDuViezef5/wz7qiHs/XKD3ABQAAIYzTF7chcXVN/HW9bmbvLgLi/v7gJ7/uZxwf39p0lvPASaabEBN0z5XeAQOSq1NtrVKTM1t2uaZCfTGmESPkkFKJxoFEqlJxjDga4i9MSaRKR9QeqsLpsS0F1cbNxpFHhyxyvKXpygx4gR/OqS4KHjmIP3wlqe67+AJ0KW9mxVC2EedrB0CNUH71Dg5wf4vv3qX9xTT4AKAi9YPizlBcaEZiQ2TvI4ARMH2xpjEP8c47KNOcErP2V9+Dn9/ZUE1psc7H+g+m1taAEU0L4LXsfmqPb/Ig6M87avW4pim/TJdXTo7XYfH5oov2bzh7CVJrUcCXtw+VWtBTYW3pcbhoeM//K1rcj2O9TKWoZgdAGB07RoyrQxkEjxzWPx7/ppOZGYj3C4VCq89UExPC2peNfYCPP8doYVp8NHH1wTu3ElKZ4NrDxSzs9X2clm3rzAmYdK3LATfXHM1IcurcfZxc51QyHdXa/120m6d5pbBWZmitJphyPFt0cBlwsCqN+JldU30vNjpkcToF5IfxD5kmGNNj8bhM2dhDSwB7AZ5PwqRbVduqRie7v3g6TBd8laBLywdUBQ8A6UYngQO28EmYdKNgSuoGr5UMsXN7eUxZm0PfYj+85fFBUF6jI7X1ivG9AD4KpgTQ7aSqXnIZkCdhaeKyWljYR53RYzxPxQuczxjOXpKi4PlnWHOCRoulkkaHtGago/kVWzaiOaoqVIh5etWc3qoJVGFA2EcdnVMeuuBtDOvNUXmjoxx4GzUGa6FwcErPZclS3imQOsHbzwUy6K+K7+sED2DxoGRWny/7YGQ9wK0wgNn/cIaJiv4mqzmtNYF3NxNPGvoaqCu2VgC53l+V1tZVUbYtALbo3hgTaRlNk/Z1gjfqBBkDvj5M9Opx4rkf2sxvF8wxYPxsnkn/DM37Z/E2oNUxkJqHlVNiquguy+HVTX3jAsjNABU2bzKza5UALpnAvifwQOwSNQncqgnw+QDf228beOv1gBQjgikBuL1oyuHVO05OsCgQGz9+/j4qjv8AotAR5FsG5TIAAAAASUVORK5CYII=',
  _MetricIconKind.accuracy: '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',
};

class _OfficialMetricIcon extends StatelessWidget {
  const _OfficialMetricIcon({required this.kind, this.size = 16, this.white = false});
  final _MetricIconKind kind;
  final double size;
  final bool white;

  @override
  Widget build(BuildContext context) {
    // O PNG de Impacto no pacote Base64 legado está truncado. Até substituir
    // o arquivo binário pela fonte íntegra, reutiliza o ícone vetorial/PNG
    // legado já validado, sem interromper a renderização dos demais quatro.
    if (kind == _MetricIconKind.impact) {
      return _MetricIcon(kind: kind, white: white, size: size);
    }
    final icon = Image.memory(
      base64Decode(_officialMetricPng[kind]!),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
    );
    return white
        ? ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            child: icon,
          )
        : icon;
  }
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
    this.onDeleteMany,
  });
  final AppStrings strings;
  final List<MatchRecord> records;
  final Future<void> Function(MatchRecord) onSave;
  final Future<bool> Function(List<MatchRecord>) onSaveBatch;
  final Future<void> Function(MatchRecord) onEdit;
  final Future<void> Function(String) onDelete;
  final Future<bool> Function() onDeleteAll;
  final Future<bool> Function(List<String>)? onDeleteMany;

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

  final _historySearchController = TextEditingController();
  final Map<String, int> _historyVisibleCounts = {};

  @override
  void dispose() {
    _score.dispose(); _kills.dispose(); _deaths.dispose(); _assists.dispose();
    _accuracy.dispose(); _impact.dispose(); _historySearchController.dispose(); super.dispose();
  }

  String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  String _modeForMap(String map) => MatchRecord.modeForMap(map);

  Future<void> _editHistoryMatch(MatchRecord record) async {
    final edited = await _showProfileMatchEditor(
      context, widget.strings, record, showMetricIcons: true);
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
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

  Future<void> _deleteHistoryMonth(String monthKey) async {
    // Always delete every record from the selected calendar month, even if
    // the history search field is currently filtering the visible cards.
    final monthRecords = widget.records.where((record) {
      final key = '${record.date.year.toString().padLeft(4, '0')}-'
          '${record.date.month.toString().padLeft(2, '0')}';
      return key == monthKey;
    }).toList();
    if (monthRecords.isEmpty) return;
    final monthLabel = _historyMonthLabel(monthKey, widget.strings.language);
    final count = monthRecords.length;
    final confirmationText = widget.strings.language == 'en'
        ? 'Delete all $count matches from $monthLabel? This action cannot be undone.'
        : widget.strings.language == 'es'
            ? '¿Eliminar las $count partidas de $monthLabel? Esta acción no se puede deshacer.'
            : 'Excluir as $count partidas de $monthLabel? Esta ação não pode ser desfeita.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('confirmDelete')),
        content: Text(confirmationText),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            key: const Key('history-month-delete-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: CodmColors.loss,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ids = monthRecords.map((record) => record.id).toList();
    var ok = true;
    if (widget.onDeleteMany != null) {
      ok = await widget.onDeleteMany!(ids);
    } else {
      for (final id in ids) {
        await widget.onDelete(id);
      }
    }
    if (!mounted) return;
    final message = widget.strings.language == 'en'
        ? (ok ? '$count matches deleted from $monthLabel.' : 'Could not delete this month.')
        : widget.strings.language == 'es'
            ? (ok ? 'Se eliminaron $count partidas de $monthLabel.' : 'No se pudo eliminar este mes.')
            : (ok ? '$count partidas de $monthLabel excluídas.' : 'Não foi possível excluir este mês.');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
    ));
  }

  Future<void> _deleteAllHistory() async {
    if (widget.records.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CodmColors.panel,
        title: Text(widget.strings('deleteAllTitle')),
        content: Text(widget.strings('deleteAllWarning')),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.strings('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CodmColors.loss),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.strings('deleteAll')),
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

  Widget _manualGroup(IconData icon, String title, Widget child) => Container(
    key: ValueKey('manual-group-$title'),
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFF04111D),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFF10445D), width: 1),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Icon(icon, color: CodmColors.accent, size: 19),
        const SizedBox(width: 7),
        Expanded(child: Text(title,
          softWrap: true,
          style: const TextStyle(color: Colors.white,
            fontSize: 11, height: 1.15, fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 5),
      const Divider(color: CodmColors.accent, thickness: 1, height: 1),
      const SizedBox(height: 7),
      child,
    ]),
  );

  Widget _manualField(TextEditingController controller, String label,
      {String? hint, Key? key}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FieldLabel(label),
      TextField(
        key: key,
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: CodmColors.line.withValues(alpha:.9)),
          ),
        ),
      ),
    ],
  );

  Widget _manualMetricField(TextEditingController controller, String label,
      Color accent, {String? hint, Key? key}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFF071B2A),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF10445D)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _OfficialMetricIcon(
          kind: label == widget.strings('kills') ? _MetricIconKind.kills
            : label == widget.strings('deaths') ? _MetricIconKind.deaths
            : label == widget.strings('assists') ? _MetricIconKind.assists
            : label == widget.strings('impact') ? _MetricIconKind.impact
            : _MetricIconKind.accuracy,
          size: 16,
          white: true,
        ),
        const SizedBox(width: 4),
        Flexible(child: Text(label,
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CodmColors.muted,
            fontSize: 8, height: 1.05, fontWeight: FontWeight.w800))),
      ]),
      SizedBox(
        height: 38,
        child: TextField(
          key: key,
          controller: controller,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: const TextInputType.numberWithOptions(decimal:true),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
          decoration: InputDecoration(
            hintText: hint,
            isDense: false,
            filled: true,
            fillColor: const Color(0xFF0B2230),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1B5269), width: 1)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1B5269), width: 1)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: accent, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
        ),
      ),
    ]),
  );

  Widget _manualOutcomeButton(String value, String label, bool isWin) {
    final selected = _outcome == value;
    final color = isWin ? const Color(0xFF00C853) : const Color(0xFFFF416C);
    return InkWell(
      key: Key(isWin ? 'manual-entry-result-win' : 'manual-entry-result-loss'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _outcome = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha:.14) : const Color(0xFF071522),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : color.withValues(alpha:.55), width: selected ? 1.6 : 1),
        ),
        child: Row(children: [
          Icon(isWin ? Icons.emoji_events : Icons.dangerous, color: color, size: 17),
          const SizedBox(width: 5),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: selected ? color : Colors.white,
              fontSize: 11, fontWeight: FontWeight.w900))),
          Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? color : CodmColors.muted, size: 16),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return ListView(padding: const EdgeInsets.all(11), children: [
      _SectionTitle(s('matches'), sectionKey: 'matches'),
      const SizedBox(height: 7),

      MatchBatchQueue(
        strings: s,
        onSave: widget.onSave,
        onSaveBatch: widget.onSaveBatch,
        metricIconBuilder: (kind, size) => _OfficialMetricIcon(
          kind: switch (kind) {
            'kills' => _MetricIconKind.kills,
            'deaths' => _MetricIconKind.deaths,
            'assists' => _MetricIconKind.assists,
            'impact' => _MetricIconKind.impact,
            'accuracy' => _MetricIconKind.accuracy,
            _ => _MetricIconKind.kills,
          },
          size: size,
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 1),
        child: Row(children: [
          const Icon(Icons.assignment_add, color: CodmColors.accent, size: 24),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s('manualEntryTitle'), style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900,
            )),
            Text(s('manualEntrySubtitle'), style: const TextStyle(
              color: CodmColors.muted, fontSize: 11, fontWeight: FontWeight.w600,
            )),
          ])),
        ]),
      ),
      Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _manualGroup(Icons.sports_esports, s('matchInformation'), Column(
            children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _FieldLabel(s('date')),
                  SizedBox(height: 42, child: FilledButton.icon(
                    key: const Key('manual-entry-date'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0B1D35),
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final value = await showDatePicker(
                        context: context, initialDate: _date ?? DateTime.now(),
                        firstDate: DateTime(2018), lastDate: DateTime.now(),
                        builder: (pickerContext, child) => Theme(
                          data: Theme.of(pickerContext).copyWith(
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                                foregroundColor: Colors.white,
                                textStyle: const TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (value != null) setState(() => _date = value);
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(_date == null ? s('chooseDate') : _dateText(_date!)),
                  )),
                ])),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _FieldLabel(s('map')),
                  SizedBox(height: 42, child: DropdownButtonFormField<String>(
                    key: const Key('manual-entry-map'),
                    isExpanded: true,
                    initialValue: _map.isEmpty ? null : _map,
                    dropdownColor: CodmColors.panel2,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: CodmColors.line.withValues(alpha:.9)),
                      ),
                    ),
                    items: _maps.map((m) => DropdownMenuItem(value: m,
                      child: Text(m == 'DESCONHECIDO' ? s('unknownMap') : m,
                        overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                    )).toList(),
                    onChanged: (v) { if (v != null) setState(() => _map = v); },
                  )),
                ])),
              ]),
              const SizedBox(height: 3),
              _manualField(_score, s('score'), hint: '250-200', key: const Key('manual-entry-score')),
            ],
          )),
          const SizedBox(height: 7),
          _manualGroup(Icons.bar_chart_rounded, s('playerPerformance'), Row(children: [
            Expanded(child: _manualMetricField(_kills, s('kills'), const Color(0xFF00E676),
              key: const Key('manual-entry-kills'))),
            const SizedBox(width: 6),
            Expanded(child: _manualMetricField(_deaths, s('deaths'), const Color(0xFFFF416C),
              key: const Key('manual-entry-deaths'))),
            const SizedBox(width: 8),
            Expanded(child: _manualMetricField(_assists, s('assists'), CodmColors.accent,
              key: const Key('manual-entry-assists'))),
          ])),
          const SizedBox(height: 10),
          _manualGroup(Icons.track_changes, s('matchStatistics'), Row(children: [
            Expanded(child: _manualMetricField(_impact, s('impact'), CodmColors.accent,
              key: const Key('manual-entry-impact'))),
            const SizedBox(width: 7),
            Expanded(child: _manualMetricField(_accuracy, s('accuracy'), CodmColors.accent,
              hint: '20.9', key: const Key('manual-entry-accuracy'))),
          ])),
          const SizedBox(height: 10),
          _manualGroup(Icons.flag_rounded, s('result'), Row(children: [
            Expanded(child: _manualOutcomeButton('VITÓRIA', s('win'), true)),
            const SizedBox(width: 9),
            Expanded(child: _manualOutcomeButton('DERROTA', s('loss'), false)),
          ])),
          const SizedBox(height: 9),
          SizedBox(height: 48, child: OutlinedButton.icon(
            key: const Key('manual-entry-save'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFF020B15),
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF15506A), width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
            ),
            onPressed: _save,
            icon: const Icon(Icons.save_outlined, color: CodmColors.accent, size: 19),
            label: Text(s('save')),
          )),
          const SizedBox(height: 8),
          Text(s('required'), style: const TextStyle(color: CodmColors.muted, fontSize: 10)),
        ],
      )),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: _SectionTitle(s('history'), sectionKey: 'history')),
        if (widget.records.isNotEmpty)
          TextButton.icon(
            key: const Key('history-delete-all'),
            onPressed: _deleteAllHistory,
            style: TextButton.styleFrom(foregroundColor: CodmColors.loss,
              visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 7)),
            icon: const Icon(Icons.delete_sweep_outlined, size: 17),
            label: Text(s('deleteAll'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
          ),
      ]),
      const SizedBox(height: 8),
      if (widget.records.isNotEmpty)
        Padding(padding: const EdgeInsets.only(bottom: 9), child: TextField(
          key: const Key('history-search'), controller: _historySearchController,
          onChanged: (_) => setState(() => _historyVisibleCounts.clear()),
          style: const TextStyle(color: CodmColors.text, fontSize: 12),
          decoration: InputDecoration(
            hintText: s.language == 'en' ? 'SEARCH MAP, MODE OR RESULT' : s.language == 'es' ? 'BUSCAR MAPA, MODO O RESULTADO' : 'BUSCAR MAPA, MODO OU RESULTADO',
            prefixIcon: const Icon(Icons.search, color: CodmColors.accent, size: 18), isDense: true, filled: true, fillColor: CodmColors.panel,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CodmColors.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CodmColors.line)),
          ),
        )),
      if (widget.records.isEmpty)
        _Panel(child: Text(s('noMatches'), style: const TextStyle(color: CodmColors.muted)))
      else ..._buildHistoryGroups(context, s),
    ]);
  }

  List<Widget> _buildHistoryGroups(BuildContext context, AppStrings s) {
    final query = _historySearchController.text.trim().toLowerCase();
    final ordered = widget.records.where((record) => query.isEmpty ||
      record.map.toLowerCase().contains(query) ||
      record.mode.toLowerCase().contains(query) ||
      record.outcome.toLowerCase().contains(query) ||
      record.score.toLowerCase().contains(query)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final groups = <String, List<MatchRecord>>{};
    for (final record in ordered) {
      final monthKey = '${record.date.year.toString().padLeft(4, '0')}-${record.date.month.toString().padLeft(2, '0')}';
      groups.putIfAbsent(monthKey, () => <MatchRecord>[]).add(record);
    }
    final monthKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    if (groups.isEmpty) {
      return [_Panel(child: Text(
        s.language == 'en' ? 'NO MATCHES FOUND' : s.language == 'es' ? 'NO SE ENCONTRARON PARTIDAS' : 'NENHUMA PARTIDA ENCONTRADA',
        style: const TextStyle(color: CodmColors.muted)))];
    }
    return [
      for (var groupIndex = 0; groupIndex < monthKeys.length; groupIndex++)
        _Panel(
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: PageStorageKey<String>('history-month-${monthKeys[groupIndex]}'),
                initiallyExpanded: groupIndex == 0,
                tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
                childrenPadding: const EdgeInsets.fromLTRB(13, 0, 13, 14),
                leading: const Icon(Icons.calendar_month, color: CodmColors.accent, size: 17),
                title: Text(_historyMonthLabel(monthKeys[groupIndex], s.language),
                  style: const TextStyle(color: CodmColors.text, fontSize: 11, fontWeight: FontWeight.w900)),
                subtitle: Text('${groups[monthKeys[groupIndex]]!.length} ${s('matches').toLowerCase()}',
                  style: const TextStyle(color: CodmColors.muted, fontSize: 9)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MatchActionButton(
                      key: Key('history-month-delete-${monthKeys[groupIndex]}'),
                      tooltip: s.language == 'en' ? 'DELETE MONTH'
                          : s.language == 'es' ? 'ELIMINAR MES' : 'EXCLUIR MÊS',
                      onPressed: () {
                        _deleteHistoryMonth(monthKeys[groupIndex]);
                      },
                      icon: Icons.delete_rounded,
                      color: CodmColors.loss,
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.expand_more, color: CodmColors.muted, size: 20),
                  ],
                ),
                children: [
                  for (var index = 0; index < (groups[monthKeys[groupIndex]]!.length < (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30) ? groups[monthKeys[groupIndex]]!.length : (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30)); index++)
                    _AnalysisMatchCard(
                      key: Key('history-card-${groups[monthKeys[groupIndex]]![index].id}'),
                      record: groups[monthKeys[groupIndex]]![index],
                      strings: s,
                      won: RegExp(r'VIT[ÓO]RIA|VICTORIA|VICTORY', caseSensitive: false)
                        .hasMatch(groups[monthKeys[groupIndex]]![index].outcome),
                      keyPrefix: 'history',
                      entryDelay: Duration(milliseconds: index * 70),
                      entryDuration: const Duration(milliseconds: 640),
                      animateEntry: index < 8,
                      onEdit: () => _editHistoryMatch(groups[monthKeys[groupIndex]]![index]),
                      onDelete: () => _deleteHistoryMatch(groups[monthKeys[groupIndex]]![index]),
                    ),
                  if (groups[monthKeys[groupIndex]]!.length > (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30))
                    Padding(padding: const EdgeInsets.only(top: 7), child: OutlinedButton.icon(
                      key: Key('history-load-more-${monthKeys[groupIndex]}'),
                      onPressed: () => setState(() => _historyVisibleCounts[monthKeys[groupIndex]] = (_historyVisibleCounts[monthKeys[groupIndex]] ?? 30) + 30),
                      icon: const Icon(Icons.expand_more, size: 17),
                      label: Text(s.language == 'en' ? 'LOAD 30 MORE' : s.language == 'es' ? 'CARGAR 30 MÁS' : 'CARREGAR MAIS 30'),
                      style: OutlinedButton.styleFrom(foregroundColor: CodmColors.accent, side: const BorderSide(color: CodmColors.line)),
                    )),
                ],
              ),
            ),
          ),
        ),
    ];
  }
}

String _historyMonthLabel(String key, String language) {
  final parts = key.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  const pt = ['JANEIRO','FEVEREIRO','MARÇO','ABRIL','MAIO','JUNHO','JULHO','AGOSTO','SETEMBRO','OUTUBRO','NOVEMBRO','DEZEMBRO'];
  const en = ['JANUARY','FEBRUARY','MARCH','APRIL','MAY','JUNE','JULY','AUGUST','SEPTEMBER','OCTOBER','NOVEMBER','DECEMBER'];
  const es = ['ENERO','FEBRERO','MARZO','ABRIL','MAYO','JUNIO','JULIO','AGOSTO','SEPTIEMBRE','OCTUBRE','NOVIEMBRE','DICIEMBRE'];
  final names = language == 'en' ? en : language == 'es' ? es : pt;
  return '${names[month - 1]} $year';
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
    // Taxa de vitórias: abaixo de 50% = vermelho; exatamente 50% = amarelo; acima de 50% = verde.
    final winRateColor = roundedRate < 50
        ? CodmColors.indicatorBad
        : roundedRate == 50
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
                  value: ((kd ?? 0) / 2).clamp(0.0, 1.0), label: strings('kd'),
                  display: CodmStatsCalculator.formatKd(kd ?? 0), color: kdColor),
              const SizedBox(width: 18),
              _ProfileRing(animationVersion: animationVersion, circleKey: const Key('profile-ring-impact'),
                  value: (impactKd / 2).clamp(0.0, 1.0), label: strings('impactKd'),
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
                ('0.00–1.29', CodmColors.indicatorBad),
                ('1.30–1.49', CodmColors.indicatorMedium),
                (strings.language == 'en' ? '1.50 OR HIGHER' : strings.language == 'es' ? '1.50 O MÁS' : '1.50 OU MAIS', CodmColors.indicatorGood),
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
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(ctx), child: Text(strings('cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(ctx, controller.text), child: Text(strings('saveName')),
        ),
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
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3200));
  late final AnimationController _edge = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 2400));
  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      _pulse.repeat(reverse: true);
      _edge.repeat(reverse: true);
    }
  }
  @override
  void dispose() { _pulse.dispose(); _edge.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_pulse, _edge]),
    builder: (context, child) {
      final phase = Curves.easeInOut.transform(_pulse.value);
      final edgePhase = Curves.easeInOut.transform(_edge.value);
      final border = Color.lerp(
        const Color(0xFF087DA5), const Color(0xFF27EAFF), phase)!;
      final glow = .30 + phase * .42;
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF071521),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(color: const Color(0xFF00BEFF).withValues(alpha: glow),
              blurRadius: 6 + phase * 4),
            BoxShadow(color: const Color(0xFF00BEFF).withValues(alpha: .08 + phase * .09),
              blurRadius: 23),
            const BoxShadow(color: Color(0x59000000), blurRadius: 15,
              offset: Offset(0, 7)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _MapCardEdgePainter(phase: edgePhase)),
                ),
              ),
            ],
          ),
        ),
      );
    },
    child: widget.child,
  );
}

class _MapCardEdgePainter extends CustomPainter {
  const _MapCardEdgePainter({required this.phase});
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    final opacity = .72 + phase * .28;
    final rect = Rect.fromLTWH(5, 1, size.width - 10, 2);
    final paint = Paint()
      ..color = const Color(0xFF00E8FF).withValues(alpha: opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + phase * 3);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);
    final bright = Paint()
      ..color = Colors.white.withValues(alpha: .20 + phase * .55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 1, size.width - 16, 1), const Radius.circular(1)), bright);
  }
  @override
  bool shouldRepaint(covariant _MapCardEdgePainter old) => old.phase != phase;
}
class _MapKdBars extends StatefulWidget {
  const _MapKdBars({required this.map, required this.color});
  final String map;
  final Color color;
  @override
  State<_MapKdBars> createState() => _MapKdBarsState();
}
class _MapKdBarsState extends State<_MapKdBars>
    with TickerProviderStateMixin {
  late final List<AnimationController> _pulses = List.generate(5, (_) =>
    AnimationController(vsync: this, duration: const Duration(milliseconds: 1800)));

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) {
      for (var index = 0; index < _pulses.length; index++) {
        Future<void>.delayed(Duration(milliseconds: index * 150), () {
          if (mounted) _pulses[index].repeat(reverse: true);
        });
      }
    }
  }

  @override
  void dispose() {
    for (final pulse in _pulses) { pulse.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = Color.lerp(widget.color, Colors.white, .48)!;
    return Transform(
      key: Key('analysis-map-kd-bars-${widget.map}'),
      transform: Matrix4.skewX(-.466),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) =>
        AnimatedBuilder(
          animation: _pulses[index],
          builder: (context, child) {
            final phase = Curves.easeInOut.transform(_pulses[index].value);
            return Padding(
              padding: EdgeInsets.only(right: index == 4 ? 0 : 4),
              child: ClipRRect(
                key: Key('analysis-map-kd-bar-${widget.map}-$index'),
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 8,
                  height: 22,
                  child: Stack(fit: StackFit.expand, children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.lerp(widget.color, Colors.white, phase * .42)!
                        .withValues(alpha: .84 + phase * .16),
                      border: Border.all(color: border),
                      boxShadow: [BoxShadow(
                        color: widget.color.withValues(alpha: .62 + phase * .38),
                        blurRadius: 6 + phase * 8,
                        spreadRadius: phase * .45,
                      )],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1, -1.2 + phase * 2.4),
                        end: Alignment(1, -.2 + phase * 2.4),
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: .10 + phase * .34),
                          Colors.transparent,
                        ],
                        stops: const [0, .5, 1],
                      ),
                    ),
                  ),
                  ]),
                ),
              ),
            );
          },
        ),
      )),
    );
  }
}

class _MapArrowContinuousRight extends StatefulWidget {
  const _MapArrowContinuousRight();

  @override
  State<_MapArrowContinuousRight> createState() => _MapArrowContinuousRightState();
}

class _MapArrowContinuousRightState extends State<_MapArrowContinuousRight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1650));
  // Deslocamento menor e linear para a direita; o fade nas extremidades
  // esconde o retorno do ciclo e evita o salto visual da seta.
  late final Animation<double> _slide = Tween<double>(begin: 0, end: 3.5).animate(
    CurvedAnimation(parent: _motion, curve: Curves.linear));
  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: .18, end: .92)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 18,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: .92, end: .92),
      weight: 64,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: .92, end: .18)
          .chain(CurveTween(curve: Curves.easeIn)),
      weight: 18,
    ),
  ]).animate(_motion);

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) _motion.repeat();
  }

  @override
  void dispose() { _motion.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    builder: (context, child) => Opacity(
      opacity: _opacity.value,
      child: Transform.translate(
        offset: Offset(_slide.value, 0),
        child: const Text('»', style: TextStyle(
          color: Color(0xFFF0FBFF), fontSize: 29, height: 1,
          fontWeight: FontWeight.w400,
          shadows: [Shadow(color: Color(0xFF00DFFF), blurRadius: 8),
            Shadow(color: Color(0xAA00DFFF), blurRadius: 16)],
        )),
      ),
    ),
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
    this.fillHeight = false,
    this.fallbackOnDecodeError = false,
  });

  final String map;
  final double width;
  final double height;
  final bool fillHeight;
  final bool fallbackOnDecodeError;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: fillHeight
        ? const BorderRadius.only(
            topLeft: Radius.circular(14),
            bottomLeft: Radius.circular(14),
          )
        : BorderRadius.circular(6),
    child: SizedBox(
      key: Key('map-thumbnail-${map.trim().toUpperCase()}'),
      width: width,
      height: fillHeight ? double.infinity : height,
      child: FutureBuilder<Uint8List?>(
        future: _MapArtwork.imageFor(map),
        builder: (context, snapshot) => snapshot.data == null
          ? const ColoredBox(
              color: Color(0xFF071521),
              child: Icon(Icons.map_outlined, color: Colors.white),
            )
          : Image.memory(
              snapshot.data!,
              key: Key('map-thumbnail-image-${map.trim().toUpperCase()}'),
              fit: BoxFit.cover,
              errorBuilder: fallbackOnDecodeError
                ? (context, error, stackTrace) => const ColoredBox(
                    color: Color(0xFF071521),
                    child: Icon(Icons.map_outlined, color: Colors.white),
                  )
                : null,
            ),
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

    // Usa uma cópia Base64 versionada da arte oficial do HTML. Isso evita
    // depender da declaração JavaScript externa durante o carregamento nativo.
    try {
      final unknownEncoded = await rootBundle.loadString(
        'assets/maps/unknown-map.jpg.b64',
      );
      final unknownImage = base64Decode(unknownEncoded.trim());
      for (final alias in [
        'MAPA NÃO IDENTIFICADO',
        'DESCONHECIDO',
        'UNKNOWN',
        'MAP NOT IDENTIFIED',
        'MAPA NO IDENTIFICADO',
        'DESCONOCIDO',
      ]) {
        images[alias] = unknownImage;
      }
    } on FormatException {
      // Mantém o fallback visual caso a arte esteja inválida.
    } on FlutterError {
      // Mantém o fallback visual se o asset não estiver disponível.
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
                : Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(color: CodmColors.panel),
                  ),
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
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings('cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(strings('saveName')),
        ),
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
    required this.label, required this.display, required this.color,
    });
  final Key? circleKey;
  final int animationVersion;
  final double value;
  final String label;
  final String display;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.sizeOf(context).width <= 380 ? 68.0 : 72.0;
    final ringId = circleKey is ValueKey<String>
        ? (circleKey as ValueKey<String>).value
        : label;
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
            builder: (context, progress, _) => Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: IgnorePointer(child: CustomPaint(
                key: Key('profile-ring-glow-$ringId'),
                painter: _ProfileRingGlowPainter(
                  progress: progress, color: color, trackColor: CodmColors.ringTrack),
              ))),
              SizedBox.expand(child: CircularProgressIndicator(
                value: 1, strokeWidth: 5,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation(CodmColors.ringTrack))),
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
      ]),
    );
  }
}

class _ProfileRingGlowPainter extends CustomPainter {
  const _ProfileRingGlowPainter({
    required this.progress, required this.color, required this.trackColor,
  });
  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ringRect = rect.deflate(3.5);
    final start = -1.57079632679;
    void drawGlow(Color tone, double sweep, double blur, double opacity) {
      if (sweep <= 0) return;
      final paint = Paint()
        ..color = tone.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawArc(ringRect, start, sweep, false, paint);
    }
    drawGlow(trackColor, 6.28318530718, 5.5, .72);
    drawGlow(trackColor, 6.28318530718, 2.2, .38);
    final sweep = 6.28318530718 * progress.clamp(0.0, 1.0);
    drawGlow(color, sweep, 7.0, .82);
    drawGlow(color, sweep, 3.0, .58);
  }

  @override
  bool shouldRepaint(covariant _ProfileRingGlowPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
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
      child: _HudIntro(child: Container(decoration: BoxDecoration(color: CodmColors.panel2,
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
                      : Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(color: CodmColors.panel,
                              child: Icon(Icons.map_outlined,
                                color: CodmColors.muted)),
                        )))),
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
                      value: average((r) => r.kills).toStringAsFixed(1), metric: _MetricIconKind.kills),
                    _MapDetailChip(label: strings('totalDeaths'),
                      value: average((r) => r.deaths).toStringAsFixed(1), metric: _MetricIconKind.deaths),
                    _MapDetailChip(label: strings('totalAssists'),
                      value: average((r) => r.assists).toStringAsFixed(1), metric: _MetricIconKind.assists),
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
        ]))));
  }
}

class _MapDetailChip extends StatelessWidget {
  const _MapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text, this.metric});
  final String label;
  final String value;
  final Color color;
  final _MetricIconKind? metric;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        if (metric != null) _MetricIcon(kind: metric!, white: true, size: 11),
        if (metric != null) const SizedBox(width: 3),
        Text(value, style: TextStyle(color: color, fontSize: 11,
          fontWeight: FontWeight.w900)),
      ]),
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
              foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings('cancel')),
          ),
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
            child: _HudIntro(child: Container(decoration: BoxDecoration(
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
                          Text(strings.outcomeName(record.outcome),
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
              ])))),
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

Future<void> _showMatchDetails(
  BuildContext context, AppStrings strings, MatchRecord record) async {
  final kd = CodmStatsCalculator.formatKd(
    CodmStatsCalculator.normalKd(
      kills: record.kills, assists: record.assists, deaths: record.deaths) ?? 0);
  final date = '${record.date.day.toString().padLeft(2, '0')}/'
      '${record.date.month.toString().padLeft(2, '0')}/${record.date.year}';
  final title = strings.language == 'en'
      ? 'MATCH DETAILS'
      : strings.language == 'es'
          ? 'DETALLES DE LA PARTIDA'
          : 'DETALHES DA PARTIDA';
  final modeLabel = strings.language == 'en'
      ? 'MODE'
      : strings.language == 'es' ? 'MODO' : 'MODO';
  Widget detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 112, child: Text(label,
        style: const TextStyle(color: CodmColors.muted, fontSize: 11))),
      Expanded(child: Text(value,
        style: const TextStyle(color: CodmColors.text, fontSize: 11,
          fontWeight: FontWeight.w800))),
    ]),
  );
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('analysis-match-view-dialog'),
      backgroundColor: CodmColors.panel,
      title: Text(title, style: const TextStyle(
        color: CodmColors.text, fontWeight: FontWeight.w900, fontSize: 14)),
      content: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          detail(strings('map'), record.map),
          detail(modeLabel, strings.modeName(record.mode)),
          detail(strings('score'), record.score),
          detail('KD', kd),
          detail(strings('kills'), record.kills.toString()),
          detail(strings('deaths'), record.deaths.toString()),
          detail(strings('assists'), record.assists.toString()),
          detail(strings('accuracy'), '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
          detail(strings('impact'), (record.impact ?? 0).toString()),
          detail(strings('result'), strings.outcomeName(record.outcome)),
          detail(strings('date'), date),
          detail(strings.mapAddedLabel(record.mapAddedAt ?? record.date), ''),
        ],
      )),
      actions: [
        FilledButton(
          key: const Key('analysis-match-view-close'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
            foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings('cancel')),
        ),
      ],
    ),
  );
}

Future<MatchRecord?> _showProfileMatchEditor(
  BuildContext context, AppStrings strings, MatchRecord record,
  {bool showMetricIcons = false}) async {
  final score = TextEditingController(text: record.score);
  final kills = TextEditingController(text: record.kills.toString());
  final deaths = TextEditingController(text: record.deaths.toString());
  final assists = TextEditingController(text: record.assists.toString());
  final accuracy = TextEditingController(text: (record.accuracy ?? 0).toString());
  final impact = TextEditingController(text: (record.impact ?? 0).toString());
  const maps = ['DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS',
    'MELTDOWN','HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL'];
  const navy = Color(0xFF0B1D2B), field = Color(0xFF0D2233);
  const cyan = Color(0xFF00CFFF), line = Color(0xFF1B5269);
  const muted = Color(0xFF91A9B8);
  var map = maps.contains(record.map) ? record.map : 'DESCONHECIDO';
  var outcome = record.outcome;
  var date = record.date.millisecondsSinceEpoch > 0 ? record.date : DateTime.now();
  MatchRecord? result;

  InputDecoration decoration(String label, {
    double size = 11, _MetricIconKind? metric,
  }) => InputDecoration(
    labelText: label, isDense: true, filled: true, fillColor: field,
    prefixIcon: showMetricIcons && metric != null
        ? Padding(
            padding: const EdgeInsets.all(12),
            child: _OfficialMetricIcon(kind: metric, size: 19),
          )
        : null,
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
    labelStyle: TextStyle(color: muted, fontSize: size, fontWeight: FontWeight.w800),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: cyan, width: 1.35)),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: line)),
  );
  final buttonStyle = FilledButton.styleFrom(
    backgroundColor: navy, foregroundColor: Colors.white,
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFF24465D))),
  );

  await showDialog<void>(context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => Dialog(
        backgroundColor: CodmColors.panel,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * .88),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Icon(Icons.edit_note_rounded, color: cyan, size: 31),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings('editMatch').toUpperCase(),
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    const Text('UPDATE MATCH INFORMATION',
                      style: TextStyle(color: muted, fontSize: 9,
                        fontWeight: FontWeight.w800, letterSpacing: .35)),
                  ])),
                IconButton(key: const Key('edit-match-close'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded, color: muted, size: 23)),
              ]),
              const SizedBox(height: 10),
              Container(height: 1, color: line),
              const SizedBox(height: 12),
              Expanded(child: SingleChildScrollView(child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (((record.printPartida ?? record.printIncompleto)?.toString() ?? '').isNotEmpty &&
                      File((record.printPartida ?? record.printIncompleto).toString()).existsSync()) ...[
                    Row(children: [
                      const Icon(Icons.image_outlined, color: cyan, size: 16),
                      const SizedBox(width: 7),
                      Expanded(child: Text(strings('originalMatchPrint').toUpperCase(),
                        style: const TextStyle(color: Colors.white,
                          fontSize: 10, fontWeight: FontWeight.w900))),
                    ]),
                    const SizedBox(height: 8),
                    InkWell(key: Key('edit-match-print-\u0024{record.id}'),
                      onTap: () => _showStoredMatchPrint(dialogContext, record),
                      borderRadius: BorderRadius.circular(13),
                      child: ClipRRect(borderRadius: BorderRadius.circular(13),
                        child: Container(height: 142, width: double.infinity,
                          decoration: BoxDecoration(color: field,
                            border: Border.all(color: line),
                            borderRadius: BorderRadius.circular(13)),
                          child: Image.file(
                            File((record.printPartida ?? record.printIncompleto).toString()),
                            fit: BoxFit.contain))),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      key: const Key('edit-match-map'), initialValue: map,
                      isExpanded: true, decoration: decoration(strings('map')),
                      dropdownColor: CodmColors.panel2,
                      items: maps.map((m) => DropdownMenuItem(value: m,
                        child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white,
                            fontWeight: FontWeight.w800)))).toList(),
                      onChanged: (v) { if (v != null) setDialogState(() => map = v); })),
                    const SizedBox(width: 9),
                    Expanded(child: TextField(key: const Key('edit-match-score'),
                      controller: score,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('score')))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(key: const Key('edit-match-kills'),
                      controller: kills, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('kills'), metric: _MetricIconKind.kills))),
                    const SizedBox(width: 7),
                    Expanded(child: TextField(key: const Key('edit-match-deaths'),
                      controller: deaths, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('deaths'), metric: _MetricIconKind.deaths))),
                    const SizedBox(width: 7),
                    Expanded(child: TextField(key: const Key('edit-match-assists'),
                      controller: assists, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 19, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('assists'), metric: _MetricIconKind.assists))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(key: const Key('edit-match-impact'),
                      controller: impact, keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('impact'), metric: _MetricIconKind.impact))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(key: const Key('edit-match-accuracy'),
                      controller: accuracy,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w900),
                      decoration: decoration(strings('accuracy'), metric: _MetricIconKind.accuracy))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      key: const Key('edit-match-result'), initialValue: outcome,
                      isExpanded: true, decoration: decoration(strings('result')),
                      dropdownColor: CodmColors.panel2,
                      items: [
                        DropdownMenuItem(value: 'VITÓRIA',
                          child: Text(strings('win'), style: const TextStyle(
                            color: Color(0xFF00D85A), fontWeight: FontWeight.w900))),
                        DropdownMenuItem(value: 'DERROTA',
                          child: Text(strings('loss'), style: const TextStyle(
                            color: Color(0xFFFF4965), fontWeight: FontWeight.w900))),
                      ],
                      onChanged: (v) { if (v != null) setDialogState(() => outcome = v); })),
                    const SizedBox(width: 8),
                    Expanded(child: FilledButton.icon(
                      key: const Key('edit-match-date'), style: buttonStyle,
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext, initialDate: date,
                          firstDate: DateTime(2018), lastDate: DateTime.now(),
                          builder: (pickerContext, child) => Theme(
                            data: Theme.of(pickerContext).copyWith(
                              textButtonTheme: TextButtonThemeData(
                                style: TextButton.styleFrom(backgroundColor: navy,
                                  foregroundColor: Colors.white,
                                  textStyle: const TextStyle(fontWeight: FontWeight.w900)))),
                            child: child!));
                        if (picked != null) setDialogState(() => date = picked);
                      },
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: Text(_profileDate(date), maxLines: 1,
                        overflow: TextOverflow.ellipsis))),
                  ]),
                ],
              ))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: FilledButton(key: const Key('edit-match-cancel'),
                  style: buttonStyle, onPressed: () => Navigator.pop(dialogContext),
                  child: Text(strings('cancel').toUpperCase()))),
                const SizedBox(width: 9),
                Expanded(child: FilledButton(key: const Key('edit-match-save'),
                  style: buttonStyle, onPressed: () {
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
                  }, child: Text(strings('save').toUpperCase()))),
              ]),
            ]),
          ),
        ),
      ),
    ),
  );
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
      _SectionTitle(strings('analysis'), sectionKey: 'analysis'),const SizedBox(height:12),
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
            _stat(_t('BAIXAS','KILLS','BAJAS'),'$totalK',_t('Média ${_f(totalK/byKd.length)}/jogo','Avg. ${_f(totalK/byKd.length)}/match','Prom. ${_f(totalK/byKd.length)}/partida'),_MetricIconKind.kills),
            _stat(_t('ASSISTÊNCIAS','ASSISTS','ASISTENCIAS'),'$totalA',_t('Média ${_f(totalA/byKd.length)}/jogo','Avg. ${_f(totalA/byKd.length)}/match','Prom. ${_f(totalA/byKd.length)}/partida'),_MetricIconKind.assists),
            _stat(_t('MORTES','DEATHS','MUERTES'),'$totalD',_t('Média ${_f(totalD/byKd.length)}/jogo','Avg. ${_f(totalD/byKd.length)}/match','Prom. ${_f(totalD/byKd.length)}/partida'),_MetricIconKind.deaths),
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
      _HudIntro(
        duration:const Duration(milliseconds:480),
        child:_group(const Key('analysis-maps'),strings('maps'),_t('Estatísticas consolidadas por mapa, sem separar por modo.','Consolidated statistics by map, regardless of mode.','Estadísticas consolidadas por mapa, sin separar por modo.'),allMapPerformance.isEmpty?Text(strings('noMapData'),style:const TextStyle(color:CodmColors.muted)):Column(children:[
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
                      child:_HudIntro(
                        delay:Duration(milliseconds:index*105),
                        duration:const Duration(milliseconds:640),
                        child:InkWell(
                        key:Key('analysis-map-card-${m.map}'),
                        onTap:()=>setState(()=>_expandedAnalysisMap=expanded?null:m.map),
                        child:_CardPressFeedback(child:_MapCardNeonFrame(child:Stack(
                          fit:StackFit.expand,
                          children:[
                            FutureBuilder<Uint8List?>(
                              future:_MapArtwork.imageFor(m.map),
                              builder:(context,snapshot)=>snapshot.data==null
                                ?const ColoredBox(color:Color(0xFF071521),
                                    child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))
                                :Image.memory(snapshot.data!,fit:BoxFit.cover,errorBuilder:(context,error,stackTrace)=>const ColoredBox(color:Color(0xFF071521),child:Icon(Icons.map_outlined,color:CodmColors.muted,size:30))),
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
                              child:SizedBox(width:30,child:Center(
                                child:_MapArrowContinuousRight()))),
                          ],
                        ))),
                      ),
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
                          _AnalysisMapDetailChip(label:strings('wins'),value:wins.toString(),color:CodmColors.good),
                          _AnalysisMapDetailChip(label:strings('losses'),value:losses.toString(),color:CodmColors.loss),
                          _AnalysisMapDetailChip(label:strings('winRate'),value:'$winRate%'),
                          _AnalysisMapDetailChip(label:strings('totalKills'),value:avg((r)=>r.kills).toStringAsFixed(1),metric:_MetricIconKind.kills),
                          _AnalysisMapDetailChip(label:strings('totalDeaths'),value:avg((r)=>r.deaths).toStringAsFixed(1),metric:_MetricIconKind.deaths),
                          _AnalysisMapDetailChip(label:strings('totalAssists'),value:avg((r)=>r.assists).toStringAsFixed(1),metric:_MetricIconKind.assists),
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
      ),
      const SizedBox(height:10),
      _group(const Key('analysis-recent-matches'),_t('ÚLTIMAS PARTIDAS','RECENT MATCHES','ÚLTIMAS PARTIDAS'),_t('Registros completos mais recentes do histórico.','Most recent complete records in your history.','Registros completos más recientes del historial.'),recent.isEmpty?Text(strings('noRecentMatches'),style:const TextStyle(color:CodmColors.muted)):Column(children:recent.take(5).toList().asMap().entries.map((entry){
        final r=entry.value;
        return _AnalysisMatchCard(
          key:Key('analysis-card-${r.id}'),
          record:r, strings:strings, won:_win(r.outcome), keyPrefix:'analysis',
          entryDelay:Duration(milliseconds:entry.key*110),
          entryDuration:const Duration(milliseconds:640),
          onEdit:null,
          onView: () => _showMatchDetails(context, strings, r),
        );
      }).toList())),
    ]);
  }

  Widget _group(Key key,String title,String desc,Widget child,{bool initiallyExpanded=true})=>_Panel(padding:EdgeInsets.zero,child:Material(color:Colors.transparent,child:ExpansionTile(key:key,initiallyExpanded:initiallyExpanded,tilePadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),childrenPadding:const EdgeInsets.fromLTRB(13,0,13,14),collapsedIconColor:CodmColors.muted,iconColor:CodmColors.accent,title:Text(title,style:const TextStyle(color:CodmColors.text,fontWeight:FontWeight.w900,fontSize:13)),subtitle:Text(desc,style:const TextStyle(color:CodmColors.muted,fontSize:10)),children:[child])));
  Widget _stat(String label,String value,[String? sub, _MetricIconKind? metric])=>SizedBox(width:140,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[if(metric!=null)_OfficialMetricIcon(kind:metric,size:13,white:true),if(metric!=null)const SizedBox(width:4),Flexible(child:Text(label,style:const TextStyle(color:CodmColors.muted,fontSize:10)))]),Text(value,style:const TextStyle(color:CodmColors.text,fontSize:19,fontWeight:FontWeight.w900)),if(sub!=null)Text(sub,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
  Widget _highlight(String title,MatchRecord? r,String? value)=>_Panel(padding:const EdgeInsets.all(9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:CodmColors.muted,fontSize:10,fontWeight:FontWeight.w800)),Text(value??'—',style:const TextStyle(color:CodmColors.accent,fontSize:20,fontWeight:FontWeight.w900)),Text(r?.map??_t('Sem dados válidos.','No valid data.','Sin datos válidos.'),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.text,fontSize:10,fontWeight:FontWeight.w800)),if(r!=null)Text('${r.date.day.toString().padLeft(2,'0')}/${r.date.month.toString().padLeft(2,'0')}/${r.date.year} · ${strings.outcomeName(r.outcome)}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:CodmColors.muted,fontSize:9))]));
}

class _AnalysisMapDetailChip extends StatelessWidget {
  const _AnalysisMapDetailChip({required this.label, required this.value,
    this.color = CodmColors.text, this.metric});
  final String label;
  final String value;
  final Color color;
  final _MetricIconKind? metric;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
    decoration: BoxDecoration(color: CodmColors.panel,
      border: Border.all(color: CodmColors.line),
      borderRadius: BorderRadius.circular(7)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(
        spacing: 3,
        runSpacing: 1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (metric != null) _OfficialMetricIcon(kind: metric!, size: 11, white: true),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900)),
        ],
      ),
      Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: CodmColors.muted, fontSize: 7)),
    ]));
}

class _MatchActionButton extends StatelessWidget {
  const _MatchActionButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    required this.color,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 34,
        height: 34,
        child: Material(
          color: const Color(0xFF071522),
          shape: CircleBorder(side: BorderSide(color: color.withValues(alpha: .78))),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: color.withValues(alpha: .16), blurRadius: 9, spreadRadius: .3)],
              ),
              child: Center(child: Icon(icon, color: color, size: 17)),
            ),
          ),
        ),
      ),
    ),
  );
}
// Paleta de resultado dos cards de partidas, compartilhada por Histórico e Análise.
// Paleta verde-esmeralda e vermelho-sangue para os cards de partidas.
const Color matchCardVictoryBaseColor = Color(0xFF00B85A);
const Color matchCardVictoryPeakColor = Color(0xFF39F28B);
const Color matchCardDefeatBaseColor = Color(0xFF8A0303);
const Color matchCardDefeatPeakColor = Color(0xFFC1121F);

class _MatchCardContinuousNeon extends StatefulWidget {
  const _MatchCardContinuousNeon({required this.child, required this.won, required this.enabled});
  final Widget child;
  final bool won;
  final bool enabled;
  @override
  State<_MatchCardContinuousNeon> createState() => _MatchCardContinuousNeonState();
}

class _MatchCardContinuousNeonState extends State<_MatchCardContinuousNeon>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this,
    duration: const Duration(milliseconds: 2600));
  late final AnimationController _rotation = AnimationController(vsync: this,
    duration: Duration(milliseconds: widget.won ? 3200 : 2800));

  @override
  void initState() {
    super.initState();
    if (!kDebugMode && widget.enabled) {
      _pulse.repeat();
      _rotation.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _MatchCardContinuousNeon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.won != widget.won) {
      _rotation.duration = Duration(milliseconds: widget.won ? 3200 : 2800);
      if (!kDebugMode && widget.enabled) {
        _rotation..stop()..repeat();
      }
    }
    if (oldWidget.enabled != widget.enabled) {
      if (!kDebugMode && widget.enabled) {
        _pulse.repeat();
        _rotation.repeat();
      } else {
        _pulse.stop();
        _rotation.stop();
      }
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = !widget.enabled ? CodmColors.medium
        : widget.won ? matchCardVictoryBaseColor : matchCardDefeatBaseColor;
    final peak = widget.won ? matchCardVictoryPeakColor : matchCardDefeatPeakColor;
    return AnimatedBuilder(
      animation: Listenable.merge([_pulse, _rotation]),
      child: widget.child,
      builder: (context, child) {
        final phase = Curves.easeInOut.transform(_pulse.value);
        final border = Color.lerp(base, peak, phase)!;
        return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                child!,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: widget.enabled
                        ? _MatchCardNeonPainter(color: peak, progress: _rotation.value)
                        : _MatchCardStaticBorderPainter(color: border),
                    ),
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

// O único elemento animado percorre o caminho arredondado do contorno.
// Não há feixe horizontal nem qualquer desenho atravessando o interior do card.
class _MatchCardNeonPainter extends CustomPainter {
  const _MatchCardNeonPainter({required this.color, required this.progress});
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Desenha exclusivamente traços finos sobre o perímetro. Não existe
    // preenchimento, shader, blur ou camada translúcida sobre a face do card.
    // O recorte externo mantém os pixels dos cantos dentro do raio do card.
    final bounds = Offset.zero & size;
    final cardRadius = Radius.circular(16);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(bounds, cardRadius));

    final borderPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        bounds.deflate(.75), const Radius.circular(15.25)));
    final metric = borderPath.computeMetrics().first;
    final length = metric.length;
    const segmentFraction = .19;
    final segmentLength = length * segmentFraction;
    final start = length * progress;
    final end = start + segmentLength;
    final movingSegment = Path();
    if (end <= length) {
      movingSegment.addPath(metric.extractPath(start, end), Offset.zero);
    } else {
      movingSegment.addPath(metric.extractPath(start, length), Offset.zero);
      movingSegment.addPath(metric.extractPath(0, end - length), Offset.zero);
    }

    // A trilha e o segmento têm espessura de borda; sem glow externo/interno.
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = color.withValues(alpha: .28);
    canvas.drawPath(borderPath, trackPaint);

    final segmentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = 1.25
      ..color = color;
    canvas.drawPath(movingSegment, segmentPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MatchCardNeonPainter old) =>
      old.progress != progress || old.color != color;
}

class _MatchCardStaticBorderPainter extends CustomPainter {
  const _MatchCardStaticBorderPainter({required this.color});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.2);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = color;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(14.8)), paint);
  }
  @override
  bool shouldRepaint(covariant _MatchCardStaticBorderPainter old) => old.color != color;
}

class _AnalysisMatchCard extends StatelessWidget {
  const _AnalysisMatchCard({super.key, required this.record, required this.strings,
    required this.won, this.onEdit, this.onDelete, this.onView,
    this.keyPrefix = 'analysis', this.entryDelay = Duration.zero,
    this.entryDuration = const Duration(milliseconds: 640),
    this.animateEntry = true});
  final MatchRecord record;
  final AppStrings strings;
  final bool won;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onView;
  final String keyPrefix;
  final Duration entryDelay;
  final Duration entryDuration;
  final bool animateEntry;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  Widget _stat(IconData icon, String value, {bool compact = false, bool readable = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: compact ? (readable ? 12 : 10) : 12, color: Colors.white),
      SizedBox(width: compact ? (readable ? 4 : 3) : 5),
      Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.white,
          fontSize: compact ? (readable ? 10 : 8) : 10, height: 1.02))),
    ],
  );

  Widget _metricStat(_MetricIconKind kind, String value) => SizedBox(
    width: 116,
    child: ClipRect(child: Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        SizedBox(width: 12, height: 12,
          child: _OfficialMetricIcon(kind: kind, size: 12, white: true)),
        const SizedBox(width: 5),
        Flexible(child: Text(value, maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.02))),
      ],
    )),
  );

  Widget _deathStat() => _metricStat(
    _MetricIconKind.deaths, '${record.deaths} DEATHS');

  Widget _kdHighlight(String kd) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      const Text('K/D', style: TextStyle(color: Colors.white,
        fontSize: 10, fontWeight: FontWeight.w900, height: 1.0,
        shadows: [Shadow(color: Color(0x55FFFFFF), blurRadius: 2)])),
      const SizedBox(width: 3),
      Text(kd, style: const TextStyle(color: Colors.white,
        fontSize: 11, fontWeight: FontWeight.w900, height: 1.0,
        shadows: [Shadow(color: Color(0x66FFFFFF), blurRadius: 3)])),
    ],
  );

  Widget _impactStat() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const _OfficialMetricIcon(kind: _MetricIconKind.impact, size: 12, white: true),
      const SizedBox(width: 3),
      Flexible(child: Text('${strings('impact').toUpperCase()} ${record.impact ?? 0}',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.02))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final complete = record.isComplete;
    final resultLabel = !complete ? strings('incomplete').toUpperCase()
        : won ? strings('win').toUpperCase() : strings('loss').toUpperCase();
    final resultColor = !complete ? Colors.white
        : won ? matchCardVictoryPeakColor : matchCardDefeatPeakColor;
    final kd = CodmStatsCalculator.formatKd(
      (record.kills + record.assists) / (record.deaths > 0 ? record.deaths : 1));
    final thumb = _MapThumbnail(
      key: Key('${keyPrefix}-map-${record.id}'),
      map: record.map,
      width: 64,
      height: 92,
      fillHeight: true,
      fallbackOnDecodeError: true,
    );
    return _CardPressFeedback(child: _HudIntro(
      delay: entryDelay, duration: entryDuration,
      enabled: animateEntry, child: Padding(
      key: Key('match-card-spacing-$keyPrefix-${record.id}'),
      padding: const EdgeInsets.only(bottom: 14),
      child: _MatchCardContinuousNeon(
        won: won,
        enabled: complete,
        child: Container(
        padding: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF031522),
          borderRadius: BorderRadius.circular(16),
        ),
        child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          thumb,
          const SizedBox(width: 7),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resultLabel,
                style: TextStyle(color: resultColor, fontSize: 15,
                  fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('${record.map.toUpperCase()}  ·  ${strings.modeName(record.mode)}  ·  ${record.score}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFE5F4FB),
                  fontSize: 10, height: 1.02, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Wrap(spacing: 6, runSpacing: 2, children: [
                _metricStat(_MetricIconKind.kills, '${record.kills} KILLS'),
                _deathStat(),
                _metricStat(_MetricIconKind.assists, '${record.assists} ASSISTS'),
              ]),
              const SizedBox(height: 2),
              _kdHighlight(kd),
              const SizedBox(height: 2),
              _metricStat(_MetricIconKind.accuracy, '${(record.accuracy ?? 0).toStringAsFixed(1)}%'),
              const SizedBox(height: 3),
              Wrap(spacing: 6, runSpacing: 2, children: [
                _stat(Icons.calendar_month, _date(record.date)),
                _impactStat(),
              ]),
              const SizedBox(height: 1),
              _stat(Icons.schedule, strings.mapAddedLabel(record.mapAddedAt ?? record.date), compact: true, readable: true),
            ],
          )),
          const SizedBox(width: 3),
          // Keep a fixed action rail on both History and Analysis cards.
          // The statistics column therefore retains identical width and placement;
          // only the available actions differ between the two screens.
          SizedBox(width: 34, child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onEdit != null) _MatchActionButton(
                key: Key('${keyPrefix}-edit-${record.id}'),
                tooltip: strings('edit'),
                onPressed: onEdit!,
                icon: Icons.edit_rounded,
                color: const Color(0xFF55DFFF),
              ),
              if (onDelete != null) _MatchActionButton(
                key: Key('${keyPrefix}-delete-${record.id}'),
                tooltip: strings('delete'),
                onPressed: onDelete!,
                icon: Icons.delete_rounded,
                color: const Color(0xFFFF3157),
              ),
              if (onView != null) Align(
                alignment: Alignment.center,
                child: IconButton(
                  key: Key('${keyPrefix}-view-${record.id}'),
                  onPressed: onView,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.visibility_rounded, color: Colors.white, size: 19),
                ),
              ),
            ],
          )),
        ]),
      ),
      ),
    ))));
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
    return 'rival-backup-$date.json';
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final backup = jsonEncode(await widget.repository.createLegacyBackup());
      final bytes = Uint8List.fromList(utf8.encode(backup));
      final saved = await PublicFileSaver().save(
        bytes: bytes,
        fileName: _todayFileName(),
        mimeType: 'application/json',
        subDir: 'RIVAL',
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
          backgroundColor: const Color(0xFF0B1D35),
          title: Text(widget.strings('backupRestore'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          content: Text(widget.strings('backupConfirm'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(widget.strings('backupCancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900)),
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
      _SectionTitle(widget.strings('backups'), sectionKey: 'backups'),
      const SizedBox(height: 12),
      _Panel(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.strings('backupHint'),
            style: const TextStyle(color: CodmColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FilledButton(
              key: const Key('backup-export-button'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              onPressed: _busy ? null : _exportBackup,
              child: Text(widget.strings('backupExport')),
            )),
            const SizedBox(width: 8),
            Expanded(child: FilledButton(
              key: const Key('backup-restore-button'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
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
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white,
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
      _SectionTitle(strings('about'), sectionKey: 'about'),
      const SizedBox(height: 12),
      _notice(context, 'legalTitle', ['legalP1', 'legalP2', 'legalP3', 'legalP4']),
      _notice(context, 'privacyTitle', ['privacyP1', 'privacyP2']),
      _notice(context, 'connectionTitle', ['connectionP1', 'connectionP2']),
      _notice(context, 'appVersionTitle', ['appNameInfo', 'appVersionInfo']),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value, {required this.sectionKey});
  final String value;
  final String sectionKey;

  @override
  Widget build(BuildContext context) => Row(
    key: Key('section-title-$sectionKey'),
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        key: Key('section-title-bar-$sectionKey'),
        width: 5,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7BEAFF), Color(0xFF00BCE9), Color(0xFF078DBB)],
          ),
          boxShadow: [
            BoxShadow(color: Color(0x8800CFFF), blurRadius: 12, spreadRadius: 1),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(value, style: const TextStyle(
        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900,
        letterSpacing: .8,
      ))),
    ],
  );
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
