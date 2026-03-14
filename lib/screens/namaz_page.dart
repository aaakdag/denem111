import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';
import '../services/app_state.dart';
import '../services/notification_service.dart';

class NamazPage extends StatefulWidget {
  const NamazPage({super.key});

  @override
  State<NamazPage> createState() => _NamazPageState();
}

class _NamazPageState extends State<NamazPage> {
  PrayerTimes? _vakitler;
  bool _yukleniyor = true;
  String _konum = 'Konum aliniyor...';
  String _hata = '';

  @override
  void initState() {
    super.initState();
    _vakitleriGetir();
  }

  Future<void> _vakitleriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = '';
    });
    try {
      final servisAcik = await Geolocator.isLocationServiceEnabled();
      if (!servisAcik) {
        setState(() {
          _hata = 'Konum servisleri kapali. Ayarlardan acin.';
          _yukleniyor = false;
        });
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          setState(() {
            _hata = 'Konum izni reddedildi.';
            _yukleniyor = false;
          });
          return;
        }
      }
      if (perm == LocationPermission.deniedForever) {
        setState(() {
          _hata = 'Konum izni kalici reddedildi.';
          _yukleniyor = false;
        });
        await Geolocator.openAppSettings();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );

      String sehirAdi = '${pos.latitude.toStringAsFixed(2)}°N, ${pos.longitude.toStringAsFixed(2)}°E';
      try {
        final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          sehirAdi = '${p.locality ?? p.subAdministrativeArea ?? ''}, ${p.country ?? ''}';
        }
      } catch (_) {}

      final coords = Coordinates(pos.latitude, pos.longitude);
      final params = CalculationMethod.turkey.getParameters();
      params.madhab = Madhab.hanafi;
      final vakitler = PrayerTimes.today(coords, params);

      if (mounted) {
        setState(() {
          _vakitler = vakitler;
          _konum = sehirAdi;
          _yukleniyor = false;
        });

        // Ezan bildirimlerini kur
        final state = context.read<AppState>();
        state.sehirAdiGuncelle(sehirAdi);
        await NotificationService()
            .ezanBildirimleriniKur(vakitler, state.ezanBildirimler);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hata = 'Konum alinamadi. Demo veri gosteriliyor.';
          _yukleniyor = false;
        });
      }
    }
  }

  String _formatSaat(DateTime? dt) {
    if (dt == null) return '--:--';
    return DateFormat('HH:mm').format(dt);
  }

  Prayer _aktifVakit() => _vakitler?.currentPrayer() ?? Prayer.none;

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<AppState>();
    final bugun = DateFormat('d MMMM yyyy - EEEE', 'tr_TR').format(DateTime.now());

    final vakitListesi = _vakitler == null
        ? [
            {'isim': 'İmsak', 'saat': '05:42', 'ikon': Icons.nightlight_round, 'id': Prayer.fajr, 'key': 'fajr'},
            {'isim': 'Güneş', 'saat': '07:14', 'ikon': Icons.wb_sunny_outlined, 'id': Prayer.sunrise, 'key': 'sunrise'},
            {'isim': 'Öğle', 'saat': '12:48', 'ikon': Icons.wb_sunny, 'id': Prayer.dhuhr, 'key': 'dhuhr'},
            {'isim': 'İkindi', 'saat': '15:52', 'ikon': Icons.wb_twilight, 'id': Prayer.asr, 'key': 'asr'},
            {'isim': 'Akşam', 'saat': '18:19', 'ikon': Icons.nights_stay_outlined, 'id': Prayer.maghrib, 'key': 'maghrib'},
            {'isim': 'Yatsı', 'saat': '19:45', 'ikon': Icons.nightlight, 'id': Prayer.isha, 'key': 'isha'},
          ]
        : [
            {'isim': 'İmsak', 'saat': _formatSaat(_vakitler!.fajr), 'ikon': Icons.nightlight_round, 'id': Prayer.fajr, 'key': 'fajr'},
            {'isim': 'Güneş', 'saat': _formatSaat(_vakitler!.sunrise), 'ikon': Icons.wb_sunny_outlined, 'id': Prayer.sunrise, 'key': 'sunrise'},
            {'isim': 'Öğle', 'saat': _formatSaat(_vakitler!.dhuhr), 'ikon': Icons.wb_sunny, 'id': Prayer.dhuhr, 'key': 'dhuhr'},
            {'isim': 'İkindi', 'saat': _formatSaat(_vakitler!.asr), 'ikon': Icons.wb_twilight, 'id': Prayer.asr, 'key': 'asr'},
            {'isim': 'Akşam', 'saat': _formatSaat(_vakitler!.maghrib), 'ikon': Icons.nights_stay_outlined, 'id': Prayer.maghrib, 'key': 'maghrib'},
            {'isim': 'Yatsı', 'saat': _formatSaat(_vakitler!.isha), 'ikon': Icons.nightlight, 'id': Prayer.isha, 'key': 'isha'},
          ];

    final aktif = _aktifVakit();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Namaz Vakitleri',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFe8c96a)),
            onPressed: _vakitleriGetir,
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1a5c38)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Konum banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on,
                                color: Color(0xFFe8c96a), size: 16),
                            const SizedBox(width: 6),
                            Text(_konum,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(bugun,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12)),
                        if (_hata.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(_hata,
                              style: const TextStyle(
                                  color: Colors.orange, fontSize: 11)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Vakit listesi
                  ...vakitListesi.map((v) {
                    final isAktif =
                        _vakitler != null && aktif == v['id'];
                    final key = v['key'] as String;
                    // Güneş vakti için bildirim yok
                    final hasToggle = key != 'sunrise';
                    final bildirimAcik =
                        state.ezanBildirimler[key] ?? false;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        gradient: isAktif
                            ? const LinearGradient(colors: [
                                Color(0xFF1a5c38),
                                Color(0xFF2e9e55)
                              ])
                            : null,
                        color: isAktif
                            ? null
                            : (karanlik
                                ? const Color(0xFF1a1a2e)
                                : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 2))
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        leading: Icon(
                          v['ikon'] as IconData,
                          color: isAktif
                              ? const Color(0xFFe8c96a)
                              : const Color(0xFF1a5c38),
                          size: 26,
                        ),
                        title: Text(
                          v['isim'] as String,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isAktif
                                ? Colors.white
                                : (karanlik
                                    ? Colors.white
                                    : const Color(0xFF1a2e1e)),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              v['saat'] as String,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isAktif
                                    ? const Color(0xFFe8c96a)
                                    : const Color(0xFF1a5c38),
                              ),
                            ),
                            if (hasToggle) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  await state.ezanBildirimDegistir(
                                      key, !bildirimAcik);
                                  if (_vakitler != null) {
                                    await NotificationService()
                                        .ezanBildirimleriniKur(
                                            _vakitler!,
                                            state.ezanBildirimler);
                                  }
                                },
                                child: Icon(
                                  bildirimAcik
                                      ? Icons.notifications_active
                                      : Icons.notifications_off_outlined,
                                  size: 20,
                                  color: bildirimAcik
                                      ? (isAktif
                                          ? Colors.white
                                          : const Color(0xFFc8a84b))
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 12),
                  // Bildirim açıklaması
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: karanlik
                          ? const Color(0xFF1a1a2e)
                          : const Color(0xFFfff8e7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFc8a84b).withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.notifications,
                            color: Color(0xFFc8a84b), size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Zil ikonuna dokunarak her vakit için ezan bildirimi açıp kapatabilirsiniz.',
                            style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF8a7040),
                                height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
