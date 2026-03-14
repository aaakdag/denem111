import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TesbihScreen extends StatefulWidget {
  const TesbihScreen({super.key});

  @override
  State<TesbihScreen> createState() => _TesbihScreenState();
}

class _TesbihScreenState extends State<TesbihScreen>
    with SingleTickerProviderStateMixin {
  int _count = 0;
  int _toplam = 0;
  String _secilenZikir = 'Subhanallah';
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  static const _zikirler = [
    'Subhanallah',
    'Elhamdulillah',
    'Allahu Ekber',
    'La ilahe illallah',
    'La havle vela kuvvete illa billah',
    'Estağfirullah',
    'Salli ala Muhammed',
    'Bismillah',
  ];

  static const _zikirHedefleri = [33, 99, 100, 1000];

  List<Map<String, dynamic>> _gecmis = [];
  int _hedef = 33;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = TweenSequence([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.92),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.92, end: 1.0),
        weight: 60,
      ),
    ]).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut));
    _yukle();
  }

  Future<void> _yukle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _count = prefs.getInt('tesbih_count') ?? 0;
      _toplam = prefs.getInt('tesbih_toplam') ?? 0;
      _secilenZikir = prefs.getString('tesbih_zikir') ?? 'Subhanallah';
      _hedef = prefs.getInt('tesbih_hedef') ?? 33;
      final gecmisStr = prefs.getStringList('tesbih_gecmis') ?? [];
      _gecmis = gecmisStr.map((s) {
        final parts = s.split('|');
        if (parts.length >= 3) {
          return {
            'zikir': parts[0],
            'sayi': int.tryParse(parts[1]) ?? 0,
            'tarih': parts[2],
          };
        }
        return <String, dynamic>{};
      }).where((m) => m.isNotEmpty).toList();
    });
  }

  Future<void> _kaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tesbih_count', _count);
    await prefs.setInt('tesbih_toplam', _toplam);
    await prefs.setString('tesbih_zikir', _secilenZikir);
    await prefs.setInt('tesbih_hedef', _hedef);
  }

  void _tikla() {
    _animCtrl.forward(from: 0);
    HapticFeedback.lightImpact();

    setState(() {
      _count++;
      _toplam++;
    });

    // Hedef tamamlandı
    if (_count == _hedef) {
      HapticFeedback.mediumImpact();
      _tamamlandi();
    }

    _kaydet();
  }

  void _tamamlandi() {
    // Geçmişe ekle
    final now = DateTime.now();
    final tarihStr = '${now.day}.${now.month}.${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    final yeniKayit = {
      'zikir': _secilenZikir,
      'sayi': _count,
      'tarih': tarihStr,
    };
    setState(() {
      _gecmis.insert(0, yeniKayit);
      if (_gecmis.length > 20) _gecmis.removeLast();
    });

    // Geçmişi kaydet
    SharedPreferences.getInstance().then((prefs) {
      final gecmisStr = _gecmis.map((m) =>
        '${m['zikir']}|${m['sayi']}|${m['tarih']}'
      ).toList();
      prefs.setStringList('tesbih_gecmis', gecmisStr);
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Text('🎉', style: TextStyle(fontSize: 48)),
            Text(
              'Tamamlandi!',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          '$_count kez $_secilenZikir soylediniz.\nMasaAllah!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _count = 0);
              _kaydet();
            },
            child: const Text(
              'Sifirla ve Devam Et',
              style: TextStyle(color: Color(0xFF1a5c38), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _sifirla() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sifirla'),
        content: const Text('Sayaci sifirlamak istiyor musunuz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hayir'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _count = 0);
              _kaydet();
            },
            child: const Text('Evet', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final progress = _hedef > 0 ? (_count % _hedef) / _hedef : 0.0;

    return Scaffold(
      backgroundColor: karanlik ? const Color(0xFF0f0f1a) : const Color(0xFFF2F2F7),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2D1B5E), Color(0xFF4A1E8C)],
            ),
          ),
        ),
        title: const Text(
          'Tesbih Sayaci',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70),
            onPressed: () => _gecmisGoster(context, karanlik),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _sifirla,
          ),
        ],
      ),
      body: Column(
        children: [
          // Zikir seçici
          Container(
            height: 50,
            color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _zikirler.length,
              itemBuilder: (_, i) {
                final secili2 = _secilenZikir == _zikirler[i];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _secilenZikir = _zikirler[i];
                      _count = 0;
                    });
                    _kaydet();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: secili2 ? const Color(0xFF4A1E8C) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: secili2 ? const Color(0xFF4A1E8C) : Colors.grey.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      _zikirler[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: secili2 ? FontWeight.w600 : FontWeight.w400,
                        color: secili2 ? Colors.white : (karanlik ? Colors.white70 : Colors.grey[700]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Hedef seçici
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _zikirHedefleri.map((h) => GestureDetector(
                    onTap: () {
                      setState(() => _hedef = h);
                      _kaydet();
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _hedef == h
                            ? const Color(0xFF4A1E8C).withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _hedef == h
                              ? const Color(0xFF4A1E8C)
                              : Colors.grey.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        '$h',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _hedef == h ? FontWeight.w700 : FontWeight.w400,
                          color: _hedef == h ? const Color(0xFF4A1E8C) : Colors.grey,
                        ),
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 32),

                // Sayaç dairesi
                GestureDetector(
                  onTap: _tikla,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Progress arc
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.grey.withOpacity(0.15),
                            valueColor: AlwaysStoppedAnimation(
                              progress > 0.8
                                  ? Colors.green
                                  : const Color(0xFF4A1E8C),
                            ),
                          ),
                        ),
                        // Main circle
                        Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Color(0xFF4A1E8C), Color(0xFF2D1B5E)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4A1E8C).withOpacity(0.4),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$_count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w700,
                                  height: 1,
                                ),
                              ),
                              Text(
                                '/ $_hedef',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'TIKLA',
                                style: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 11,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Seçili zikir
                Text(
                  _secilenZikir,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: karanlik ? Colors.white : const Color(0xFF2D1B5E),
                  ),
                ),
                const SizedBox(height: 8),

                // Toplam
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A1E8C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Toplam: $_toplam',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4A1E8C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _gecmisGoster(BuildContext context, bool karanlik) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: BoxDecoration(
            color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tesbih Gecmisi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _gecmis.isEmpty
                    ? const Center(
                        child: Text('Henuz kayit yok', style: TextStyle(color: Colors.grey)),
                      )
                    : ListView.builder(
                        controller: ctrl,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _gecmis.length,
                        itemBuilder: (_, i) {
                          final k = _gecmis[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: karanlik ? const Color(0xFF2C2C2E) : const Color(0xFFF9F9F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Text('📿', style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        k['zikir'] as String,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        k['tarih'] as String,
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${k['sayi']}x',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4A1E8C),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
