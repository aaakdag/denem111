import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import '../services/quran_api_service.dart';
import '../services/app_state.dart';
import '../services/audio_service.dart';

class SurahDetailPage extends StatefulWidget {
  final Map<String, dynamic> sure;
  final int? scrollToAyetNo;

  const SurahDetailPage({super.key, required this.sure, this.scrollToAyetNo});

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  List<Map<String, dynamic>> _ayetler = [];
  bool _yukleniyor = true;
  bool _hata = false;
  int? _oynatilan;
  bool _karaokeAcik = false;
  final AudioService _audio = AudioService();
  final ScrollController _scrollCtrl = ScrollController();
  final Map<int, GlobalKey> _ayetKeys = {};
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _ayetleriYukle();
    _audio.player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (!mounted) return;
        final currentIndex = _ayetler.indexWhere((a) => a['no'] == _oynatilan);
        if (currentIndex != -1 && currentIndex < _ayetler.length - 1) {
          final nextAyet = _ayetler[currentIndex + 1];
          final nextNo = nextAyet['no'] as int;
          setState(() => _oynatilan = nextNo);
          _audio.hafizAyarla(context.read<AppState>().seciliHafiz);
          _audio.ayetCal(widget.sure['no'], nextNo, nextAyet['globalNo'] as int? ?? nextNo);
          // Auto-scroll to next ayah
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final key = _ayetKeys[nextNo];
            if (key?.currentContext != null) {
              Scrollable.ensureVisible(
                key!.currentContext!,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                alignment: 0.1,
              );
            }
          });
        } else {
          setState(() => _oynatilan = null);
        }
      }
    });
    _scrollCtrl.addListener(_scrollTakip);
  }

  void _scrollTakip() {
    if (!_scrollCtrl.hasClients || _ayetler.isEmpty) return;
    const tahminiYukseklik = 150.0;
    final index = (_scrollCtrl.offset / tahminiYukseklik).floor();
    final ayetNo = (index + 1).clamp(1, _ayetler.length);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        context.read<AppState>().sonOkunaniKaydet(
              widget.sure['no'] as int,
              widget.sure['tr'] as String,
              ayetNo,
            );
      }
    });
  }

  Future<void> _ayetleriYukle() async {
    setState(() {
      _yukleniyor = true;
      _hata = false;
    });
    final dil = context.read<AppState>().dil;
    final data = await QuranApiService.sureTamGetir(widget.sure['no'], dil);
    if (!mounted) return;
    setState(() {
      if (data != null) {
        _ayetler = data;
      } else {
        _hata = true;
      }
      _yukleniyor = false;
    });
    // Scroll to target ayah after load
    final target = widget.scrollToAyetNo;
    if (target != null && target > 1 && _ayetler.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final key = _ayetKeys[target];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            alignment: 0.1,
          );
        }
      });
    }
  }

  Future<void> _ayetCal(int ayetNo) async {
    final hafiz = context.read<AppState>().seciliHafiz;
    if (_oynatilan == ayetNo) {
      await _audio.durdur();
      setState(() => _oynatilan = null);
      return;
    }
    final ayet = _ayetler.firstWhere((a) => a['no'] == ayetNo, orElse: () => {});
    final globalNo = ayet['globalNo'] as int? ?? 1;
    setState(() => _oynatilan = ayetNo);
    _audio.hafizAyarla(hafiz);
    await _audio.ayetCal(widget.sure['no'], ayetNo, globalNo);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _scrollCtrl.removeListener(_scrollTakip);
    _scrollCtrl.dispose();
    _audio.bitir();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<AppState>();
    final arabicSize = state.arabicFontSize;
    final mealSize = (arabicSize * 14.0 / 22.0).clamp(11.0, 20.0);
    final transSize = (arabicSize * 13.0 / 22.0).clamp(10.0, 18.0);

    return Scaffold(
      backgroundColor:
          karanlik ? const Color(0xFF0f0f1a) : const Color(0xFFfaf7f0),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.sure['tr'],
                style: const TextStyle(
                    color: Color(0xFFe8c96a),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            Text('${widget.sure['ayet']} ayet  -  ${widget.sure['yer']}',
                style:
                    const TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          // Font size -
          IconButton(
            onPressed: state.fontSizeAzalt,
            icon: const Icon(Icons.text_decrease,
                color: Color(0xFFe8c96a), size: 20),
            tooltip: 'Küçült',
          ),
          Text('${arabicSize.toInt()}',
              style: const TextStyle(
                  color: Color(0xFFe8c96a),
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
          // Font size +
          IconButton(
            onPressed: state.fontSizeArtir,
            icon: const Icon(Icons.text_increase,
                color: Color(0xFFe8c96a), size: 20),
            tooltip: 'Büyüt',
          ),
          // Hafız ile Oku toggle
          GestureDetector(
            onTap: () => setState(() => _karaokeAcik = !_karaokeAcik),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _karaokeAcik
                    ? const Color(0xFFc8a84b)
                    : Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.mic,
                      size: 14,
                      color:
                          _karaokeAcik ? Colors.black : Colors.white),
                  const SizedBox(width: 4),
                  Text('Hafız ile Oku',
                      style: TextStyle(
                          fontSize: 11,
                          color: _karaokeAcik ? Colors.black : Colors.white,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1a5c38)))
          : _hata
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off,
                          size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('Veri yuklenemedi',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                          onPressed: _ayetleriYukle,
                          child: const Text('Tekrar Dene')),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Besmele banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 20),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                            colors: [Color(0xFF1a5c38), Color(0xFF0d3a22)]),
                      ),
                      child: Column(
                        children: [
                          Text(widget.sure['ar'],
                              style: const TextStyle(
                                  color: Color(0xFFe8c96a),
                                  fontSize: 22,
                                  fontFamily: 'serif'),
                              textDirection: TextDirection.rtl),
                          if (widget.sure['no'] != 9) ...[
                            const SizedBox(height: 6),
                            const Text(
                                'بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيمِ',
                                style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                    fontFamily: 'serif'),
                                textDirection: TextDirection.rtl),
                          ],
                        ],
                      ),
                    ),
                    // Ayet listesi
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(12),
                        itemCount: _ayetler.length,
                        itemBuilder: (context, i) {
                          final ayet = _ayetler[i];
                          final no = ayet['no'] as int;
                          final oynat = _oynatilan == no;
                          final ayetKey =
                              '${widget.sure['no']}:$no';
                          _ayetKeys[no] ??= GlobalKey();

                          return KeyedSubtree(
                            key: _ayetKeys[no],
                            child: Consumer<AppState>(
                            builder: (_, st, __) {
                              final yerIminde =
                                  st.yerImindeMi(ayetKey);
                              return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: oynat
                                      ? const Color(0xFF1a5c38)
                                          .withOpacity(0.1)
                                      : (karanlik
                                          ? const Color(0xFF1a1a2e)
                                          : Colors.white),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: oynat
                                      ? Border.all(
                                          color: const Color(0xFF1a5c38),
                                          width: 1.5)
                                      : yerIminde
                                          ? Border.all(
                                              color: const Color(
                                                      0xFFc8a84b)
                                                  .withOpacity(0.6),
                                              width: 1.5)
                                          : null,
                                  boxShadow: [
                                    BoxShadow(
                                        color:
                                            Colors.black.withOpacity(0.04),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2))
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Sol kolon: numara + play + bookmark
                                          Column(
                                            children: [
                                              Container(
                                                width: 28,
                                                height: 28,
                                                decoration: BoxDecoration(
                                                    color: const Color(
                                                        0xFF1a5c38),
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(6)),
                                                child: Center(
                                                  child: Text('$no',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white,
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight
                                                                  .bold)),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              GestureDetector(
                                                onTap: () => _ayetCal(no),
                                                child: Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    color: oynat
                                                        ? const Color(
                                                            0xFF1a5c38)
                                                        : const Color(
                                                                0xFF1a5c38)
                                                            .withOpacity(
                                                                0.15),
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(6),
                                                  ),
                                                  child: Icon(
                                                    oynat
                                                        ? Icons.pause
                                                        : Icons.play_arrow,
                                                    size: 16,
                                                    color: oynat
                                                        ? Colors.white
                                                        : const Color(
                                                            0xFF1a5c38),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              // Bookmark butonu
                                              GestureDetector(
                                                onTap: () {
                                                  if (yerIminde) {
                                                    st.yerImiKaldir(
                                                        ayetKey);
                                                  } else {
                                                    st.yerImiEkle(ayetKey);
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            '${widget.sure['tr']} $no. ayet yer imlerine eklendi'),
                                                        duration:
                                                            const Duration(
                                                                seconds: 2),
                                                        backgroundColor:
                                                            const Color(
                                                                0xFF1a5c38),
                                                      ),
                                                    );
                                                  }
                                                },
                                                child: Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    color: yerIminde
                                                        ? const Color(
                                                                0xFFc8a84b)
                                                            .withOpacity(
                                                                0.2)
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(6),
                                                  ),
                                                  child: Icon(
                                                    yerIminde
                                                        ? Icons.bookmark
                                                        : Icons
                                                            .bookmark_border,
                                                    size: 16,
                                                    color: yerIminde
                                                        ? const Color(
                                                            0xFFc8a84b)
                                                        : Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 10),
                                          // Arapça metin
                                          Expanded(
                                            child: _karaokeAcik && oynat
                                                ? _KaraokeMetin(
                                                    text: ayet['ar'] ?? '',
                                                    fontSize: arabicSize)
                                                : Text(
                                                    ayet['ar'] ?? '',
                                                    style: TextStyle(
                                                      fontSize: arabicSize,
                                                      color: karanlik
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF1a2e1e),
                                                      fontFamily: 'serif',
                                                      height: 1.8,
                                                    ),
                                                    textDirection:
                                                        TextDirection.rtl,
                                                    textAlign:
                                                        TextAlign.right,
                                                  ),
                                          ),
                                        ],
                                      ),
                                      // Transliteration
                                      if (ayet['transliteration'] !=
                                          null) ...[
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            ayet['transliteration'],
                                            style: TextStyle(
                                              fontSize: transSize,
                                              color: karanlik
                                                  ? const Color(0xFFaaaaaa)
                                                  : const Color(0xFF1a5c38)
                                                      .withOpacity(0.75),
                                              fontStyle: FontStyle.italic,
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ],
                                      // Meal
                                      if (ayet['meal'] != null) ...[
                                        const Divider(
                                            height: 16,
                                            color: Color(0xFFe8e0d0)),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            ayet['meal'],
                                            style: TextStyle(
                                              fontSize: mealSize,
                                              color: karanlik
                                                  ? const Color(0xFFcccccc)
                                                  : const Color(0xFF444444),
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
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

class _KaraokeMetin extends StatefulWidget {
  final String text;
  final double fontSize;
  const _KaraokeMetin({required this.text, required this.fontSize});

  @override
  State<_KaraokeMetin> createState() => _KaraokeMetinState();
}

class _KaraokeMetinState extends State<_KaraokeMetin> {
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  double _progress = 0.0;
  Duration _duration = const Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    final audio = AudioService();
    _durSub = audio.sureStream.listen((dur) {
      if (dur != null && dur.inMilliseconds > 0) {
        setState(() => _duration = dur);
      }
    });
    _posSub = audio.pozisyonStream.listen((pos) {
      if (pos != null && _duration.inMilliseconds > 0) {
        setState(() {
          final adjusted = pos.inMilliseconds - 300;
          _progress = (adjusted / _duration.inMilliseconds).clamp(0.0, 1.0);
        });
      }
    });
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    super.dispose();
  }

  int _getAktifIndex(List<String> kelimeler, double progress) {
    final totalChars = kelimeler.fold(0, (sum, w) => sum + w.length);
    final targetChars = (progress * totalChars).floor();
    int cumulative = 0;
    for (int i = 0; i < kelimeler.length; i++) {
      cumulative += kelimeler[i].length;
      if (cumulative >= targetChars) return i;
    }
    return kelimeler.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final kelimeler = widget.text.split(' ');
    final aktifIndex = _getAktifIndex(kelimeler, _progress);
    return Wrap(
      alignment: WrapAlignment.end,
      textDirection: TextDirection.rtl,
      spacing: 4,
      runSpacing: 4,
      children: kelimeler.asMap().entries.map((e) {
        final aktif = e.key <= aktifIndex;
        return Text(
          e.value,
          style: TextStyle(
            fontSize: widget.fontSize,
            fontFamily: 'serif',
            height: 1.8,
            color: aktif ? Colors.white : const Color(0xFF1a2e1e).withOpacity(0.4),
            backgroundColor: aktif ? const Color(0xFF1a5c38) : Colors.transparent,
          ),
          textDirection: TextDirection.rtl,
        );
      }).toList(),
    );
  }
}
