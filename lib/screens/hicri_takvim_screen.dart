import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;

class HicriTakvimScreen extends StatefulWidget {
  const HicriTakvimScreen({super.key});

  @override
  State<HicriTakvimScreen> createState() => _HicriTakvimScreenState();
}

class _HicriTakvimScreenState extends State<HicriTakvimScreen> {
  late DateTime _secilenAy;
  late HijriCalendar _bugunHicri;

  @override
  void initState() {
    super.initState();
    _secilenAy = DateTime.now();
    _bugunHicri = HijriCalendar.now();
  }

  static const _hicriAylar = [
    'Muharrem', 'Sefer', 'Rebiulevvel', 'Rebiulahir',
    'Cemazielevvel', 'Cemazielahir', 'Recep', 'Saban',
    'Ramazan', 'Sevval', 'Zilkade', 'Zilhicce',
  ];

  static const _turGunler = ['Pzt', 'Sal', 'Car', 'Per', 'Cum', 'Cmt', 'Paz'];

  bool _ozelGunMu(HijriCalendar h) {
    final ozelGunler = {
      // Ramazan
      (9, 1): 'Ramazan Baslangici',
      (9, 27): 'Kadir Gecesi',
      // Bayramlar
      (10, 1): 'Ramazan Bayrami',
      (12, 10): 'Kurban Bayrami',
      // Mevlid
      (3, 12): 'Mevlid Kandili',
      // Muharrem
      (1, 10): 'Asure Gunu',
      // Regaip
      (7, 1): 'Recep Baslangici',
      (7, 27): 'Miras Gecesi',
      // Berat
      (8, 15): 'Berat Kandili',
    };
    return ozelGunler.containsKey((h.hMonth, h.hDay));
  }

  String _ozelGunAdi(HijriCalendar h) {
    final ozelGunler = {
      (9, 1): 'Ramazan Baslangici',
      (9, 27): 'Kadir Gecesi',
      (10, 1): 'Ramazan Bayrami',
      (12, 10): 'Kurban Bayrami',
      (3, 12): 'Mevlid Kandili',
      (1, 10): 'Asure Gunu',
      (7, 1): 'Recep Baslangici',
      (7, 27): 'Miras Gecesi',
      (8, 15): 'Berat Kandili',
    };
    return ozelGunler[(h.hMonth, h.hDay)] ?? '';
  }

  bool _ramazanMi(HijriCalendar h) => h.hMonth == 9;

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final bugun = DateTime.now();
    final hicriAdi = _hicriAylar[_bugunHicri.hMonth - 1];

    // Build calendar days
    final firstDay = DateTime(_secilenAy.year, _secilenAy.month, 1);
    final lastDay = DateTime(_secilenAy.year, _secilenAy.month + 1, 0);
    final startWeekday = firstDay.weekday; // 1=Mon, 7=Sun
    final totalDays = lastDay.day;

    return Scaffold(
      backgroundColor: karanlik ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)],
            ),
          ),
        ),
        title: const Text(
          'Hicri Takvim',
          style: TextStyle(color: Color(0xFFe8c96a), fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Bugun Hicri tarih kartı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1a5c38), Color(0xFF0d3a22)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    'BUGUN',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_bugunHicri.hDay} $hicriAdi ${_bugunHicri.hYear}',
                    style: GoogleFonts.fraunces(
                      color: const Color(0xFFc8a84b),
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d MMMM y, EEEE', 'tr').format(bugun),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  if (_ramazanMi(_bugunHicri)) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFc8a84b).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFc8a84b).withOpacity(0.5)),
                      ),
                      child: Text(
                        'MUBAREK RAMAZAN AYI',
                        style: const TextStyle(
                          color: Color(0xFFc8a84b),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                  if (_ozelGunMu(_bugunHicri)) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _ozelGunAdi(_bugunHicri),
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ay navigasyon
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Color(0xFF1a5c38)),
                    onPressed: () => setState(() {
                      _secilenAy = DateTime(_secilenAy.year, _secilenAy.month - 1);
                    }),
                  ),
                  Column(
                    children: [
                      Text(
                        DateFormat('MMMM y', 'tr').format(_secilenAy),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: karanlik ? Colors.white : const Color(0xFF1C1C1E),
                        ),
                      ),
                      Text(
                        _hicriAylarMetni(_secilenAy),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1a5c38),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Color(0xFF1a5c38)),
                    onPressed: () => setState(() {
                      _secilenAy = DateTime(_secilenAy.year, _secilenAy.month + 1);
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Takvim
            Container(
              decoration: BoxDecoration(
                color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Gün başlıkları
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: _turGunler.map((g) => Expanded(
                        child: Text(
                          g,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: g == 'Cum'
                                ? const Color(0xFF1a5c38)
                                : karanlik ? Colors.white60 : Colors.grey,
                          ),
                        ),
                      )).toList(),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE8F5EC)),
                  // Günler
                  _buildCalendarGrid(
                    context,
                    firstDay,
                    startWeekday,
                    totalDays,
                    bugun,
                    karanlik,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ozel gunler
            _OzelGunlerKart(karanlik: karanlik),
          ],
        ),
      ),
    );
  }

  String _hicriAylarMetni(DateTime miladi) {
    final h = HijriCalendar.fromDate(DateTime(miladi.year, miladi.month, 15));
    return _hicriAylar[h.hMonth - 1];
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    DateTime firstDay,
    int startWeekday,
    int totalDays,
    DateTime bugun,
    bool karanlik,
  ) {
    final cells = <Widget>[];
    // Bos gunler (ay baslamadan once)
    final emptyBefore = startWeekday - 1;
    for (int i = 0; i < emptyBefore; i++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= totalDays; day++) {
      final date = DateTime(_secilenAy.year, _secilenAy.month, day);
      final hicri = HijriCalendar.fromDate(date);
      final isBugun = date.year == bugun.year &&
          date.month == bugun.month &&
          date.day == bugun.day;
      final isCuma = date.weekday == DateTime.friday;
      final isOzel = _ozelGunMu(hicri);
      final isRamazan = _ramazanMi(hicri);

      cells.add(
        Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isBugun
                ? const Color(0xFF1a5c38)
                : isOzel
                    ? Colors.orange.withOpacity(0.15)
                    : isRamazan
                        ? const Color(0xFF1a5c38).withOpacity(0.05)
                        : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isBugun ? FontWeight.w700 : FontWeight.w400,
                  color: isBugun
                      ? Colors.white
                      : isCuma
                          ? const Color(0xFF1a5c38)
                          : karanlik ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
              Text(
                '${hicri.hDay}',
                style: TextStyle(
                  fontSize: 9,
                  color: isBugun ? Colors.white70 : const Color(0xFFc8a84b),
                ),
              ),
              if (isOzel)
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 0.85,
        children: cells,
      ),
    );
  }
}

class _OzelGunlerKart extends StatelessWidget {
  final bool karanlik;
  const _OzelGunlerKart({required this.karanlik});

  static const _ozelGunler = [
    {'tarih': '1 Muharrem', 'isim': 'Hicri Yilbasi', 'aciklama': 'Islam takviminin yeni yili', 'renk': 0xFF1a5c38},
    {'tarih': '10 Muharrem', 'isim': 'Asure Gunu', 'aciklama': 'Hz. Musa\'nin kurtulus gunu', 'renk': 0xFF2563EB},
    {'tarih': '12 Rebiulevvel', 'isim': 'Mevlid Kandili', 'aciklama': 'Hz. Muhammed\'in dogum gunu', 'renk': 0xFFc8a84b},
    {'tarih': '27 Recep', 'isim': 'Miras (Mirac) Kandili', 'aciklama': 'Peygamberin miracini anma', 'renk': 0xFF7C3AED},
    {'tarih': '15 Saban', 'isim': 'Berat Kandili', 'aciklama': 'Magfiret ve kurtuluş gecesi', 'renk': 0xFF059669},
    {'tarih': '1 Ramazan', 'isim': 'Ramazan Baslangici', 'aciklama': 'Mubarek Ramazan orucu baslangici', 'renk': 0xFFD97706},
    {'tarih': '27 Ramazan', 'isim': 'Kadir Gecesi', 'aciklama': 'Bin aydan hayirli gece', 'renk': 0xFFDB2777},
    {'tarih': '1 Sevval', 'isim': 'Ramazan Bayrami', 'aciklama': 'Uc gunluk bayram - Eid al-Fitr', 'renk': 0xFF10B981},
    {'tarih': '10 Zilhicce', 'isim': 'Kurban Bayrami', 'aciklama': 'Dort gunluk bayram - Eid al-Adha', 'renk': 0xFFEF4444},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: const Text(
            'MUBAREK GUN VE GECELER',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1a5c38),
              letterSpacing: 1.2,
            ),
          ),
        ),
        ..._ozelGunler.map((g) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: Color(g['renk'] as int),
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g['isim'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: karanlik ? Colors.white : const Color(0xFF1C1C1E),
                      ),
                    ),
                    Text(
                      g['aciklama'] as String,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(g['renk'] as int).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  g['tarih'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(g['renk'] as int),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
