import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio_service.dart';

class AppState extends ChangeNotifier {
  bool _karanlikTema = false;
  String _dil = 'tr';
  String _seciliHafiz = 'Yasser_Ad-Dossari_128kbps';
  int _streak = 0;
  DateTime? _sonOkuma;
  List<String> _yerImleri = []; // format: "sureNo:ayetNo"

  // Font size
  double _arabicFontSize = 22.0;

  // Son okunan
  int _sonOkunanSureNo = 0;
  String _sonOkunanSureIsim = '';
  int _sonOkunanAyetNo = 1;

  // Şehir adı (reverse geocode'dan)
  String sehirAdi = 'Konum alınıyor...';

  // Okunuş tipi
  String _okunusTipi = 'turkce';
  String get okunusTipi => _okunusTipi;

  void okunusTipiDegistir(String tip) {
    _okunusTipi = tip;
    SharedPreferences.getInstance().then((p) => p.setString('okunusTipi', tip));
    notifyListeners();
  }

  void sehirAdiGuncelle(String ad) {
    sehirAdi = ad;
    notifyListeners();
  }

  // Ezan bildirimleri
  Map<String, bool> _ezanBildirimler = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };

  bool get karanlikTema => _karanlikTema;
  String get dil => _dil;
  String get seciliHafiz => _seciliHafiz;
  int get streak => _streak;
  List<String> get yerImleri => _yerImleri;
  double get arabicFontSize => _arabicFontSize;
  int get sonOkunanSureNo => _sonOkunanSureNo;
  String get sonOkunanSureIsim => _sonOkunanSureIsim;
  int get sonOkunanAyetNo => _sonOkunanAyetNo;
  Map<String, bool> get ezanBildirimler => Map.unmodifiable(_ezanBildirimler);

  AppState() {
    _yukle();
  }

  Future<void> _yukle() async {
    final prefs = await SharedPreferences.getInstance();
    _karanlikTema = prefs.getBool('karanlikTema') ?? false;
    _dil = prefs.getString('dil') ?? 'tr';
    _seciliHafiz = prefs.getString('hafiz') ?? 'Yasser_Ad-Dossari_128kbps';
    AudioService().hafizAyarla(_seciliHafiz);
    _streak = prefs.getInt('streak') ?? 0;
    _yerImleri = prefs.getStringList('yerImleri') ?? [];
    _arabicFontSize = (prefs.getDouble('arabicFontSize') ?? 22.0).clamp(16.0, 32.0);
    _sonOkunanSureNo = prefs.getInt('sonOkunanSureNo') ?? 0;
    _sonOkunanSureIsim = prefs.getString('sonOkunanSureIsim') ?? '';
    _sonOkunanAyetNo = prefs.getInt('sonOkunanAyetNo') ?? 1;
    _ezanBildirimler = {
      'fajr': prefs.getBool('ezan_fajr') ?? true,
      'dhuhr': prefs.getBool('ezan_dhuhr') ?? true,
      'asr': prefs.getBool('ezan_asr') ?? true,
      'maghrib': prefs.getBool('ezan_maghrib') ?? true,
      'isha': prefs.getBool('ezan_isha') ?? true,
    };
    final sonOkumaStr = prefs.getString('sonOkuma');
    if (sonOkumaStr != null) {
      _sonOkuma = DateTime.tryParse(sonOkumaStr);
    }
    _okunusTipi = prefs.getString('okunusTipi') ?? 'turkce';
    notifyListeners();
  }

  Future<void> temaDegistir() async {
    _karanlikTema = !_karanlikTema;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('karanlikTema', _karanlikTema);
    notifyListeners();
  }

  Future<void> dilDegistir(String yeniDil) async {
    _dil = yeniDil;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dil', yeniDil);
    notifyListeners();
  }

  Future<void> hafizDegistir(String hafiz) async {
    _seciliHafiz = hafiz;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('hafiz', hafiz);
    final audio = AudioService();
    audio.hafizAyarla(hafiz);
    await audio.bitir();
    notifyListeners();
  }

  Future<void> fontSizeArtir() async {
    if (_arabicFontSize >= 40.0) return;
    _arabicFontSize = (_arabicFontSize + 1.0).clamp(16.0, 40.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('arabicFontSize', _arabicFontSize);
    notifyListeners();
  }

  Future<void> fontSizeAzalt() async {
    if (_arabicFontSize <= 16.0) return;
    _arabicFontSize = (_arabicFontSize - 1.0).clamp(16.0, 40.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('arabicFontSize', _arabicFontSize);
    notifyListeners();
  }

  Future<void> sonOkunaniKaydet(int sureNo, String sureIsim, int ayetNo) async {
    if (_sonOkunanSureNo == sureNo && _sonOkunanAyetNo == ayetNo) return;
    _sonOkunanSureNo = sureNo;
    _sonOkunanSureIsim = sureIsim;
    _sonOkunanAyetNo = ayetNo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sonOkunanSureNo', sureNo);
    await prefs.setString('sonOkunanSureIsim', sureIsim);
    await prefs.setInt('sonOkunanAyetNo', ayetNo);
    notifyListeners();
  }

  Future<void> okumayiKaydet() async {
    final bugun = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    if (_sonOkuma != null) {
      final fark = bugun.difference(_sonOkuma!).inDays;
      if (fark == 1) {
        _streak++;
      } else if (fark > 1) {
        _streak = 1;
      }
    } else {
      _streak = 1;
    }
    _sonOkuma = bugun;
    await prefs.setInt('streak', _streak);
    await prefs.setString('sonOkuma', bugun.toIso8601String());
    notifyListeners();
  }

  // Bookmark key = "sureNo:ayetNo"
  Future<void> yerImiEkle(String anahtar) async {
    if (!_yerImleri.contains(anahtar)) {
      _yerImleri.add(anahtar);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('yerImleri', _yerImleri);
      notifyListeners();
    }
  }

  Future<void> yerImiKaldir(String anahtar) async {
    _yerImleri.remove(anahtar);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('yerImleri', _yerImleri);
    notifyListeners();
  }

  bool yerImindeMi(String anahtar) => _yerImleri.contains(anahtar);

  bool suredeYerImiVarMi(int sureNo) =>
      _yerImleri.any((k) => k.startsWith('$sureNo:'));

  int? sureIlkYerImiAyeti(int sureNo) {
    final keys = _yerImleri.where((k) => k.startsWith('$sureNo:')).toList();
    if (keys.isEmpty) return null;
    keys.sort();
    final parts = keys.first.split(':');
    if (parts.length == 2) return int.tryParse(parts[1]);
    return null;
  }

  Future<void> ezanBildirimDegistir(String prayer, bool enabled) async {
    _ezanBildirimler[prayer] = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ezan_$prayer', enabled);
    notifyListeners();
  }
}
