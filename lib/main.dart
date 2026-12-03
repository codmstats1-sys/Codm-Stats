import 'package:flutter/material.dart';

import 'theme/codm_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CodmStatsApp());
}

class CodmStatsApp extends StatelessWidget {
  const CodmStatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CODM STATS',
      debugShowCheckedModeBanner: false,
      theme: CodmTheme.dark,
      home: const CodmHomePage(),
    );
  }
}

enum CodmSection {
  matches('Partidas', Icons.sports_esports_outlined),
  profile('Perfil', Icons.person_outline),
  analysis('Análise', Icons.analytics_outlined),
  backups('Backups', Icons.backup_outlined),
  about('Sobre', Icons.info_outline);

  const CodmSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

class CodmHomePage extends StatefulWidget {
  const CodmHomePage({super.key});

  @override
  State<CodmHomePage> createState() => _CodmHomePageState();
}

class _CodmHomePageState extends State<CodmHomePage> {
  int _selectedIndex = 0;

  static const _pages = <Widget>[
    _MigrationSection(
      title: 'PARTIDAS',
      description: 'Registro de partidas e leitura de resultados por OCR.',
    ),
    _MigrationSection(
      title: 'PERFIL',
      description: 'Perfil competitivo, avatar e indicadores do jogador.',
    ),
    _MigrationSection(
      title: 'ANÁLISE',
      description: 'Estatísticas, KD, Impacto, desempenho por mapas e diagnóstico.',
    ),
    _MigrationSection(
      title: 'BACKUPS',
      description: 'Backup local, validação e restauração dos dados.',
    ),
    _MigrationSection(
      title: 'SOBRE',
      description: 'Informações, orientações e configurações do CODM STATS.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _CodmHeader(),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _pages,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _CodmBottomNavigation(
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _CodmHeader extends StatelessWidget {
  const _CodmHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0E1B2A),
            Color(0xFF101E2D),
            Color(0xFF09131F),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: Color(0x5639D9FF), width: 1),
        ),
      ),
      alignment: Alignment.centerLeft,
      child: const Text(
        'CODM STATS',
        style: TextStyle(
          color: CodmColors.text,
          fontSize: 17,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _CodmBottomNavigation extends StatelessWidget {
  const _CodmBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF7051420), Color(0xFF020910)],
        ),
        border: Border(top: BorderSide(color: Color(0x3A32CDEB))),
        boxShadow: [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < CodmSection.values.length; i++)
            Expanded(
              child: _NavigationItem(
                section: CodmSection.values[i],
                selected: selectedIndex == i,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final CodmSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF45DDF5) : const Color(0xFFDCEDF3);

    return Semantics(
      button: true,
      selected: selected,
      label: section.label,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: selected
              ? const BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.9,
                    colors: [
                      Color(0x2200C2EB),
                      Color(0x0000C2EB),
                    ],
                  ),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(section.icon, size: 23, color: color),
              const SizedBox(height: 4),
              Text(
                section.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: selected ? 18 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: const Color(0xFF36D9F2),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Color(0x8836D9F2),
                            blurRadius: 7,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MigrationSection extends StatelessWidget {
  const _MigrationSection({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 28),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [CodmColors.panel2, CodmColors.panel],
          ),
          border: Border.all(color: CodmColors.line.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: CodmColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                color: CodmColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'MÓDULO EM MIGRAÇÃO',
              style: TextStyle(
                color: CodmColors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
