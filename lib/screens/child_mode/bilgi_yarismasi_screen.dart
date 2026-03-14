import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/child_quiz_data.dart';

class BilgiYarismasiScreen extends StatefulWidget {
  const BilgiYarismasiScreen({super.key});

  @override
  State<BilgiYarismasiScreen> createState() => _BilgiYarismasiScreenState();
}

class _BilgiYarismasiScreenState extends State<BilgiYarismasiScreen> {
  final FlutterTts _tts = FlutterTts();

  // Game state
  bool _gameStarted = false;
  bool _gameOver = false;
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _answered = false;
  int? _selectedIndex;
  int _highScore = 0;

  // Track which questions were correct/wrong for the star row
  final List<bool?> _results = List.filled(20, null); // null=unanswered, true=correct, false=wrong

  static const int _totalQuestions = 20;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('tr-TR');
    _tts.setSpeechRate(0.5);
    _loadHighScore();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _highScore = prefs.getInt('quiz_high_score') ?? 0;
    });
  }

  Future<void> _saveHighScore(int score) async {
    if (score > _highScore) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('quiz_high_score', score);
      setState(() => _highScore = score);
    }
  }

  void _startGame() {
    final allQuestions = List<Map<String, dynamic>>.from(ChildQuizData.questions);
    allQuestions.shuffle(Random());
    final selected = allQuestions.take(_totalQuestions).toList();

    setState(() {
      _questions = selected;
      _currentIndex = 0;
      _score = 0;
      _answered = false;
      _selectedIndex = null;
      _gameStarted = true;
      _gameOver = false;
      for (int i = 0; i < _totalQuestions; i++) {
        _results[i] = null;
      }
    });
  }

  int _getCorrectIndex(Map<String, dynamic> question) {
    // Support both 'correct' and 'correctIndex' keys
    if (question.containsKey('correctIndex')) {
      return question['correctIndex'] as int;
    }
    return question['correct'] as int;
  }

  Future<void> _selectAnswer(int index) async {
    if (_answered) return;

    final correctIndex = _getCorrectIndex(_questions[_currentIndex]);
    final isCorrect = index == correctIndex;

    setState(() {
      _answered = true;
      _selectedIndex = index;
      _results[_currentIndex] = isCorrect;
      if (isCorrect) _score++;
    });

    if (isCorrect) {
      await _tts.speak('Aferin');
    } else {
      await _tts.speak('Üzülme');
    }
  }

  void _nextQuestion() {
    if (_currentIndex < _totalQuestions - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedIndex = null;
      });
    } else {
      // Game over
      _saveHighScore(_score);
      setState(() {
        _gameOver = true;
      });
    }
  }

  String _getResultMessage() {
    final percent = (_score / _totalQuestions * 100).round();
    if (percent <= 30) {
      return 'Daha çok çalışalım! Sen yapabilirsin! 💪';
    } else if (percent <= 60) {
      return 'İyi gidiyorsun! Biraz daha çalış! 🌙';
    } else if (percent <= 80) {
      return 'Çok güzel! MaşaAllah! 🌟';
    } else {
      return 'MaşaAllah! Sen bir Kuran yıldızısın! ⭐🌟✨';
    }
  }

  Color _getResultColor() {
    final percent = (_score / _totalQuestions * 100).round();
    if (percent <= 30) return const Color(0xFFE74C3C);
    if (percent <= 60) return const Color(0xFFF39C12);
    if (percent <= 80) return const Color(0xFF3498DB);
    return const Color(0xFF1ABC9C);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Bilgi Yarışması 🌟',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _tts.stop();
            Navigator.of(context).pop();
          },
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0F8FF), Color(0xFFFFF8E7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _gameOver
            ? _buildResultsScreen()
            : _gameStarted
                ? _buildQuizScreen()
                : _buildStartScreen(),
      ),
    );
  }

  // ─── START SCREEN ──────────────────────────────────────────────────────────
  Widget _buildStartScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🌟', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            const Text(
              'Bismillah ile başlayalım!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '20 soruluk İslam bilgisi yarışması',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF7F8C8D),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_highScore > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFD700).withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Text(
                      'En Yüksek Puan: $_highScore / $_totalQuestions',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB8860B),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 36),
            GestureDetector(
              onTap: _startGame,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3498DB).withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'BAŞLA! 🚀',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── QUIZ SCREEN ───────────────────────────────────────────────────────────
  Widget _buildQuizScreen() {
    final question = _questions[_currentIndex];
    final options = question['options'] as List<dynamic>;
    final correctIndex = _getCorrectIndex(question);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _totalQuestions,
                    backgroundColor: const Color(0xFFD6EAF8),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF3498DB)),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${_currentIndex + 1}/$_totalQuestions',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2980B9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Star row (20 stars tracking progress)
          SizedBox(
            height: 22,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _totalQuestions,
              itemBuilder: (context, i) {
                final result = _results[i];
                Color starColor;
                IconData starIcon;
                if (result == null) {
                  starColor = Colors.grey.shade300;
                  starIcon = Icons.star_border;
                } else if (result == true) {
                  starColor = const Color(0xFFFFD700);
                  starIcon = Icons.star;
                } else {
                  starColor = const Color(0xFFE74C3C);
                  starIcon = Icons.star;
                }
                return Icon(starIcon, color: starColor, size: 18);
              },
            ),
          ),
          const SizedBox(height: 16),

          // Score display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('⭐', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 4),
              Text(
                '$_score Nur Yıldızı',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB8860B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Question card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3498DB).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              question['question'] as String,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),

          // Options
          ...options.asMap().entries.map((entry) {
            final i = entry.key;
            final option = entry.value as String;
            Color bgColor = Colors.white;
            Color borderColor = Colors.grey.shade200;
            Color textColor = const Color(0xFF2C3E50);
            Widget? trailingIcon;

            if (_answered) {
              if (i == correctIndex) {
                bgColor = const Color(0xFFD5F5E3);
                borderColor = const Color(0xFF27AE60);
                textColor = const Color(0xFF1E8449);
                trailingIcon = const Icon(Icons.check_circle,
                    color: Color(0xFF27AE60), size: 22);
              } else if (i == _selectedIndex && i != correctIndex) {
                bgColor = const Color(0xFFFDEDEC);
                borderColor = const Color(0xFFE74C3C);
                textColor = const Color(0xFFC0392B);
                trailingIcon = const Icon(Icons.cancel,
                    color: Color(0xFFE74C3C), size: 22);
              } else {
                bgColor = Colors.grey.shade100;
                textColor = Colors.grey.shade500;
              }
            }

            return GestureDetector(
              onTap: _answered ? null : () => _selectAnswer(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: _answered
                            ? (i == correctIndex
                                ? const Color(0xFF27AE60).withOpacity(0.15)
                                : (i == _selectedIndex
                                    ? const Color(0xFFE74C3C).withOpacity(0.15)
                                    : Colors.grey.shade200))
                            : const Color(0xFF3498DB).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          String.fromCharCode(65 + i), // A, B, C, D
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: _answered
                                ? (i == correctIndex
                                    ? const Color(0xFF27AE60)
                                    : (i == _selectedIndex
                                        ? const Color(0xFFE74C3C)
                                        : Colors.grey.shade400))
                                : const Color(0xFF3498DB),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                    if (trailingIcon != null) trailingIcon,
                  ],
                ),
              ),
            );
          }),

          // Feedback text
          if (_answered)
            AnimatedOpacity(
              opacity: _answered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text(
                    _results[_currentIndex] == true
                        ? 'Aferin! ✨'
                        : 'Üzülme, öğrendik! 💪',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _results[_currentIndex] == true
                          ? const Color(0xFF27AE60)
                          : const Color(0xFFE74C3C),
                    ),
                  ),
                ),
              ),
            ),

          // Next button
          if (_answered)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3498DB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    _currentIndex < _totalQuestions - 1
                        ? 'Sonraki Soru ➡️'
                        : 'Sonuçlara Git 🏆',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── RESULTS SCREEN ────────────────────────────────────────────────────────
  Widget _buildResultsScreen() {
    final message = _getResultMessage();
    final color = _getResultColor();
    final isNewHighScore = _score > _highScore || _score == _highScore;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Result emoji
            Text(
              _score >= (_totalQuestions * 0.8)
                  ? '🏆'
                  : _score >= (_totalQuestions * 0.6)
                      ? '🌟'
                      : _score >= (_totalQuestions * 0.3)
                          ? '🌙'
                          : '💪',
              style: const TextStyle(fontSize: 72),
            ),
            const SizedBox(height: 16),

            // Result message
            Text(
              message,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Score display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.3), width: 2),
              ),
              child: Column(
                children: [
                  Text(
                    '$_score',
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    'Nur Yıldızı ⭐ kazandın!',
                    style: TextStyle(
                      fontSize: 16,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$_score / $_totalQuestions doğru',
                    style: TextStyle(
                      fontSize: 13,
                      color: color.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // High score
            if (isNewHighScore && _score > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFFFD700).withOpacity(0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🏆', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        'En Yüksek Puan: $_highScore',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB8860B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Stars summary row
            const SizedBox(height: 8),
            SizedBox(
              height: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_totalQuestions, (i) {
                  final result = _results[i];
                  Color starColor;
                  IconData starIcon;
                  if (result == true) {
                    starColor = const Color(0xFFFFD700);
                    starIcon = Icons.star;
                  } else if (result == false) {
                    starColor = const Color(0xFFE74C3C);
                    starIcon = Icons.star;
                  } else {
                    starColor = Colors.grey.shade300;
                    starIcon = Icons.star_border;
                  }
                  return Icon(starIcon, color: starColor, size: 20);
                }),
              ),
            ),

            const SizedBox(height: 28),

            // Play again button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3498DB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                  shadowColor:
                      const Color(0xFF3498DB).withOpacity(0.4),
                ),
                child: const Text(
                  'Tekrar Oyna 🔄',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Ana Menüye Dön',
                style: TextStyle(
                  color: Color(0xFF7F8C8D),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
