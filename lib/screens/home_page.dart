import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../services/app_state.dart';
import '../data/quran_data.dart';
import 'surah_detail_page.dart';
import 'surah_list_page.dart';
import 'kible_page.dart';
import 'zikir_page.dart';
import 'hatim_page.dart';
import 'ayarlar_page.dart';
import 'esmaul_husna_page.dart';
import 'zekat_page.dart';
import 'dua_page.dart';
import 'namaz_rehberi_screen.dart';
import 'mushaf_page.dart';
import 'hicri_takvim_screen.dart';
import 'fazilet_takvimi_screen.dart';
import 'yakin_camiler_screen.dart';
import 'kible_pusula_screen.dart';
import 'tesbih_screen.dart';
import 'child_mode/child_home_screen.dart';

// ─── Palette ──────────────────────────────────────────────────────────────────
const _kAccentLight   = Color(0xFF1A5C38);
const _kAccentDark    = Color(0xFF34C759);
const _kActiveSlotBg  = Color(0xFFE8F5EC);
const _kActiveSlotBgD = Color(0xFF1C3A2A);

// ─── Data class for settings rows ────────────────────────────────────────────
class _RowData {
  final Color iconBg;
  final Color iconBgDark;
  final String emoji;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _RowData({
    required this.iconBg,
    required this.iconBgDark,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });
}

// ─── HomePage ────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  PrayerTimes? _prayerTimes;
  String _locationText = 'Konum alınıyor...';
  bool _loadingPrayer = true;

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) setState(() { _locationText = 'Konum kapalı'; _loadingPrayer = false; });
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) setState(() { _locationText = 'İzin gerekli'; _loadingPrayer = false; });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      final coords = Coordinates(pos.latitude, pos.longitude);
      final params = CalculationMethod.turkey.getParameters();
      params.madhab = Madhab.hanafi;
      final times = PrayerTimes.today(coords, params);
      if (mounted) {
        setState(() {
          _prayerTimes = times;
          final appState = context.read<AppState>();
          _locationText = appState.sehirAdi != 'Konum alınıyor...'
              ? appState.sehirAdi
              : '${pos.latitude.toStringAsFixed(2)}°K, ${pos.longitude.toStringAsFixed(2)}°D';
          _loadingPrayer = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _locationText = 'Konum alınamadı'; _loadingPrayer = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state       = context.watch<AppState>();
    final isDark      = state.karanlikTema;

    final scaffoldBg    = isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    final cardBg        = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final dividerColor  = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
    final primaryText   = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final secondaryText = isDark ? const Color(0xFF636366) : const Color(0xFF8E8E93);
    final accent        = isDark ? _kAccentDark : _kAccentLight;

    final gunIndex     = DateTime.now().day % QuranData.gunlukAyetler.length;
    final gunAyet      = QuranData.gunlukAyetler[gunIndex];
    final hasSonOkunan = state.sonOkunanSureNo > 0;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + kBottomNavigationBarHeight + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 2. Header ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Esselamu Aleykum',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Namaz\n& Kuran',
                            style: GoogleFonts.fraunces(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Settings button
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AyarlarPage()),
                      ),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Icon(Icons.settings_rounded, color: secondaryText, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              // ── 3. Streak pill ───────────────────────────────────────────
              if (state.streak > 0) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF9500), Color(0xFFFF6B00)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🔥 ${state.streak} Günlük Seri',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // ── 3b. Mode selection cards ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Child mode card
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ChildHomeScreen()),
                        ),
                        child: Container(
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF9B59B6), Color(0xFF8E44AD)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('⭐🌙', style: TextStyle(fontSize: 26)),
                              SizedBox(height: 6),
                              Text(
                                'Çocuklar İçin',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'Öğren & Eğlen',
                                style: TextStyle(color: Colors.white70, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Quran & Ibadet card
                    Expanded(
                      child: Container(
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1a5c38), Color(0xFF0d3a22)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('📖✨', style: TextStyle(fontSize: 26)),
                            SizedBox(height: 6),
                            Text(
                              'Kuran & İbadet',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              'Oku & İbadet Et',
                              style: TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── 4. Prayer banner card ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _PrayerBannerCard(
                  prayerTimes: _prayerTimes,
                  locationText: _locationText,
                  loading: _loadingPrayer,
                  isDark: isDark,
                  cardBg: cardBg,
                ),
              ),

              const SizedBox(height: 12),

              // ── 5. Last read card ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () {
                    if (hasSonOkunan) {
                      final sure = QuranData.sureler.firstWhere(
                        (s) => s['no'] == state.sonOkunanSureNo,
                        orElse: () => QuranData.sureler[0],
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahDetailPage(
                            sure: sure,
                            scrollToAyetNo: state.sonOkunanAyetNo,
                          ),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SurahListPage()),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Row(
                      children: [
                        // Green gradient icon square
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF2E9E55), Color(0xFF1A5C38)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.menu_book_rounded,
                              color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KALDIĞIN YER',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hasSonOkunan ? state.sonOkunanSureIsim : 'Okumaya başla...',
                                style: TextStyle(
                                  color: primaryText,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (hasSonOkunan)
                                Text(
                                  '${state.sonOkunanAyetNo}. Ayet · ${_fmtHafiz(state.seciliHafiz)}',
                                  style: TextStyle(color: secondaryText, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Devam',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── 6. Section: KURAN & İBADET ───────────────────────────────
              _SectionLabel(text: 'KURAN & İBADET', color: secondaryText),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SettingsGroup(
                  isDark: isDark,
                  cardBg: cardBg,
                  divider: dividerColor,
                  primary: primaryText,
                  secondary: secondaryText,
                  rows: [
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '📚',
                      title: 'Kuran-ı Kerim',
                      subtitle: '114 Sure • Ses + Hafız ile Oku',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SurahListPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFFFF8E0),
                      iconBgDark: const Color(0xFF1E1800),
                      emoji: '✨',
                      title: 'Esmaül Hüsna',
                      subtitle: "Allah'ın 99 ismi",
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const EsmaulHusnaPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFFFF3E0),
                      iconBgDark: const Color(0xFF2A1800),
                      emoji: '🎯',
                      title: '1 Yılda Hatim',
                      subtitle: 'Günde 7 dk • 365 gün',
                      trailing: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '%$_hatimProgress',
                          style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const HatimPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8EEF5),
                      iconBgDark: const Color(0xFF0A1525),
                      emoji: '🤲',
                      title: 'Dua Kütüphanesi',
                      subtitle: 'Sabah, akşam, yolculuk duaları',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DuaPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '📖',
                      title: 'Namaz Rehberi',
                      subtitle: 'Namaz nasil kilinir? Adim adim',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const NamazRehberiScreen())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFFFF8E0),
                      iconBgDark: const Color(0xFF1E1800),
                      emoji: '📜',
                      title: 'Mushaf',
                      subtitle: '604 sayfa Kuran-i Kerim',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const MushafPage())),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── 7. Section: ARAÇLAR ──────────────────────────────────────
              _SectionLabel(text: 'ARAÇLAR', color: secondaryText),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SettingsGroup(
                  isDark: isDark,
                  cardBg: cardBg,
                  divider: dividerColor,
                  primary: primaryText,
                  secondary: secondaryText,
                  rows: [
                    _RowData(
                      iconBg: const Color(0xFFF3E8FF),
                      iconBgDark: const Color(0xFF1A0F2E),
                      emoji: '📿',
                      title: 'Zikirmatik',
                      subtitle: '20+ Zikir • Özel ekle',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const ZikirPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '🧭',
                      title: 'Kıble Bulucu',
                      subtitle: 'Pusula destekli',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const KiblePage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '💰',
                      title: 'Zekat Hesaplayıcı',
                      subtitle: 'Altın, gümüş, nakit',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const ZekatPage())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8EEF5),
                      iconBgDark: const Color(0xFF0A1525),
                      emoji: '🌙',
                      title: 'Hicri Takvim',
                      subtitle: 'Hicri tarih ve mubarek gunler',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const HicriTakvimScreen())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFFFF3E0),
                      iconBgDark: const Color(0xFF2A1800),
                      emoji: '⭐',
                      title: 'Fazilet Takvimi',
                      subtitle: 'Kandil ve ozel gunler',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const FaziletTakvimiScreen())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '🕌',
                      title: 'Yakin Camiler',
                      subtitle: 'Etrafindaki camileri bul',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const YakinCamilerScreen())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFE8F5EC),
                      iconBgDark: const Color(0xFF0F2E1A),
                      emoji: '🧭',
                      title: 'Kible Pusulasi',
                      subtitle: 'Animasyonlu kible pusulasi',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const KiblePusulaScreen())),
                    ),
                    _RowData(
                      iconBg: const Color(0xFFF3E8FF),
                      iconBgDark: const Color(0xFF1A0F2E),
                      emoji: '📿',
                      title: 'Tesbih Sayaci',
                      subtitle: 'Dijital tesbih',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const TesbihScreen())),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── 8. Ayah card ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1C3A2A), Color(0xFF0D2015)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '✨ GÜNÜN AYETİ',
                        style: TextStyle(
                          color: Color(0xFFC8A84B),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        gunAyet['ar']!,
                        style: GoogleFonts.notoNaskhArabic(
                          color: const Color(0xFFF5E6B0),
                          fontSize: 22,
                          height: 1.9,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        gunAyet['tr']!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '— ${gunAyet['kaynak']}',
                        style: const TextStyle(
                          color: Color(0xFFC8A84B),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmtHafiz(String hafiz) =>
      hafiz.replaceAll('_', ' ').replaceAll('128kbps', '').trim();

  int get _hatimProgress {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return ((dayOfYear / 365) * 100).round().clamp(0, 100);
  }
}

// ─── Prayer Banner Card ───────────────────────────────────────────────────────
class _PrayerBannerCard extends StatelessWidget {
  final PrayerTimes? prayerTimes;
  final String locationText;
  final bool loading;
  final bool isDark;
  final Color cardBg;

  const _PrayerBannerCard({
    required this.prayerTimes,
    required this.locationText,
    required this.loading,
    required this.isDark,
    required this.cardBg,
  });

  static const _kPrayers = [
    ('Sabah', Prayer.fajr),
    ('Öğle', Prayer.dhuhr),
    ('İkindi', Prayer.asr),
    ('Akşam', Prayer.maghrib),
    ('Yatsı', Prayer.isha),
  ];

  static String _fmt(DateTime dt) => DateFormat('HH:mm').format(dt);

  @override
  Widget build(BuildContext context) {
    Prayer? nextPrayer;
    String nextName = '—';
    String nextTime = '—';

    if (prayerTimes != null) {
      nextPrayer = prayerTimes!.nextPrayer();
      if (nextPrayer != Prayer.none) {
        final idx = _kPrayers.indexWhere((p) => p.$2 == nextPrayer);
        if (idx >= 0) nextName = _kPrayers[idx].$1;
        final dt = prayerTimes!.timeForPrayer(nextPrayer);
        if (dt != null) nextTime = _fmt(dt);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top: dark green gradient header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1C3A2A), Color(0xFF1A5C38)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: location
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KONUM',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        locationText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Right: next prayer
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'SONRAKİ VAKİT',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          nextName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            nextTime,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom: 5 prayer slots
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: loading || prayerTimes == null
                ? const SizedBox(
                    height: 52,
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF1A5C38),
                        ),
                      ),
                    ),
                  )
                : Row(
                    children: _kPrayers.map((p) {
                      final isActive = nextPrayer == p.$2;
                      final dt = switch (p.$2) {
                        Prayer.fajr    => prayerTimes!.fajr,
                        Prayer.sunrise => prayerTimes!.sunrise,
                        Prayer.dhuhr   => prayerTimes!.dhuhr,
                        Prayer.asr     => prayerTimes!.asr,
                        Prayer.maghrib => prayerTimes!.maghrib,
                        Prayer.isha    => prayerTimes!.isha,
                        _              => null,
                      };
                      final timeStr = dt != null ? _fmt(dt) : '—';
                      return Expanded(
                        child: _PrayerSlot(
                          name: p.$1,
                          time: timeStr,
                          isActive: isActive,
                          isDark: isDark,
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PrayerSlot extends StatelessWidget {
  final String name;
  final String time;
  final bool isActive;
  final bool isDark;

  const _PrayerSlot({
    required this.name,
    required this.time,
    required this.isActive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = isDark ? _kActiveSlotBgD : _kActiveSlotBg;
    final activeColor = isDark ? _kAccentDark : _kAccentLight;
    final inactiveText =
        isDark ? const Color(0xFF636366) : const Color(0xFF8E8E93);
    final inactivePrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: isActive ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          if (isActive)
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: activeColor,
                shape: BoxShape.circle,
              ),
            )
          else
            const SizedBox(height: 9),
          Text(
            name,
            style: TextStyle(
              color: isActive ? activeColor : inactiveText,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: TextStyle(
              color: isActive ? activeColor : inactivePrimary,
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionLabel({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ─── iOS-style grouped settings card ─────────────────────────────────────────
class _SettingsGroup extends StatelessWidget {
  final bool isDark;
  final Color cardBg;
  final Color divider;
  final Color primary;
  final Color secondary;
  final List<_RowData> rows;

  const _SettingsGroup({
    required this.isDark,
    required this.cardBg,
    required this.divider,
    required this.primary,
    required this.secondary,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 0.5,
                color: divider,
                indent: 64,
              ),
            _buildRow(context, rows[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, _RowData row) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: row.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              // Emoji icon square
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? row.iconBgDark : row.iconBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: Text(row.emoji, style: const TextStyle(fontSize: 17)),
                ),
              ),
              const SizedBox(width: 12),
              // Labels
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.title,
                      style: TextStyle(
                        color: primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (row.subtitle != null)
                      Text(
                        row.subtitle!,
                        style: TextStyle(color: secondary, fontSize: 13),
                      ),
                  ],
                ),
              ),
              if (row.trailing != null) ...[
                row.trailing!,
                const SizedBox(width: 6),
              ],
              Icon(Icons.chevron_right_rounded, color: secondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
