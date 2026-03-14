import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';

class KiblePusulaScreen extends StatefulWidget {
  const KiblePusulaScreen({super.key});

  @override
  State<KiblePusulaScreen> createState() => _KiblePusulaScreenState();
}

class _KiblePusulaScreenState extends State<KiblePusulaScreen>
    with SingleTickerProviderStateMixin {
  double? _pusulaAci = 0;
  double? _kibleAci; // Kıbleden kaç derece uzakta
  double _kullaniciLat = 0;
  double _kullaniciLon = 0;
  bool _konumAlindi = false;
  bool _yukleniyor = true;
  String? _hata;

  // Kabe koordinatları
  static const double _kabeLat = 21.4225;
  static const double _kabeLon = 39.8262;

  late AnimationController _animController;
  late Animation<double> _pusulaAnim;
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pusulaAnim = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _konumAl();
  }

  Future<void> _konumAl() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      setState(() {
        _kullaniciLat = pos.latitude;
        _kullaniciLon = pos.longitude;
        _konumAlindi = true;
        _yukleniyor = false;
      });
      _pusulaBaslat();
    } catch (e) {
      setState(() {
        _hata = 'Konum alinamadi';
        _yukleniyor = false;
      });
    }
  }

  void _pusulaBaslat() {
    FlutterCompass.events?.listen((event) {
      if (!mounted) return;
      final aci = event.heading;
      if (aci == null) return;

      // Kıble açısını hesapla
      final kibleBearingAci = _kibleBearing(_kullaniciLat, _kullaniciLon, _kabeLat, _kabeLon);

      // Yeni hedef aci
      final yeniHedef = -(aci * math.pi / 180);

      _pusulaAnim = Tween<double>(
        begin: _pusulaAnim.value,
        end: yeniHedef,
      ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
      _animController.forward(from: 0);

      setState(() {
        _pusulaAci = aci;
        _kibleAci = kibleBearingAci - aci;
      });
    });
  }

  double _kibleBearing(double lat1, double lon1, double lat2, double lon2) {
    final dLon = _rad(lon2 - lon1);
    final lat1r = _rad(lat1);
    final lat2r = _rad(lat2);
    final y = math.sin(dLon) * math.cos(lat2r);
    final x = math.cos(lat1r) * math.sin(lat2r) -
        math.sin(lat1r) * math.cos(lat2r) * math.cos(dLon);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  double _rad(double d) => d * math.pi / 180;
  double _deg(double r) => r * 180 / math.pi;

  bool get _kibleYakinda {
    if (_kibleAci == null) return false;
    final norm = ((_kibleAci! % 360) + 360) % 360;
    return norm < 10 || norm > 350;
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final bgGrad = karanlik
        ? const [Color(0xFF0f0f1a), Color(0xFF0a2015)]
        : const [Color(0xFFf0f7f0), Color(0xFFe8f5ec)];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgGrad,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar row
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: karanlik ? Colors.white : const Color(0xFF1a5c38),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kible Pusulasi',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: karanlik ? Colors.white : const Color(0xFF1a5c38),
                            ),
                          ),
                          if (_konumAlindi)
                            Text(
                              '${_kullaniciLat.toStringAsFixed(4)}, ${_kullaniciLon.toStringAsFixed(4)}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _yukleniyor
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF1a5c38)),
                      )
                    : _hata != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_off, size: 64, color: Colors.grey),
                                const SizedBox(height: 12),
                                Text(_hata!, style: const TextStyle(color: Colors.grey)),
                                const SizedBox(height: 12),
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
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Pusula dairesi
                              AnimatedBuilder(
                                animation: _pusulaAnim,
                                builder: (_, __) {
                                  final kibleBearing = _kibleBearing(
                                    _kullaniciLat, _kullaniciLon, _kabeLat, _kabeLon,
                                  );
                                  final pusulaAci = _pusulaAci ?? 0;
                                  final kibleRotation = (kibleBearing - pusulaAci) * math.pi / 180;

                                  return SizedBox(
                                    width: 300,
                                    height: 300,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Arka plan dairesi
                                        Container(
                                          width: 280,
                                          height: 280,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: karanlik
                                                ? const Color(0xFF1C1C1E)
                                                : Colors.white,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.15),
                                                blurRadius: 20,
                                                spreadRadius: 2,
                                              ),
                                              BoxShadow(
                                                color: const Color(0xFF1a5c38).withOpacity(0.15),
                                                blurRadius: 40,
                                                spreadRadius: 5,
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Pusula yön işaretleri (dönen)
                                        Transform.rotate(
                                          angle: _pusulaAnim.value,
                                          child: SizedBox(
                                            width: 260,
                                            height: 260,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                // Derece çizgileri
                                                CustomPaint(
                                                  size: const Size(260, 260),
                                                  painter: _PusulaPainter(karanlik: karanlik),
                                                ),
                                                // K, S, D, B
                                                ..._buildYonler(karanlik),
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Kıble ibresi (ayrı döner)
                                        Transform.rotate(
                                          angle: kibleRotation,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 14,
                                                height: 100,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      _kibleYakinda
                                                          ? Colors.green
                                                          : const Color(0xFFc8a84b),
                                                      const Color(0xFF1a5c38),
                                                    ],
                                                  ),
                                                  borderRadius: const BorderRadius.vertical(
                                                    top: Radius.circular(7),
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: const Color(0xFFc8a84b).withOpacity(0.4),
                                                      blurRadius: 8,
                                                    ),
                                                  ],
                                                ),
                                                child: const Column(
                                                  children: [
                                                    SizedBox(height: 4),
                                                    Text('🕋', style: TextStyle(fontSize: 12)),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                width: 14,
                                                height: 60,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.withOpacity(0.3),
                                                  borderRadius: const BorderRadius.vertical(
                                                    bottom: Radius.circular(7),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Merkez nokta
                                        Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1a5c38),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 32),

                              // Kıble durumu
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                decoration: BoxDecoration(
                                  color: _kibleYakinda
                                      ? Colors.green.withOpacity(0.15)
                                      : const Color(0xFF1a5c38).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _kibleYakinda
                                        ? Colors.green.withOpacity(0.5)
                                        : const Color(0xFFc8a84b).withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _kibleYakinda ? 'Kible Istikameti' : 'Kible yonu bulundu',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: _kibleYakinda
                                            ? Colors.green
                                            : const Color(0xFFc8a84b),
                                      ),
                                    ),
                                    if (_pusulaAci != null)
                                      Text(
                                        'Kuzeyden ${_kibleBearing(_kullaniciLat, _kullaniciLon, _kabeLat, _kabeLon).toStringAsFixed(1)}° - Pusula: ${_pusulaAci!.toStringAsFixed(1)}°',
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                '🕋 Mekke, Suudi Arabistan',
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildYonler(bool karanlik) {
    final color = karanlik ? Colors.white70 : const Color(0xFF1a5c38);
    return [
      Positioned(
        top: 4,
        child: Text('K', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.red)),
      ),
      Positioned(
        bottom: 4,
        child: Text('G', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ),
      Positioned(
        left: 4,
        child: Text('B', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ),
      Positioned(
        right: 4,
        child: Text('D', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ),
    ];
  }
}

class _PusulaPainter extends CustomPainter {
  final bool karanlik;
  const _PusulaPainter({required this.karanlik});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    final paint = Paint()
      ..color = (karanlik ? Colors.white : const Color(0xFF1a5c38)).withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Outer circle
    canvas.drawCircle(center, radius, paint);

    // Tick marks
    for (int i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final isLarge = i % 9 == 0;
      final tickLen = isLarge ? 12.0 : 6.0;
      final outer = Offset(
        center.dx + radius * math.cos(angle - math.pi / 2),
        center.dy + radius * math.sin(angle - math.pi / 2),
      );
      final inner = Offset(
        center.dx + (radius - tickLen) * math.cos(angle - math.pi / 2),
        center.dy + (radius - tickLen) * math.sin(angle - math.pi / 2),
      );
      canvas.drawLine(
        outer,
        inner,
        Paint()
          ..color = (karanlik ? Colors.white : const Color(0xFF1a5c38))
              .withOpacity(isLarge ? 0.5 : 0.2)
          ..strokeWidth = isLarge ? 1.5 : 0.8,
      );
    }
  }

  @override
  bool shouldRepaint(_PusulaPainter old) => old.karanlik != karanlik;
}
