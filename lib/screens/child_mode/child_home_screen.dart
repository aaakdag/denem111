import 'package:flutter/material.dart';
import 'elifba_screen.dart';
import 'sesli_hikayeler_screen.dart';
import 'gunluk_gorevler_screen.dart';
import 'bilgi_yarismasi_screen.dart';

class ChildHomeScreen extends StatelessWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9B59B6), Color(0xFF8E44AD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Çocuk Köşesi 🌟',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F0FF), Color(0xFFFFF8E7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Top greeting
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Merhaba! Bugün ne öğreneceğiz? 🌟',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF6C3483),
                    shadows: [
                      Shadow(
                        color: Colors.purple.withOpacity(0.15),
                        offset: const Offset(1, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),
              // 2x2 Grid of navigation cards
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _ChildMenuCard(
                        backgroundColor: const Color(0xFF9B59B6),
                        emoji: 'الـ',
                        title: 'Elif-Ba',
                        subtitle: 'Harfleri öğren!',
                        emojiIsArabic: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ElifbaScreen(),
                            ),
                          );
                        },
                      ),
                      _ChildMenuCard(
                        backgroundColor: const Color(0xFFE74C3C),
                        emoji: '📖',
                        title: 'İslami Hikayeler',
                        subtitle: 'Dinle ve öğren!',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SesliHikayelerScreen(),
                            ),
                          );
                        },
                      ),
                      _ChildMenuCard(
                        backgroundColor: const Color(0xFF1ABC9C),
                        emoji: '✅',
                        title: 'Günlük Görevler',
                        subtitle: 'Bugünkü görevler!',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GunlukGorevlerScreen(),
                            ),
                          );
                        },
                      ),
                      _ChildMenuCard(
                        backgroundColor: const Color(0xFF3498DB),
                        emoji: '🌟',
                        title: 'Bilgi Yarışması',
                        subtitle: 'Test et kendini!',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BilgiYarismasiScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom encouragement text
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: Text(
                  'Her gün yeni bir şey öğren! 💪',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8E44AD).withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildMenuCard extends StatelessWidget {
  final Color backgroundColor;
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool emojiIsArabic;

  const _ChildMenuCard({
    required this.backgroundColor,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.emojiIsArabic = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: Colors.white.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    emoji,
                    style: TextStyle(
                      fontSize: emojiIsArabic ? 36 : 40,
                      fontFamily: emojiIsArabic ? 'Noto Naskh Arabic' : null,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
