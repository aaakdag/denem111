import 'package:dio/dio.dart';
import 'quran_local_service.dart';

class QuranApiService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ));

  // alquran.cloud API - ucretsiz, acik lisans
  static const String _baseUrl = 'https://api.alquran.cloud/v1';

  // Ayet ses URL - cdn.islamic.network (ucretsiz, global ayet numarasi kullanir)
  static String ayetSesUrl(String hafiz, int globalNo) {
    return 'https://cdn.islamic.network/quran/audio/128/$hafiz/$globalNo.mp3';
  }

  // Sure Arapca metni getir
  static Future<List<Map<String, dynamic>>?> sureGetir(int sureNo) async {
    try {
      final resp = await _dio.get('$_baseUrl/surah/$sureNo');
      if (resp.statusCode == 200) {
        final ayetler = resp.data['data']['ayahs'] as List;
        return ayetler.map<Map<String, dynamic>>((a) => {
          'no': a['numberInSurah'],
          'ar': a['text'],
          'globalNo': a['number'],
        }).toList();
      }
    } catch (_) {}
    return null;
  }

  // Sure Turkce meali getir (Diyanet isleri)
  static Future<List<Map<String, dynamic>>?> sureMealiGetir(
      int sureNo, String dil) async {
    String edition;
    switch (dil) {
      case 'en':
        edition = 'en.sahih';
        break;
      case 'de':
        edition = 'de.aburida';
        break;
      case 'fr':
        edition = 'fr.hamidullah';
        break;
      default:
        edition = 'tr.diyanet';
    }

    try {
      final resp = await _dio.get('$_baseUrl/surah/$sureNo/$edition');
      if (resp.statusCode == 200) {
        final ayetler = resp.data['data']['ayahs'] as List;
        return ayetler.map<Map<String, dynamic>>((a) => {
          'no': a['numberInSurah'],
          'meal': a['text'],
        }).toList();
      }
    } catch (_) {}
    return null;
  }

  // Sure hem Arapca hem meal birlikte getir
  static Future<List<Map<String, dynamic>>?> sureTamGetir(
      int sureNo, String dil) async {
    // Try local cache first (QuranLocalService)
    try {
      final cached = await QuranLocalService.getSurah(sureNo, dil);
      if (cached != null) return cached;
    } catch (_) {}

    // Fallback to direct API
    try {
      String edition;
      switch (dil) {
        case 'en': edition = 'en.sahih'; break;
        case 'de': edition = 'de.aburida'; break;
        case 'fr': edition = 'fr.hamidullah'; break;
        default: edition = 'tr.diyanet';
      }

      final results = await Future.wait([
        _dio.get('$_baseUrl/surah/$sureNo'),
        _dio.get('$_baseUrl/surah/$sureNo/$edition'),
        _dio.get('$_baseUrl/surah/$sureNo/en.transliteration'),
      ]);

      if (results[0].statusCode == 200 && results[1].statusCode == 200) {
        final arAyetler = results[0].data['data']['ayahs'] as List;
        final trAyetler = results[1].data['data']['ayahs'] as List;
        List? transAyetler;
        if (results[2].statusCode == 200) {
          transAyetler = results[2].data['data']['ayahs'] as List;
        }

        return List.generate(arAyetler.length, (i) => {
          'no': arAyetler[i]['numberInSurah'],
          'ar': arAyetler[i]['text'],
          'meal': trAyetler[i]['text'],
          'transliteration': transAyetler != null ? transAyetler[i]['text'] : null,
          'globalNo': arAyetler[i]['number'],
        });
      }
    } catch (_) {}
    return null;
  }
}
