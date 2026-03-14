import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import 'home_page.dart';
import 'surah_list_page.dart';
import 'namaz_page.dart';
import 'kible_page.dart';
import 'zikir_page.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _index = 0;

  final List<Widget> _sayfalar = const [
    HomePage(),
    SurahListPage(),
    NamazPage(),
    KiblePage(),
    ZikirPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppState>().karanlikTema;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _sayfalar),
      bottomNavigationBar: _GlassNavBar(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        isDark: isDark,
      ),
    );
  }
}

class _GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _GlassNavBar({
    required this.index,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? Colors.black : Colors.white)
                .withOpacity(isDark ? 0.75 : 0.82),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.08),
                width: 0.5,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor:
                isDark ? const Color(0xFF34C759) : const Color(0xFF1A5C38),
            unselectedItemColor:
                isDark ? const Color(0xFF636366) : const Color(0xFF8E8E93),
            selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 11),
            unselectedLabelStyle: const TextStyle(fontSize: 11),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book_rounded), label: 'Kuran'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.access_time_rounded), label: 'Namaz'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.explore_rounded), label: 'Kıble'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.repeat_rounded), label: 'Zikir'),
            ],
          ),
        ),
      ),
    );
  }
}
