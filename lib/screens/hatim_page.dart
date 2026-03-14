import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hatim_okuma_page.dart';

class HatimPage extends StatefulWidget {
  const HatimPage({super.key});

  @override
  State<HatimPage> createState() => _HatimPageState();
}

class _HatimPageState extends State<HatimPage> {
  int _okunanSayfa = 0;
  int _streak = 0;
  int _rekor = 0;
  double _ilerleme = 0;
  bool _bugunOkundu = false;
  Set<String> _okumaTarihleri = {};

  static const int _toplamSayfa = 604;
  static const int _gunlukHedef = 2;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final tarihler = prefs.getStringList('hatim_tarihler') ?? [];
    setState(() {
      _okunanSayfa = prefs.getInt('hatim_sayfa') ?? 0;
      _streak = prefs.getInt('hatim_streak') ?? 0;
      _rekor = prefs.getInt('hatim_rekor') ?? 0;
      _okumaTarihleri = Set.from(tarihler);
      final sonOkuma = prefs.getString('hatim_son');
      if (sonOkuma != null) {
        final dt = DateTime.tryParse(sonOkuma);
        if (dt != null) {
          final fark = DateTime.now().difference(dt).inDays;
          _bugunOkundu = fark == 0;
        }
      }
      _ilerleme = _okunanSayfa / _toplamSayfa;
    });
  }

  Future<void> _okumayaBasla() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => HatimOkumaPage(guncelSayfa: _okunanSayfa)),
    );
    if (result == true && mounted) {
      await _sayfaOkundu();
    }
  }

  Future<void> _sayfaOkundu() async {
    final prefs = await SharedPreferences.getInstance();
    final bugun = DateTime.now();
    final sonOkumaStr = prefs.getString('hatim_son');
    int yeniStreak = _streak;

    if (sonOkumaStr != null) {
      final dt = DateTime.tryParse(sonOkumaStr)!;
      final fark = bugun.difference(dt).inDays;
      if (fark == 0) return;
      if (fark == 1) yeniStreak++;
      else yeniStreak = 1;
    } else {
      yeniStreak = 1;
    }

    final yeniRekor = yeniStreak > _rekor ? yeniStreak : _rekor;
    final yeniSayfa = (_okunanSayfa + _gunlukHedef).clamp(0, _toplamSayfa);

    // Bugunun tarihini gecmise ekle
    final bugunStr = _tarihStr(bugun);
    final tarihler = {..._okumaTarihleri, bugunStr}.toList();

    await prefs.setInt('hatim_sayfa', yeniSayfa);
    await prefs.setInt('hatim_streak', yeniStreak);
    await prefs.setInt('hatim_rekor', yeniRekor);
    await prefs.setString('hatim_son', bugun.toIso8601String());
    await prefs.setStringList('hatim_tarihler', tarihler);

    setState(() {
      _okunanSayfa = yeniSayfa;
      _streak = yeniStreak;
      _rekor = yeniRekor;
      _ilerleme = yeniSayfa / _toplamSayfa;
      _bugunOkundu = true;
      _okumaTarihleri = Set.from(tarihler);
    });

    if (mounted) _streakKutla(yeniStreak);
  }

  String _tarihStr(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void _streakKutla(int streak) {
    final mesaj = streak == 1
        ? 'Harika bir başlangıç! Devam et!'
        : streak == 7
            ? '1 haftalık seri, tebrikler!'
            : streak == 30
                ? '1 aylık seri! Muhteşem!'
                : '$streak günlük serin var, devam et!';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFfdf8ef),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              streak >= 30 ? '🏆' : streak >= 7 ? '⭐' : '🔥',
              style: const TextStyle(fontSize: 64),
            ),
            const SizedBox(height: 12),
            Text(
              '$streak. Günlük Seri!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1a5c38)),
            ),
            const SizedBox(height: 8),
            Text(mesaj, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam Et', style: TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final kalanSayfa = _toplamSayfa - _okunanSayfa;
    final kalanGun = (kalanSayfa / _gunlukHedef).ceil();
    final yuzde = (_ilerleme * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('1 Yılda Hatim', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // İlerleme kartı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('HATİM İLERLEMESİ', style: TextStyle(color: Color(0xFFaaccaa), fontSize: 12, letterSpacing: 2)),
                  const SizedBox(height: 16),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140, height: 140,
                        child: CircularProgressIndicator(
                          value: _ilerleme,
                          strokeWidth: 12,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFc8a84b)),
                        ),
                      ),
                      Column(
                        children: [
                          Text('%$yuzde', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                          Text('$_okunanSayfa / $_toplamSayfa sayfa', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Stat('Kalan Sayfa', '$kalanSayfa'),
                      _Stat('Kalan Gün', '$kalanGun'),
                      _Stat('Günlük Hedef', '$_gunlukHedef sayfa'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Streak kartı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: karanlik ? const Color(0xFF1a1a2e) : const Color(0xFFfff8e7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFc8a84b).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 48)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_streak Günlük Seri',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF7B3F00)),
                        ),
                        Text(
                          _streak == 0 ? 'Henüz başlamadın' : '$_streak gün üst üste okudun!',
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        if (_rekor > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.emoji_events, size: 14, color: Color(0xFFc8a84b)),
                              const SizedBox(width: 4),
                              Text(
                                'Rekor: $_rekor gün',
                                style: const TextStyle(color: Color(0xFFc8a84b), fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 30 günlük okuma ısı haritası
            _buildHeatmap(karanlik),
            const SizedBox(height: 16),

            // Okuma butonu
            GestureDetector(
              onTap: _bugunOkundu ? null : _okumayaBasla,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: _bugunOkundu
                      ? const LinearGradient(colors: [Colors.grey, Colors.grey])
                      : const LinearGradient(colors: [Color(0xFF1a5c38), Color(0xFF2e9e55)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_bugunOkundu ? Icons.check_circle : Icons.menu_book, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      _bugunOkundu ? 'Bugün tamamlandı!' : 'Bugünkü Okumamı Tamamla',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bilgi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bilgi', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a5c38), fontSize: 15)),
                  SizedBox(height: 8),
                  Text(
                    'Günde 7 dakika oku, 365 günde hatim et.',
                    style: TextStyle(fontSize: 14, color: Color(0xFF1a5c38), fontWeight: FontWeight.w600, height: 1.6),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Her gün yalnızca 7 dakika ayırarak 1 yıl içinde Kuran-ı Kerim\'i hatmedebilirsiniz.',
                    style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmap(bool karanlik) {
    final bugun = DateTime.now();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month, size: 16, color: Color(0xFF1a5c38)),
              const SizedBox(width: 6),
              const Text('Son 30 Gün', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a5c38), fontSize: 14)),
              const Spacer(),
              Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: const Color(0xFF1a5c38), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 4),
                  const Text('Okundu', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  const SizedBox(width: 8),
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 4),
                  const Text('Atlandı', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemCount: 30,
            itemBuilder: (_, i) {
              final gun = bugun.subtract(Duration(days: 29 - i));
              final gunStr = _tarihStr(gun);
              final okundu = _okumaTarihleri.contains(gunStr);
              final bugunMu = i == 29;
              return Tooltip(
                message: '${gun.day}/${gun.month}',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: okundu
                        ? const Color(0xFF1a5c38)
                        : bugunMu
                            ? const Color(0xFF1a5c38).withOpacity(0.15)
                            : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                    border: bugunMu && !okundu ? Border.all(color: const Color(0xFF1a5c38), width: 1) : null,
                  ),
                  child: okundu
                      ? const Center(child: Icon(Icons.check, size: 8, color: Colors.white))
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String baslik;
  final String deger;
  const _Stat(this.baslik, this.deger);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(deger, style: const TextStyle(color: Color(0xFFe8c96a), fontSize: 18, fontWeight: FontWeight.bold)),
        Text(baslik, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}
