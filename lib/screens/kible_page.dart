import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' as math;

class KiblePage extends StatefulWidget {
  const KiblePage({super.key});

  @override
  State<KiblePage> createState() => _KiblePageState();
}

class _KiblePageState extends State<KiblePage> {
  double? _pusulaDerece;
  double _kibleDerece = 157.4; // Ankara default - hemen gosterilir

  // Kabe koordinatlari
  static const double _kabeEnlem = 21.4225;
  static const double _kabeBoylem = 39.8262;

  @override
  void initState() {
    super.initState();
    _pusulaDinle(); // pusula hemen baslar
    _konumAlArkaplanda(); // GPS arka planda yukle
  }

  Future<void> _konumAlArkaplanda() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _kibleDerece = _kiblehesapla(pos.latitude, pos.longitude);
      });
    } catch (_) {
      // Ankara default kalir
    }
  }

  void _pusulaDinle() {
    FlutterCompass.events?.listen((event) {
      if (mounted) {
        setState(() => _pusulaDerece = event.heading);
      }
    });
  }

  double _kiblehesapla(double enlem, double boylem) {
    final phi1 = enlem * math.pi / 180;
    final phi2 = _kabeEnlem * math.pi / 180;
    final deltaLambda = (_kabeBoylem - boylem) * math.pi / 180;
    final y = math.sin(deltaLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
    final teta = math.atan2(y, x);
    return (teta * 180 / math.pi + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    double okAci = 0;
    bool hizali = false;

    if (_pusulaDerece != null) {
      okAci = (_kibleDerece - _pusulaDerece!) * math.pi / 180;
      final fark = ((_kibleDerece - _pusulaDerece!) % 360 + 360) % 360;
      hizali = fark < 5 || fark > 355;
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Kible Bulucu', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  color: const Color(0xFF0d3a22),
                  child: Column(
                    children: [
                      Text(
                        'Kible Yonu: ${_kibleDerece.toStringAsFixed(1)}°',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      if (_pusulaDerece != null)
                        Text('Pusula: ${_pusulaDerece!.toStringAsFixed(1)}°', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      if (hizali)
                        const Text('✅ Kible yonune bakiyorsunuz!', style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Dis halka
                        Container(
                          width: 280, height: 280,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: hizali ? Colors.green : const Color(0xFF1a5c38), width: 3),
                            color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
                          ),
                        ),
                        // Yonler
                        const Positioned(top: 80, child: Text('K', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a5c38), fontSize: 16))),
                        const Positioned(bottom: 80, child: Text('G', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16))),
                        const Positioned(left: 80, child: Text('B', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16))),
                        const Positioned(right: 80, child: Text('D', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16))),

                        // Kible oku
                        Transform.rotate(
                          angle: _pusulaDerece != null ? okAci : _kibleDerece * math.pi / 180,
                          child: CustomPaint(
                            painter: _OkPainter(hizali: hizali),
                            size: const Size(40, 200),
                          ),
                        ),

                        // Kabe ikonu
                        Container(
                          width: 56, height: 56,
                          decoration: BoxDecoration(
                            color: hizali ? Colors.green : const Color(0xFF1a5c38),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(child: Text('🕋', style: TextStyle(fontSize: 26))),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFfff8e7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFc8a84b).withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFFc8a84b)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Telefonu yatay tutun ve altin oku Kabe yonune dondurun.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF8a7040)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _OkPainter extends CustomPainter {
  final bool hizali;
  _OkPainter({required this.hizali});

  @override
  void paint(Canvas canvas, Size size) {
    final renk = hizali ? Colors.green : const Color(0xFFc8a84b);
    final boya = Paint()..color = renk..style = PaintingStyle.fill;
    final yol = Path();
    yol.moveTo(size.width / 2, 0);
    yol.lineTo(size.width / 2 - 12, size.height * 0.45);
    yol.lineTo(size.width / 2 + 12, size.height * 0.45);
    yol.close();
    canvas.drawPath(yol, boya);

    final boya2 = Paint()..color = Colors.grey.shade400..style = PaintingStyle.fill;
    final yol2 = Path();
    yol2.moveTo(size.width / 2, size.height);
    yol2.lineTo(size.width / 2 - 10, size.height * 0.55);
    yol2.lineTo(size.width / 2 + 10, size.height * 0.55);
    yol2.close();
    canvas.drawPath(yol2, boya2);
  }

  @override
  bool shouldRepaint(_OkPainter old) => old.hizali != hizali;
}
