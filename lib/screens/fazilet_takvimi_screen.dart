import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:hijri/hijri_calendar.dart';
import '../data/fazilet_takvimi_data.dart';

class FaziletTakvimiScreen extends StatefulWidget {
  const FaziletTakvimiScreen({super.key});

  @override
  State<FaziletTakvimiScreen> createState() => _FaziletTakvimiScreenState();
}

class _FaziletTakvimiScreenState extends State<FaziletTakvimiScreen> {
  Position? _position;
  bool _locationLoading = true;

  static const _hicriAylar = [
    '', 'Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir',
    'Cemaziyelevvel', 'Cemaziyelahir', 'Recep', 'Şaban',
    'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce',
  ];

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) setState(() => _locationLoading = false);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) setState(() => _locationLoading = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      if (mounted) setState(() { _position = pos; _locationLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _locationLoading = false);
    }
  }

  PrayerTimes? _getPrayerTimesForDate(DateTime date) {
    if (_position == null) return null;
    try {
      final coords = Coordinates(_position!.latitude, _position!.longitude);
      final params = CalculationMethod.turkey.getParameters();
      params.madhab = Madhab.hanafi;
      return PrayerTimes(coords, DateComponents.from(date), params);
    } catch (_) {
      return null;
    }
  }

  Color _kategoriRengi(String kategori) {
    switch (kategori) {
      case 'kandil': return const Color(0xFF7C3AED);
      case 'ramazan': return const Color(0xFFD97706);
      case 'bayram': return const Color(0xFF10B981);
      default: return const Color(0xFF1a5c38);
    }
  }

  String _kategoriEmoji(String kategori) {
    switch (kategori) {
      case 'kandil': return '🕯️';
      case 'ramazan': return '🌙';
      case 'bayram': return '🎉';
      default: return '⭐';
    }
  }

  String _hicriDateStr(DateTime tarih) {
    try {
      final h = HijriCalendar.fromDate(tarih);
      final ay = (h.hMonth >= 1 && h.hMonth <= 12) ? _hicriAylar[h.hMonth] : '';
      return '${h.hDay} $ay ${h.hYear}';
    } catch (_) {
      return '';
    }
  }

  String _formatTarih(DateTime tarih) {
    const aylar = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    const gunler = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
    return '${tarih.day} ${aylar[tarih.month - 1]} ${tarih.year}, ${gunler[tarih.weekday - 1]}';
  }

  String _fmtTime(DateTime dt) => DateFormat('HH:mm').format(dt);

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final bugun = DateTime.now();
    final bugunHicri = _hicriDateStr(bugun);
    final yaklasilanGun = FaziletTakvimiData.yaklasilanGun();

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fazilet Takvimi',
              style: TextStyle(color: Color(0xFFe8c96a), fontWeight: FontWeight.bold),
            ),
            if (bugunHicri.isNotEmpty)
              Text(
                bugunHicri,
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
          ],
        ),
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hicri tarih banner
            _HicriDateBanner(hicriStr: bugunHicri, karanlik: karanlik),
            const SizedBox(height: 16),

            // Location loading indicator
            if (_locationLoading)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1a5c38)),
                    ),
                    SizedBox(width: 10),
                    Text('Konum alınıyor (namaz vakitleri için)...', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),

            if (!_locationLoading && _position == null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.location_off, color: Colors.orange, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Konum alınamadı. Namaz vakitleri gösterilemiyor.',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),

            // Yaklaşan gün kartı
            if (yaklasilanGun != null) ...[
              _YaklasilanGunCard(
                gun: yaklasilanGun,
                kategoriRengi: _kategoriRengi,
                kategoriEmoji: _kategoriEmoji,
                hicriDateStr: _hicriDateStr,
              ),
              const SizedBox(height: 24),
            ],

            // Tüm özel günler başlığı
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                '2026 YILI ÖZEL GÜN VE GECELER',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1a5c38),
                  letterSpacing: 1.2,
                ),
              ),
            ),

            ...FaziletTakvimiData.ozelGunler.map((gun) {
              final tarih = DateTime.parse(gun['tarih'] as String);
              final gecti = tarih.isBefore(DateTime(bugun.year, bugun.month, bugun.day));
              final prayerTimes = _getPrayerTimesForDate(tarih);
              return _OzelGunCard(
                gun: gun,
                tarih: tarih,
                gecti: gecti,
                prayerTimes: prayerTimes,
                karanlik: karanlik,
                kategoriRengi: _kategoriRengi,
                kategoriEmoji: _kategoriEmoji,
                formatTarih: _formatTarih,
                hicriDateStr: _hicriDateStr,
                fmtTime: _fmtTime,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _HicriDateBanner extends StatelessWidget {
  final String hicriStr;
  final bool karanlik;

  const _HicriDateBanner({required this.hicriStr, required this.karanlik});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const aylar = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    const gunler = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
    final miladiStr = '${now.day} ${aylar[now.month - 1]} ${now.year}, ${gunler[now.weekday - 1]}';

    return Container(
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
        children: [
          const Text(
            '🌙 BUGÜNÜN TARİHİ',
            style: TextStyle(color: Color(0xFFc8a84b), fontSize: 11, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          if (hicriStr.isNotEmpty)
            Text(
              hicriStr,
              style: GoogleFonts.fraunces(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            miladiStr,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _YaklasilanGunCard extends StatelessWidget {
  final Map<String, dynamic> gun;
  final Color Function(String) kategoriRengi;
  final String Function(String) kategoriEmoji;
  final String Function(DateTime) hicriDateStr;

  const _YaklasilanGunCard({
    required this.gun,
    required this.kategoriRengi,
    required this.kategoriEmoji,
    required this.hicriDateStr,
  });

  @override
  Widget build(BuildContext context) {
    final renk = kategoriRengi(gun['kategori'] as String);
    final emoji = kategoriEmoji(gun['kategori'] as String);
    final tarih = DateTime.parse(gun['tarih'] as String);
    final hicri = gun['hicriTarih'] as String? ?? hicriDateStr(tarih);
    final kalanGun = gun['kalanGun'] as int;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [renk, renk.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YAKLAŞAN MÜBAREK GÜN',
                      style: TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.2),
                    ),
                    Text(
                      gun['isim'] as String,
                      style: GoogleFonts.fraunces(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hicri.isNotEmpty)
                      Text(
                        hicri,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_outlined, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  kalanGun == 0 ? 'BUGÜN!' : '$kalanGun gün kaldı',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OzelGunCard extends StatefulWidget {
  final Map<String, dynamic> gun;
  final DateTime tarih;
  final bool gecti;
  final PrayerTimes? prayerTimes;
  final bool karanlik;
  final Color Function(String) kategoriRengi;
  final String Function(String) kategoriEmoji;
  final String Function(DateTime) formatTarih;
  final String Function(DateTime) hicriDateStr;
  final String Function(DateTime) fmtTime;

  const _OzelGunCard({
    required this.gun,
    required this.tarih,
    required this.gecti,
    required this.prayerTimes,
    required this.karanlik,
    required this.kategoriRengi,
    required this.kategoriEmoji,
    required this.formatTarih,
    required this.hicriDateStr,
    required this.fmtTime,
  });

  @override
  State<_OzelGunCard> createState() => _OzelGunCardState();
}

class _OzelGunCardState extends State<_OzelGunCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final renk = widget.kategoriRengi(widget.gun['kategori'] as String);
    final emoji = widget.kategoriEmoji(widget.gun['kategori'] as String);
    final fark = widget.tarih.difference(DateTime.now()).inDays;
    final hicri = widget.gun['hicriTarih'] as String? ?? widget.hicriDateStr(widget.tarih);
    final ameller = widget.gun['onerilenAmeller'] as List;

    final cardBg = widget.gecti
        ? (widget.karanlik ? const Color(0xFF111111) : Colors.grey[100]!)
        : (widget.karanlik ? const Color(0xFF1C1C1E) : Colors.white);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: widget.gecti ? Colors.grey : renk, width: 4),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
          ],
        ),
        child: Column(
          children: [
            // Header row
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.gun['isim'] as String,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: widget.gecti
                                ? Colors.grey
                                : (widget.karanlik ? Colors.white : const Color(0xFF1C1C1E)),
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (hicri.isNotEmpty)
                          Text(
                            hicri,
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.gecti ? Colors.grey[500] : renk,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        Text(
                          widget.formatTarih(widget.tarih),
                          style: TextStyle(
                            fontSize: 11,
                            color: widget.gecti ? Colors.grey[400] : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.gecti ? Colors.grey.withOpacity(0.1) : renk.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.gecti
                              ? 'Geçti'
                              : fark == 0
                                  ? 'BUGÜN!'
                                  : '$fark gün',
                          style: TextStyle(
                            fontSize: 11,
                            color: widget.gecti ? Colors.grey : renk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: Colors.grey,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Expanded details
            if (_expanded) ...[
              Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Açıklama
                    Text(
                      widget.gun['aciklama'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: widget.karanlik ? const Color(0xFFcccccc) : const Color(0xFF444444),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Prayer times
                    if (widget.prayerTimes != null) ...[
                      _PrayerTimesSection(
                        prayerTimes: widget.prayerTimes!,
                        fmtTime: widget.fmtTime,
                        renk: renk,
                        karanlik: widget.karanlik,
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Önerilen ameller
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: renk.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: renk.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ÖNERİLEN AMELLER',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: renk,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...ameller.map((amel) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle, color: renk, size: 15),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    amel as String,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.4,
                                      color: widget.karanlik ? const Color(0xFFdddddd) : const Color(0xFF333333),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrayerTimesSection extends StatelessWidget {
  final PrayerTimes prayerTimes;
  final String Function(DateTime) fmtTime;
  final Color renk;
  final bool karanlik;

  const _PrayerTimesSection({
    required this.prayerTimes,
    required this.fmtTime,
    required this.renk,
    required this.karanlik,
  });

  @override
  Widget build(BuildContext context) {
    final prayers = [
      ('İmsak/Sabah', prayerTimes.fajr),
      ('Öğle', prayerTimes.dhuhr),
      ('İkindi', prayerTimes.asr),
      ('Akşam', prayerTimes.maghrib),
      ('Yatsı', prayerTimes.isha),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: renk.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: renk.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O GÜNKİ NAMAZ VAKİTLERİ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: renk,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: prayers.map((p) {
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      p.$1,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmtTime(p.$2),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: karanlik ? Colors.white : const Color(0xFF1C1C1E),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
