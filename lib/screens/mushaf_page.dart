import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class MushafPage extends StatefulWidget {
  const MushafPage({super.key});

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  static const int _toplamSayfa = 604;
  late PageController _pageController;
  int _mevcutSayfa = 1;
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
  ));
  final Map<int, List<Map<String, dynamic>>?> _sayfaCache = {};
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _sonSayfayiYukle();
  }

  Future<void> _sonSayfayiYukle() async {
    final prefs = await SharedPreferences.getInstance();
    final sonSayfa = prefs.getInt('mushafSonSayfa') ?? 1;
    setState(() {
      _mevcutSayfa = sonSayfa;
      _pageController = PageController(initialPage: sonSayfa - 1);
      _initializing = false;
    });
  }

  Future<List<Map<String, dynamic>>?> _sayfaGetir(int sayfaNo) async {
    if (_sayfaCache.containsKey(sayfaNo)) return _sayfaCache[sayfaNo];

    try {
      final resp = await _dio.get(
        'https://api.alquran.cloud/v2/page/$sayfaNo/quran-uthmani',
      );
      if (resp.statusCode == 200) {
        final ayetler = resp.data['data']['ayahs'] as List;
        final result = ayetler.map<Map<String, dynamic>>((a) => {
          'text': a['text'] as String,
          'surahName': a['surah']?['englishName'] ?? '',
          'surahNameAr': a['surah']?['name'] ?? '',
          'numberInSurah': a['numberInSurah'],
          'surahNumber': a['surah']?['number'],
        }).toList();
        _sayfaCache[sayfaNo] = result;
        return result;
      }
    } catch (_) {}
    // Don't cache failures so retry actually works
    return null;
  }

  Future<void> _sayfayiKaydet(int sayfa) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mushafSonSayfa', sayfa);
  }

  void _sayfayiAtla(int sayfa) {
    if (sayfa < 1 || sayfa > _toplamSayfa) return;
    _pageController.jumpToPage(sayfa - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = karanlik ? const Color(0xFF0f0f0a) : const Color(0xFFFDF8EE);

    if (_initializing) {
      return Scaffold(
        backgroundColor: scaffoldBg,
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF1a5c38)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)],
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mushaf',
              style: TextStyle(color: Color(0xFFe8c96a), fontWeight: FontWeight.bold),
            ),
            Text(
              'Sayfa $_mevcutSayfa / $_toplamSayfa',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
        actions: [
          IconButton(
            icon: const Icon(Icons.navigate_before, color: Color(0xFFe8c96a)),
            onPressed: _mevcutSayfa > 1 ? () => _sayfayiAtla(_mevcutSayfa - 1) : null,
          ),
          IconButton(
            icon: const Icon(Icons.navigate_next, color: Color(0xFFe8c96a)),
            onPressed: _mevcutSayfa < _toplamSayfa ? () => _sayfayiAtla(_mevcutSayfa + 1) : null,
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFFe8c96a)),
            onPressed: () => _sayfaAtlaDialog(context),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _toplamSayfa,
        onPageChanged: (idx) {
          setState(() => _mevcutSayfa = idx + 1);
          _sayfayiKaydet(idx + 1);
        },
        itemBuilder: (context, idx) {
          final sayfaNo = idx + 1;
          return _SayfaWidget(
            sayfaNo: sayfaNo,
            sayfaGetir: _sayfaGetir,
            karanlik: karanlik,
          );
        },
      ),
      bottomNavigationBar: Container(
        height: 48,
        decoration: BoxDecoration(
          color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SliderTheme(
              data: const SliderThemeData(
                trackHeight: 3,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
              ),
              child: Expanded(
                child: Slider(
                  value: _mevcutSayfa.toDouble(),
                  min: 1,
                  max: _toplamSayfa.toDouble(),
                  activeColor: const Color(0xFF1a5c38),
                  inactiveColor: const Color(0xFF1a5c38).withOpacity(0.2),
                  onChanged: (val) => _sayfayiAtla(val.round()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sayfaAtlaDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '$_mevcutSayfa');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sayfaya Atla'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '1 - $_toplamSayfa',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Iptal'),
          ),
          TextButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text);
              if (val != null && val >= 1 && val <= _toplamSayfa) {
                Navigator.pop(ctx, val);
              }
            },
            child: const Text('Git', style: TextStyle(color: Color(0xFF1a5c38))),
          ),
        ],
      ),
    );
    if (result != null) _sayfayiAtla(result);
  }
}

class _SayfaWidget extends StatefulWidget {
  final int sayfaNo;
  final Future<List<Map<String, dynamic>>?> Function(int) sayfaGetir;
  final bool karanlik;

  const _SayfaWidget({
    required this.sayfaNo,
    required this.sayfaGetir,
    required this.karanlik,
  });

  @override
  State<_SayfaWidget> createState() => _SayfaWidgetState();
}

class _SayfaWidgetState extends State<_SayfaWidget> {
  List<Map<String, dynamic>>? _ayetler;
  bool _yukleniyor = true;
  bool _hata = false;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    setState(() { _yukleniyor = true; _hata = false; });
    final data = await widget.sayfaGetir(widget.sayfaNo);
    if (!mounted) return;
    setState(() {
      _ayetler = data;
      _yukleniyor = false;
      _hata = data == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.karanlik ? const Color(0xFF0f0f0a) : const Color(0xFFFDF8EE);
    final textColor = widget.karanlik ? const Color(0xFFF5E6B0) : const Color(0xFF1a2e1e);

    if (_yukleniyor) {
      return Container(
        color: bgColor,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF1a5c38)),
        ),
      );
    }

    if (_hata || _ayetler == null) {
      return Container(
        color: bgColor,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const SizedBox(height: 8),
              const Text(
                'Sayfa yüklenemedi',
                style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'İnternet bağlantınızı kontrol edin\nve tekrar deneyin',
                style: TextStyle(color: Colors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5c38),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _yukle,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // Group ayetler by surah
    final surahGroups = <int, List<Map<String, dynamic>>>{};
    for (final a in _ayetler!) {
      final sNo = a['surahNumber'] as int? ?? 0;
      surahGroups.putIfAbsent(sNo, () => []).add(a);
    }

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // Page number indicator
            Text(
              '${widget.sayfaNo}',
              style: TextStyle(
                color: const Color(0xFFc8a84b),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            // Ayetler as flowing Arabic text
            Text(
              _ayetler!.map((a) => '${a['text']} ۝').join(' '),
              style: GoogleFonts.notoNaskhArabic(
                fontSize: 22,
                color: textColor,
                height: 2.2,
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 16),
            // Surah info
            ...surahGroups.entries.map((e) {
              final ayetler = e.value;
              final first = ayetler.first;
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${first['surahNameAr']} (${first['surahName']}) — ${ayetler.first['numberInSurah']}-${ayetler.last['numberInSurah']}. ayetler',
                  style: TextStyle(
                    fontSize: 11,
                    color: const Color(0xFFc8a84b),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
