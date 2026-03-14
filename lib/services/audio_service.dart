import 'package:just_audio/just_audio.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _oynatiliyor = false;
  int? _aktifSure;
  int? _aktifAyet;
  String _hafiz = 'Yasser_Ad-Dossari_128kbps';

  bool get oynatiliyor => _oynatiliyor;
  int? get aktifSure => _aktifSure;
  int? get aktifAyet => _aktifAyet;
  AudioPlayer get player => _player;

  Stream<PlayerState> get durumStream => _player.playerStateStream;
  Stream<Duration?> get pozisyonStream => _player.positionStream;
  Stream<Duration?> get sureStream => _player.durationStream;

  void hafizAyarla(String hafiz) {
    _hafiz = hafiz;
  }

  static String _sesUrl(String hafiz, int sureNo, int ayetNo) {
    final sureStr = sureNo.toString().padLeft(3, '0');
    final ayetStr = ayetNo.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$hafiz/$sureStr$ayetStr.mp3';
  }

  Future<void> ayetCal(int sureNo, int ayetNo, int globalNo) async {
    try {
      final url = _sesUrl(_hafiz, sureNo, ayetNo);
      _aktifSure = sureNo;
      _aktifAyet = ayetNo;
      await _player.setUrl(url);
      await _player.play();
      _oynatiliyor = true;
    } catch (e) {
      _oynatiliyor = false;
    }
  }

  Future<void> durdur() async {
    await _player.pause();
    _oynatiliyor = false;
  }

  Future<void> devamEt() async {
    await _player.play();
    _oynatiliyor = true;
  }

  Future<void> bitir() async {
    await _player.stop();
    _oynatiliyor = false;
    _aktifSure = null;
    _aktifAyet = null;
  }

  void dispose() {
    _player.dispose();
  }
}
