import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

class ZikirPage extends StatefulWidget {
  const ZikirPage({super.key});

  @override
  State<ZikirPage> createState() => _ZikirPageState();
}

class _ZikirPageState extends State<ZikirPage> with SingleTickerProviderStateMixin {
  int _sayac = 0;
  int _turSayisi = 0;
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  final List<Map<String, dynamic>> _zikirler = [
    {'ar': 'سُبْحَانَ اللَّهِ', 'tr': 'Subhanallah', 'anlam': 'Allah\'i tenzih ederim', 'hedef': 33},
    {'ar': 'اَلْحَمْدُ لِلَّهِ', 'tr': 'Elhamdulillah', 'anlam': 'Allah\'a hamdolsun', 'hedef': 33},
    {'ar': 'اللَّهُ أَكْبَرُ', 'tr': 'Allahu Ekber', 'anlam': 'Allah en buyuktur', 'hedef': 34},
    {'ar': 'لَا إِلَهَ إِلَّا اللَّهُ', 'tr': 'La ilahe illallah', 'anlam': 'Allah\'tan baska ilah yoktur', 'hedef': 100},
    {'ar': 'أَسْتَغْفِرُ اللَّهَ', 'tr': 'Estagfirullah', 'anlam': 'Allah\'tan bagislanma dilerim', 'hedef': 100},
    {'ar': 'صَلَّى اللَّهُ عَلَيْهِ', 'tr': 'Salavat-i Serife', 'anlam': 'Hz. Peygambere salat', 'hedef': 100},
    {'ar': 'حَسْبُنَا اللَّهُ', 'tr': 'Hasbunallah', 'anlam': 'Allah bize yeter', 'hedef': 40},
    {'ar': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'tr': 'Subhanallahi ve bihamdihi', 'anlam': 'Allah\'i hamd ile tenzih ederim', 'hedef': 100},
    {'ar': 'لَا حَوْلَ وَلَا قُوَّةَ', 'tr': 'La havle vela kuvvete', 'anlam': 'Guc yalniz Allah\'tadir', 'hedef': 40},
    {'ar': 'بِسْمِ اللَّهِ', 'tr': 'Besmele', 'anlam': 'Allah\'in adiyla', 'hedef': 21},
    {'ar': 'يَا اللَّهُ', 'tr': 'Ya Allah', 'anlam': 'Ey Allah', 'hedef': 100},
    {'ar': 'يَا رَحْمَنُ', 'tr': 'Ya Rahman', 'anlam': 'Ey Rahman olan Allah', 'hedef': 100},
    {'ar': 'يَا رَحِيمُ', 'tr': 'Ya Rahim', 'anlam': 'Ey Rahim olan Allah', 'hedef': 100},
    {'ar': 'يَا حَيُّ يَا قَيُّومُ', 'tr': 'Ya Hayyu Ya Kayyum', 'anlam': 'Ey Diri ve Kaim olan', 'hedef': 40},
    {'ar': 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ', 'tr': 'Allahumme salli ala Muhammed', 'anlam': 'Salavat-i Serife (uzun)', 'hedef': 100},
    {'ar': 'رَبِّ اغْفِرْ لِي', 'tr': 'Rabbigfirli', 'anlam': 'Rabbim beni bagisla', 'hedef': 100},
    {'ar': 'تَوَكَّلْتُ عَلَى اللَّهِ', 'tr': 'Tevekkeltü alallah', 'anlam': 'Allah\'a tevekkul ettim', 'hedef': 40},
    {'ar': 'اَللّٰهُمَّ اغْفِرْ لِي', 'tr': 'Allahumme gfirli', 'anlam': 'Allah\'im beni bagisla', 'hedef': 100},
    {'ar': 'سُبْحَانَ اللَّهِ الْعَظِيمِ', 'tr': 'Subhanallahil azim', 'anlam': 'Yuce Allah\'i tenzih ederim', 'hedef': 100},
    {'ar': 'اَللّٰهُمَّ اَنْتَ السَّلَامُ', 'tr': 'Allahumme Antes-Selam', 'anlam': 'Allah\'im sen selamsin', 'hedef': 33},
  ];

  int _seciliIndex = 0;
  final _yeniAd = TextEditingController();
  final _yeniAr = TextEditingController();
  final _yeniHedef = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _yeniAd.dispose();
    _yeniAr.dispose();
    _yeniHedef.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _secili => _zikirler[_seciliIndex];
  int get _hedef => _secili['hedef'];

  void _zikir() {
    HapticFeedback.lightImpact();
    _animCtrl.forward().then((_) => _animCtrl.reverse());
    setState(() {
      _sayac++;
      if (_sayac >= _hedef) {
        _turSayisi++;
        _sayac = 0;
        HapticFeedback.heavyImpact();
        _turTamamlandi();
      }
    });
  }

  void _sifirla() => setState(() { _sayac = 0; _turSayisi = 0; });

  void _turTamamlandi() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFfdf8ef),
        title: const Text('Tur Tamamlandi!', textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.bold, fontSize: 20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text('$_turSayisi. tur', textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1a2e1e))),
            Text('Toplam ${_turSayisi * _hedef} zikir', textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam Et', style: TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _zikirEkle() {
    _yeniAd.clear(); _yeniAr.clear(); _yeniHedef.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFfdf8ef),
        title: const Text('Yeni Zikir Ekle', style: TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(_yeniAd, 'Zikir adi *', false),
            const SizedBox(height: 10),
            _buildTextField(_yeniAr, 'Arapca (opsiyonel)', true),
            const SizedBox(height: 10),
            _buildTextField(_yeniHedef, 'Kac kere *', false, sayi: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Iptal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a5c38), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              if (_yeniAd.text.isNotEmpty && _yeniHedef.text.isNotEmpty) {
                setState(() {
                  _zikirler.add({'ar': _yeniAr.text.isEmpty ? 'ذكر' : _yeniAr.text, 'tr': _yeniAd.text, 'anlam': 'Ozel zikir', 'hedef': int.tryParse(_yeniHedef.text) ?? 33});
                  _seciliIndex = _zikirler.length - 1;
                  _sayac = 0; _turSayisi = 0;
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Ekle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, bool rtl, {bool sayi = false}) {
    return TextField(
      controller: ctrl,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      keyboardType: sayi ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF1a5c38)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF1a5c38))),
      ),
    );
  }

  void _zikirListesiGoster() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1a1a2e) : const Color(0xFFfdf8ef),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, sc) => Column(
          children: [
            Container(margin: const EdgeInsets.symmetric(vertical: 10), width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Zikir Sec', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1a5c38))),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a5c38), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    onPressed: () { Navigator.pop(ctx); _zikirEkle(); },
                    icon: const Icon(Icons.add, color: Colors.white, size: 16),
                    label: const Text('Yeni Ekle', style: TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: _zikirler.length,
                itemBuilder: (ctx, i) {
                  final z = _zikirler[i];
                  final secili = i == _seciliIndex;
                  return ListTile(
                    tileColor: secili ? const Color(0xFFe8f5ec) : null,
                    leading: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: const Color(0xFF1a5c38), borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Text('${z['hedef']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
                    ),
                    title: Text(z['tr'], style: TextStyle(fontWeight: FontWeight.bold, color: secili ? const Color(0xFF1a5c38) : null)),
                    subtitle: Text(z['anlam'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    trailing: Text(z['ar'], style: const TextStyle(fontSize: 16, color: Color(0xFF1a5c38), fontFamily: 'serif'), textDirection: TextDirection.rtl),
                    onTap: () {
                      setState(() { _seciliIndex = i; _sayac = 0; _turSayisi = 0; });
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final zikir = _secili;
    final double ilerleme = _hedef > 0 ? _sayac / _hedef : 0;
    final int kalan = _hedef - _sayac;
    final screenW = MediaQuery.of(context).size.width;
    final cemberBoyut = screenW * 0.72;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Zikirmatik', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Color(0xFFe8c96a)), onPressed: _sifirla),
        ],
      ),
      body: Column(
        children: [
          // Zikir secim bandi
          GestureDetector(
            onTap: _zikirListesiGoster,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)]),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(zikir['tr'], style: const TextStyle(color: Color(0xFFe8c96a), fontSize: 15, fontWeight: FontWeight.bold)),
                        Text(zikir['anlam'], style: const TextStyle(color: Colors.white60, fontSize: 11)),
                      ],
                    ),
                  ),
                  Text(zikir['ar'], style: const TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'serif'), textDirection: TextDirection.rtl),
                  const SizedBox(width: 6),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.white60),
                ],
              ),
            ),
          ),

          // Tur bilgisi
          if (_turSayisi > 0)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1a5c38).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_turSayisi tur tamamlandi  -  Toplam ${_turSayisi * _hedef} zikir',
                style: const TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),

          const Spacer(),

          // BUYUK CEMBER
          GestureDetector(
            onTap: _zikir,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: SizedBox(
                width: cemberBoyut,
                height: cemberBoyut,
                child: CustomPaint(
                  painter: _ZikirCemberPainter(ilerleme: ilerleme, karanlik: karanlik),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_sayac',
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a5c38),
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1a5c38).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$kalan kaldi',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF1a5c38),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hedef: $_hedef',
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              'Zikir cekmek icin cembere dokun',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// Cember CustomPainter - dis beyaz halka azalıyor
class _ZikirCemberPainter extends CustomPainter {
  final double ilerleme;
  final bool karanlik;

  _ZikirCemberPainter({required this.ilerleme, required this.karanlik});

  @override
  void paint(Canvas canvas, Size size) {
    final merkez = Offset(size.width / 2, size.height / 2);
    final yaricap = size.width / 2;
    const kalinlik = 14.0;

    // Arka plan cemberi (gri)
    final arkaBoya = Paint()
      ..color = karanlik ? const Color(0xFF2a2a3e) : const Color(0xFFe8e0d0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(merkez, yaricap - kalinlik / 2, arkaBoya);

    // Dolum cemberi (yesil) - ilerlemeye gore
    final dolumBoya = Paint()
      ..color = const Color(0xFF1a5c38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: merkez, radius: yaricap - kalinlik / 2);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * ilerleme, false, dolumBoya);

    // Beyaz dis halka - azalan (1 - ilerleme)
    final beyazBoya = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final disRect = Rect.fromCircle(center: merkez, radius: yaricap - 2);
    canvas.drawArc(disRect, -math.pi / 2, 2 * math.pi * (1 - ilerleme), false, beyazBoya);

    // Ic daire dolgu
    final icBoya = Paint()
      ..color = karanlik
          ? const Color(0xFF1a1a2e)
          : const Color(0xFFfaf7f0);
    canvas.drawCircle(merkez, yaricap - kalinlik - 4, icBoya);

    // Ic daire golge/kenar
    final kenarBoya = Paint()
      ..color = const Color(0xFF1a5c38).withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(merkez, yaricap - kalinlik - 4, kenarBoya);
  }

  @override
  bool shouldRepaint(_ZikirCemberPainter old) =>
      old.ilerleme != ilerleme || old.karanlik != karanlik;
}
