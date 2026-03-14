import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

class YakinCamilerScreen extends StatefulWidget {
  const YakinCamilerScreen({super.key});

  @override
  State<YakinCamilerScreen> createState() => _YakinCamilerScreenState();
}

class _Cami {
  final String isim;
  final double lat;
  final double lon;
  final double mesafe; // metre

  const _Cami({
    required this.isim,
    required this.lat,
    required this.lon,
    required this.mesafe,
  });
}

class _YakinCamilerScreenState extends State<YakinCamilerScreen> {
  List<_Cami> _camiler = [];
  bool _yukleniyor = false;
  String? _hata;
  double? _kullatLat;
  double? _kullaniciLon;
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
  ));
  int _yaricap = 2000; // metre

  @override
  void initState() {
    super.initState();
    _konumAl();
  }

  Future<void> _konumAl() async {
    setState(() { _yukleniyor = true; _hata = null; });
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      _kullatLat = pos.latitude;
      _kullaniciLon = pos.longitude;
      await _camileriGetir(pos.latitude, pos.longitude);
    } catch (e) {
      setState(() {
        _hata = 'Konum alinamadi: $e';
        _yukleniyor = false;
      });
    }
  }

  Future<void> _camileriGetir(double lat, double lon) async {
    try {
      final query = '''
[out:json][timeout:25];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$_yaricap,$lat,$lon);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$_yaricap,$lat,$lon);
);
out center;
''';
      final resp = await _dio.get(
        'https://overpass-api.de/api/interpreter',
        queryParameters: {'data': query},
      );

      if (resp.statusCode == 200) {
        final elements = resp.data['elements'] as List;
        final camiler = <_Cami>[];

        for (final el in elements) {
          double elLat;
          double elLon;

          if (el['type'] == 'node') {
            elLat = (el['lat'] as num).toDouble();
            elLon = (el['lon'] as num).toDouble();
          } else if (el['type'] == 'way' && el['center'] != null) {
            elLat = (el['center']['lat'] as num).toDouble();
            elLon = (el['center']['lon'] as num).toDouble();
          } else {
            continue;
          }

          final tags = el['tags'] as Map? ?? {};
          final isim = tags['name:tr'] ?? tags['name'] ?? 'Cami';
          final mesafe = _hesaplaMesafe(lat, lon, elLat, elLon);

          camiler.add(_Cami(
            isim: isim as String,
            lat: elLat,
            lon: elLon,
            mesafe: mesafe,
          ));
        }

        camiler.sort((a, b) => a.mesafe.compareTo(b.mesafe));
        setState(() {
          _camiler = camiler;
          _yukleniyor = false;
        });
      } else {
        setState(() {
          _hata = 'Camiler yuklenemedi';
          _yukleniyor = false;
        });
      }
    } catch (e) {
      setState(() {
        _hata = 'Hata: $e';
        _yukleniyor = false;
      });
    }
  }

  double _hesaplaMesafe(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0; // metre
    final dLat = _radyan(lat2 - lat1);
    final dLon = _radyan(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_radyan(lat1)) * math.cos(_radyan(lat2)) *
            math.sin(dLon / 2) * math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  double _radyan(double derece) => derece * math.pi / 180;

  String _mesafeStr(double m) {
    if (m < 1000) return '${m.round()} m';
    return '${(m / 1000).toStringAsFixed(1)} km';
  }

  void _haritadaAc(double lat, double lon, String isim) {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;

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
          'Yakin Camiler',
          style: TextStyle(color: Color(0xFFe8c96a), fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
        actions: [
          if (!_yukleniyor)
            IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFFe8c96a)),
              onPressed: _konumAl,
            ),
        ],
      ),
      body: Column(
        children: [
          // Yarıçap seçici
          if (!_yukleniyor && _hata == null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: karanlik ? const Color(0xFF1C1C1E) : Colors.white,
              child: Row(
                children: [
                  const Text('Aralik: ', style: TextStyle(fontWeight: FontWeight.w500)),
                  Expanded(
                    child: SliderTheme(
                      data: const SliderThemeData(trackHeight: 3),
                      child: Slider(
                        value: _yaricap.toDouble(),
                        min: 500,
                        max: 5000,
                        divisions: 9,
                        activeColor: const Color(0xFF1a5c38),
                        label: '${(_yaricap / 1000).toStringAsFixed(1)} km',
                        onChanged: (val) => setState(() => _yaricap = val.round()),
                        onChangeEnd: (_) {
                          if (_kullatLat != null && _kullaniciLon != null) {
                            setState(() { _yukleniyor = true; _camiler = []; });
                            _camileriGetir(_kullatLat!, _kullaniciLon!);
                          }
                        },
                      ),
                    ),
                  ),
                  Text(
                    _yaricap >= 1000
                        ? '${(_yaricap / 1000).toStringAsFixed(1)} km'
                        : '$_yaricap m',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1a5c38),
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: _yukleniyor
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF1a5c38)),
                        SizedBox(height: 16),
                        Text('Camiler aranıyor...', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : _hata != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_off, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(_hata!, style: const TextStyle(color: Colors.grey)),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1a5c38),
                              ),
                              onPressed: _konumAl,
                              child: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    : _camiler.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🕌', style: TextStyle(fontSize: 64)),
                                const SizedBox(height: 16),
                                const Text(
                                  'Etrafinda cami bulunamadi',
                                  style: TextStyle(color: Colors.grey, fontSize: 16),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    setState(() => _yaricap = 5000);
                                    if (_kullatLat != null) {
                                      _camileriGetir(_kullatLat!, _kullaniciLon!);
                                    }
                                  },
                                  child: const Text(
                                    'Aralik genislet (5 km)',
                                    style: TextStyle(color: Color(0xFF1a5c38)),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _camiler.length,
                            itemBuilder: (ctx, i) {
                              final cami = _camiler[i];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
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
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  leading: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F5EC),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Text('🕌', style: TextStyle(fontSize: 22)),
                                    ),
                                  ),
                                  title: Text(
                                    cami.isim,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    _mesafeStr(cami.mesafe),
                                    style: const TextStyle(
                                      color: Color(0xFF1a5c38),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.map_outlined,
                                      color: Color(0xFF1a5c38),
                                    ),
                                    onPressed: () => _haritadaAc(cami.lat, cami.lon, cami.isim),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
