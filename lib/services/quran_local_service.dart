import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';

class QuranLocalService {
  static final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
  ));
  static Map<String, List<Map<String, dynamic>>> _cache = {};

  // Fetch surah from memory cache, local file cache, or download
  static Future<List<Map<String, dynamic>>?> getSurah(int sureNo, String dil) async {
    final cacheKey = '${dil}_$sureNo';

    // Memory cache
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    // File cache
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/quran_cache/$cacheKey.json');
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString()) as List;
        final result = data.cast<Map<String, dynamic>>();
        _cache[cacheKey] = result;
        return result;
      }
    } catch (_) {}

    // Download and cache
    return await _fetchAndCache(sureNo, dil);
  }

  static Future<List<Map<String, dynamic>>?> _fetchAndCache(int sureNo, String dil) async {
    try {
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

      final results = await Future.wait([
        _dio.get('https://cdn.jsdelivr.net/npm/quran-json@3.1.2/dist/surah/$sureNo.json'),
        _dio.get('https://api.alquran.cloud/v1/surah/$sureNo/$edition'),
        _dio.get('https://api.alquran.cloud/v1/surah/$sureNo'),
      ]);

      if (results[0].statusCode != 200) return null;

      final arData = results[0].data;
      final verses = arData['verses'] as List;

      List? trAyetler;
      if (results[1].statusCode == 200) {
        trAyetler = results[1].data['data']['ayahs'] as List;
      }

      List? globAyetler;
      if (results[2].statusCode == 200) {
        globAyetler = results[2].data['data']['ayahs'] as List;
      }

      final result = List.generate(verses.length, (i) => {
        'no': verses[i]['id'] as int,
        'ar': verses[i]['text'] as String,
        'meal': trAyetler != null && i < trAyetler.length ? trAyetler[i]['text'] as String : '',
        'transliteration': verses[i]['transliteration'] ?? '',
        'globalNo': globAyetler != null && i < globAyetler.length
            ? globAyetler[i]['number'] as int
            : i + 1,
      });

      // Memory cache
      final cacheKey = '${dil}_$sureNo';
      _cache[cacheKey] = result;

      // File cache
      try {
        final dir = await getApplicationDocumentsDirectory();
        final cacheDir = Directory('${dir.path}/quran_cache');
        if (!await cacheDir.exists()) await cacheDir.create(recursive: true);
        final file = File('${cacheDir.path}/$cacheKey.json');
        await file.writeAsString(jsonEncode(result));
      } catch (_) {}

      return result;
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearCache() async {
    _cache.clear();
    try {
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${dir.path}/quran_cache');
      if (await cacheDir.exists()) await cacheDir.delete(recursive: true);
    } catch (_) {}
  }

  static Future<bool> isSurahCached(int sureNo, String dil) async {
    final cacheKey = '${dil}_$sureNo';
    if (_cache.containsKey(cacheKey)) return true;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/quran_cache/$cacheKey.json');
      return await file.exists();
    } catch (_) {
      return false;
    }
  }

  static Future<int> cachedSurahCount(String dil) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${dir.path}/quran_cache');
      if (!await cacheDir.exists()) return 0;
      int count = 0;
      await for (final entity in cacheDir.list()) {
        if (entity is File && entity.path.contains('${dil}_')) {
          count++;
        }
      }
      return count;
    } catch (_) {
      return 0;
    }
  }
}
