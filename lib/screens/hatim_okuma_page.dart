import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import '../data/quran_data.dart';
import '../services/quran_api_service.dart';
import '../services/app_state.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';

class HatimOkumaPage extends StatefulWidget {
  final int guncelSayfa;
  const HatimOkumaPage({super.key, this.guncelSayfa = 0});

  @override
  State<HatimOkumaPage> createState() => _HatimOkumaPageState();
}

class _HatimOkumaPageState extends State<HatimOkumaPage> with SingleTickerProviderStateMixin {
  // Navigation state
  Map<String, dynamic>? _secilenSure;
  List<Map<String, dynamic>> _ayetler = [];
  bool _yukleniyor = false;

  // 7-dakika geri sayım (365 gün × 7 dk = hatim)
  static const int _hedefSaniye = 420;
  int _kalanSaniye = _hedefSaniye;
  Timer? _timer;
  bool _timerBitti = false;
  bool _oturumBasladi = false;

  // İlerleme
  int _okunanAyet = 0;
  static const int _hedefAyet = 20;
  bool _tamamlanabilir = false;

  // Özet overlay
  bool _ozetGosteriliyor = false;

  // Bismillah splash
  bool _bismillahGoster = true;
  late AnimationController _splashCtrl;
  late Animation<double> _splashOpacity;

  // DND
  bool _dndIstendi = false;

  // Ses
  final AudioService _audio = AudioService();
  int? _oynatilan;

  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _splashCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _splashOpacity = CurvedAnimation(parent: _splashCtrl, curve: Curves.easeInOut);
    _splashCtrl.forward();
    Future.delayed(const Duration(seconds: 2), _splashBitti);
  }

  void _splashBitti() {
    if (!mounted) return;
    _splashCtrl.reverse().then((_) {
      if (!mounted) return;
      setState(() => _bismillahGoster = false);
      _dndSor();
    });
  }

  Future<void> _dndSor() async {
    if (!mounted) return;
    final cevap = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFfdf8ef),
        title: const Text('Odaklanma Modu', textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a5c38), fontSize: 16)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🔕', style: TextStyle(fontSize: 52)),
            SizedBox(height: 10),
            Text(
              'Okuma sırasında bildirimleri kapatalım mı?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hayır', style: TextStyle(color: Colors.grey, fontSize: 15)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1a5c38),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Evet', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
    if (cevap == true) {
      _dndIstendi = true;
      await _dndAc();
    }
    _oturumBaslat();
  }

  Future<void> _dndAc() async {
    try {
      final status = await Permission.accessNotificationPolicy.status;
      if (!status.isGranted) {
        await Permission.accessNotificationPolicy.request();
      }
      // Android'de DND'yi programatik kontrol için sistem ayarları yeterli
    } catch (_) {}
  }

  void _oturumBaslat() {
    if (!mounted) return;
    setState(() => _oturumBasladi = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_kalanSaniye > 0) {
          _kalanSaniye--;
        } else if (!_timerBitti) {
          _timerBitti = true;
          _tamamlanabilir = true;
          _timer?.cancel();
          _ozetGoster();
        }
      });
    });
  }

  void _ozetGoster() {
    if (mounted) setState(() => _ozetGosteriliyor = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _splashCtrl.dispose();
    _scrollCtrl.removeListener(_scrollTakip);
    _scrollCtrl.dispose();
    _audio.bitir();
    super.dispose();
  }

  String get _timerMetni {
    final dk = _kalanSaniye ~/ 60;
    final sn = _kalanSaniye % 60;
    return '${dk.toString().padLeft(2, '0')}:${sn.toString().padLeft(2, '0')}';
  }

  double get _timerIlerleme => 1.0 - (_kalanSaniye / _hedefSaniye);

  Future<void> _sureSec(Map<String, dynamic> sure) async {
    _scrollCtrl.removeListener(_scrollTakip);
    setState(() {
      _secilenSure = sure;
      _yukleniyor = true;
      _ayetler = [];
      _okunanAyet = 0;
    });
    final dil = context.read<AppState>().dil;
    final data = await QuranApiService.sureTamGetir(sure['no'], dil);
    if (!mounted) return;
    setState(() {
      _ayetler = data ?? [];
      _yukleniyor = false;
    });
    _scrollCtrl.addListener(_scrollTakip);
  }

  void _scrollTakip() {
    if (!_scrollCtrl.hasClients || _ayetler.isEmpty) return;
    const tahminiYukseklik = 150.0;
    final index = (_scrollCtrl.offset / tahminiYukseklik).floor() + 2;
    final yeni = index.clamp(0, _ayetler.length);
    if (yeni > _okunanAyet) {
      setState(() {
        _okunanAyet = yeni;
        if (_okunanAyet >= 10) _tamamlanabilir = true;
      });
    }
  }

  Future<void> _ayetCal(int ayetNo, int globalNo) async {
    const hafiz = 'Alafasy_128kbps';
    if (_oynatilan == ayetNo) {
      await _audio.durdur();
      setState(() => _oynatilan = null);
      return;
    }
    setState(() => _oynatilan = ayetNo);
    _audio.hafizAyarla(hafiz);
    await _audio.ayetCal(_secilenSure!['no'], ayetNo, globalNo);
    if (mounted) {
      _audio.player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed && mounted) {
          setState(() => _oynatilan = null);
        }
      });
    }
  }

  void _tamamla() {
    _timer?.cancel();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: karanlik ? const Color(0xFF0f0f1a) : const Color(0xFFfaf7f0),
      appBar: _oturumBasladi ? _buildAppBar() : null,
      body: Stack(
        children: [
          // Ana içerik
          if (_oturumBasladi)
            Column(
              children: [
                Expanded(
                  child: _secilenSure == null
                      ? _buildSureListesi(karanlik)
                      : _yukleniyor
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a5c38)))
                          : _buildAyetOkuyucu(karanlik),
                ),
                if (_secilenSure != null) _buildTamamlaBar(karanlik),
              ],
            ),

          // Bismillah splash
          if (_bismillahGoster)
            FadeTransition(
              opacity: _splashOpacity,
              child: Container(
                color: const Color(0xFF0d3a22),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيمِ',
                        style: TextStyle(
                          color: Color(0xFFe8c96a),
                          fontSize: 28,
                          fontFamily: 'serif',
                          height: 2,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Rahman ve Rahim olan Allah\'ın adıyla',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Süre doldu özet overlay
          if (_ozetGosteriliyor)
            _buildOzetOverlay(karanlik),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final ilerleme = _timerIlerleme;
    final renk = _timerBitti ? const Color(0xFFc8a84b) : const Color(0xFF2e9e55);
    final state = context.read<AppState>();

    return AppBar(
      actions: [
        IconButton(
          icon: const Icon(Icons.text_decrease, color: Color(0xFFe8c96a), size: 20),
          onPressed: state.fontSizeAzalt,
          tooltip: 'Yazı küçült',
        ),
        Text(
          state.arabicFontSize.toInt().toString(),
          style: const TextStyle(color: Color(0xFFe8c96a), fontSize: 13, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.text_increase, color: Color(0xFFe8c96a), size: 20),
          onPressed: state.fontSizeArtir,
          tooltip: 'Yazı büyüt',
        ),
      ],
      leading: _secilenSure != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFe8c96a)),
              onPressed: () {
                _scrollCtrl.removeListener(_scrollTakip);
                setState(() {
                  _secilenSure = null;
                  _ayetler = [];
                });
              },
            )
          : IconButton(
              icon: const Icon(Icons.close, color: Color(0xFFe8c96a)),
              onPressed: () {
                _timer?.cancel();
                Navigator.pop(context, false);
              },
            ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _secilenSure != null ? _secilenSure!['tr'] : 'Okuma Oturumu',
            style: const TextStyle(color: Color(0xFFe8c96a), fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            _secilenSure != null
                ? '${_secilenSure!['ayet']} ayet  -  ${_secilenSure!['yer']}'
                : 'Okumak istediğiniz sureyi seçin',
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: Container(
          color: const Color(0xFF0d3a22),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    _timerBitti ? Icons.check_circle : Icons.timer,
                    size: 14,
                    color: _timerBitti ? const Color(0xFFc8a84b) : Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _timerBitti ? '✓ 7 dk tamamlandı!' : _timerMetni,
                    style: TextStyle(
                      color: _timerBitti ? const Color(0xFFc8a84b) : Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!_timerBitti) ...[
                    const SizedBox(width: 4),
                    const Text('kaldı', style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                  const Spacer(),
                  Text(
                    '$_okunanAyet / $_hedefAyet ayet',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ilerleme,
                  backgroundColor: Colors.white.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(renk),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSureListesi(bool karanlik) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: karanlik ? const Color(0xFF1a1a2e) : const Color(0xFFf0ebe0),
          child: const Row(
            children: [
              Icon(Icons.menu_book, color: Color(0xFF1a5c38), size: 16),
              SizedBox(width: 8),
              Text('Bir sure seçin ve okumaya başlayın', style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: QuranData.sureler.length,
            itemBuilder: (context, i) {
              final sure = QuranData.sureler[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 5)],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  leading: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1a5c38), Color(0xFF2e9e55)]),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(
                      child: Text('${sure['no']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                  title: Text(
                    sure['tr'],
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: karanlik ? Colors.white : const Color(0xFF1a2e1e)),
                  ),
                  subtitle: Text('${sure['ayet']} ayet  -  ${sure['yer']}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  trailing: Text(sure['ar'], style: const TextStyle(fontSize: 18, color: Color(0xFF1a5c38), fontFamily: 'serif'), textDirection: TextDirection.rtl),
                  onTap: () => _sureSec(sure),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAyetOkuyucu(bool karanlik) {
    final arabicSize = context.read<AppState>().arabicFontSize;
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(12),
      itemCount: _ayetler.length,
      itemBuilder: (context, i) {
        final ayet = _ayetler[i];
        final no = ayet['no'] as int;
        final globalNo = ayet['globalNo'] as int? ?? 1;
        final okundu = no <= _okunanAyet;
        final oynat = _oynatilan == no;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: okundu
                ? (karanlik ? const Color(0xFF0d2b1a) : const Color(0xFFf0faf4))
                : (karanlik ? const Color(0xFF1a1a2e) : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: oynat
                ? Border.all(color: const Color(0xFF1a5c38), width: 1.5)
                : okundu
                    ? Border.all(color: const Color(0xFF1a5c38).withOpacity(0.4), width: 1)
                    : null,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: okundu ? const Color(0xFF1a5c38) : const Color(0xFF1a5c38).withOpacity(0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: okundu
                                ? const Icon(Icons.check, size: 14, color: Colors.white)
                                : Text('$no', style: const TextStyle(color: Color(0xFF1a5c38), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => _ayetCal(no, globalNo),
                          child: Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              color: oynat ? const Color(0xFF1a5c38) : const Color(0xFF1a5c38).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              oynat ? Icons.pause : Icons.play_arrow,
                              size: 16,
                              color: oynat ? Colors.white : const Color(0xFF1a5c38),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ayet['ar'] ?? '',
                        style: TextStyle(
                          fontSize: arabicSize,
                          color: karanlik ? Colors.white : const Color(0xFF1a2e1e),
                          fontFamily: 'serif',
                          height: 1.8,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                if (ayet['transliteration'] != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ayet['transliteration'],
                      style: TextStyle(fontSize: 12, color: karanlik ? const Color(0xFFaaaaaa) : const Color(0xFF1a5c38).withOpacity(0.75), fontStyle: FontStyle.italic, height: 1.5),
                    ),
                  ),
                ],
                if (ayet['meal'] != null) ...[
                  const Divider(height: 14, color: Color(0xFFe8e0d0)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ayet['meal'],
                      style: TextStyle(fontSize: 13, color: karanlik ? const Color(0xFFcccccc) : const Color(0xFF444444), height: 1.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTamamlaBar(bool karanlik) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_tamamlanabilir)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Tamamlamak için en az 7 dakika okuyun veya 10 ayet geçin',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _tamamlanabilir ? _tamamla : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a5c38),
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.check_circle, color: Colors.white),
              label: const Text(
                'Bugünkü Okumamı Tamamla',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOzetOverlay(bool karanlik) {
    // Oturum özeti: okunan ayetler, tahmini sayfa, kalan
    final tahminiSayfa = (_okunanAyet / 10.3).toStringAsFixed(1);
    final motivasyon = _streak_Mesaj();

    return Container(
      color: Colors.black.withOpacity(0.65),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 52)),
                const SizedBox(height: 8),
                const Text(
                  '7 Dakika Tamamlandı!',
                  style: TextStyle(color: Color(0xFFe8c96a), fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      _OzetSatir('📖', 'Bugün okunan', '$_okunanAyet ayet (~$tahminiSayfa sayfa)'),
                      const SizedBox(height: 8),
                      _OzetSatir('📚', 'Toplam sayfa', '${widget.guncelSayfa + 2} / 604'),
                      const SizedBox(height: 8),
                      _OzetSatir('📅', 'Kalan gün (est.)', '${((604 - (widget.guncelSayfa + 2)) / 2).ceil()} gün'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  motivasyon,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                if (_dndIstendi) ...[
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_active, color: Color(0xFFc8a84b), size: 14),
                      SizedBox(width: 6),
                      Text('Rahatsız etme modunu kapatmayı unutmayın!', style: TextStyle(color: Color(0xFFc8a84b), fontSize: 11)),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _ozetGosteriliyor = false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white38),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Devam Et'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _tamamla,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFc8a84b),
                          foregroundColor: const Color(0xFF0d2b1a),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Tamamla', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _streak_Mesaj() {
    // Generic motivational messages (streak is tracked in HatimPage)
    const mesajlar = [
      'Her gün bir adım daha. Allah yolculuğunu kolaylaştırsın.',
      'Kuran\'la geçirilen her an berekettir.',
      'Devam et, alışkanlık güç kazandıkça kolaylaşır.',
      'Bugünkü okuman yarına ışık olsun.',
    ];
    return mesajlar[DateTime.now().day % mesajlar.length];
  }
}

class _OzetSatir extends StatelessWidget {
  final String emoji;
  final String baslik;
  final String deger;
  const _OzetSatir(this.emoji, this.baslik, this.deger);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(baslik, style: const TextStyle(color: Colors.white60, fontSize: 13)),
        const Spacer(),
        Text(deger, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
