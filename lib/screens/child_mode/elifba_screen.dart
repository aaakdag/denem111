import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ElifbaScreen extends StatefulWidget {
  const ElifbaScreen({super.key});

  @override
  State<ElifbaScreen> createState() => _ElifbaScreenState();
}

class _ElifbaScreenState extends State<ElifbaScreen> {
  final FlutterTts _tts = FlutterTts();
  final Set<int> _tappedLetters = {};

  static const List<Map<String, String>> _letters = [
    {'arabic': 'ا', 'turkish': 'Elif'},
    {'arabic': 'ب', 'turkish': 'Be'},
    {'arabic': 'ت', 'turkish': 'Te'},
    {'arabic': 'ث', 'turkish': 'Se'},
    {'arabic': 'ج', 'turkish': 'Cim'},
    {'arabic': 'ح', 'turkish': 'Ha'},
    {'arabic': 'خ', 'turkish': 'Hı'},
    {'arabic': 'د', 'turkish': 'Dal'},
    {'arabic': 'ذ', 'turkish': 'Zel'},
    {'arabic': 'ر', 'turkish': 'Ra'},
    {'arabic': 'ز', 'turkish': 'Ze'},
    {'arabic': 'س', 'turkish': 'Sin'},
    {'arabic': 'ش', 'turkish': 'Şın'},
    {'arabic': 'ص', 'turkish': 'Sad'},
    {'arabic': 'ض', 'turkish': 'Dad'},
    {'arabic': 'ط', 'turkish': 'Tı'},
    {'arabic': 'ظ', 'turkish': 'Zı'},
    {'arabic': 'ع', 'turkish': 'Ayn'},
    {'arabic': 'غ', 'turkish': 'Gayn'},
    {'arabic': 'ف', 'turkish': 'Fe'},
    {'arabic': 'ق', 'turkish': 'Kaf'},
    {'arabic': 'ك', 'turkish': 'Kef'},
    {'arabic': 'ل', 'turkish': 'Lam'},
    {'arabic': 'م', 'turkish': 'Mim'},
    {'arabic': 'ن', 'turkish': 'Nun'},
    {'arabic': 'ه', 'turkish': 'He'},
    {'arabic': 'و', 'turkish': 'Vav'},
    {'arabic': 'ي', 'turkish': 'Ye'},
    {'arabic': 'ء', 'turkish': 'Hemze'},
  ];

  static const List<Color> _pastelColors = [
    Color(0xFFFFB3C6), // pink
    Color(0xFFD7B3FF), // purple
    Color(0xFFB3D9FF), // blue
    Color(0xFFB3FFD9), // green
    Color(0xFFFFFFB3), // yellow
    Color(0xFFFFD9B3), // orange
    Color(0xFFB3FFFF), // teal
    Color(0xFFFFB3B3), // coral
  ];

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('tr-TR');
    _tts.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _onLetterTapped(int index) async {
    final letterName = _letters[index]['turkish']!;
    await _tts.speak(letterName);

    setState(() {
      _tappedLetters.add(index);
    });

    if (_tappedLetters.length == _letters.length && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tebrikler! Tüm harfleri öğrendin! ⭐',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          backgroundColor: Color(0xFF9B59B6),
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9B59B6), Color(0xFF8E44AD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Elif-Ba Öğreniyorum 🌟',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F0FF), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Progress info
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '${_tappedLetters.length} / ${_letters.length} harf öğrenildi',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8E44AD),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: _tappedLetters.length / _letters.length,
              backgroundColor: const Color(0xFFE8D5F5),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF9B59B6)),
              minHeight: 6,
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Her harfe dokun, ismini öğren! 👆',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF8E44AD),
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            // Letters grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.95,
                ),
                itemCount: _letters.length,
                itemBuilder: (context, index) {
                  final letter = _letters[index];
                  final isTapped = _tappedLetters.contains(index);
                  final bgColor = _pastelColors[index % _pastelColors.length];

                  return GestureDetector(
                    onTap: () => _onLetterTapped(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isTapped ? bgColor.withOpacity(0.6) : bgColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: bgColor.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: isTapped
                            ? Border.all(color: Colors.green.shade400, width: 2.5)
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  letter['arabic']!,
                                  style: const TextStyle(
                                    fontSize: 40,
                                    fontFamily: 'Noto Naskh Arabic',
                                    color: Color(0xFF2C3E50),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  letter['turkish']!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF34495E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isTapped)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade500,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
