import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class DownloadService {
  static final DownloadService _instance = DownloadService._internal();
  factory DownloadService() => _instance;
  DownloadService._internal();

  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(minutes: 5),
  ));
  final Map<String, bool> _downloading = {};

  static const _baseUrl = 'https://cdn.islamic.network/quran/audio-surah/128';

  // Check if surah audio exists locally
  Future<String?> getSurahAudioPath(String hafizId, int surahNo) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/audio/$hafizId/$surahNo.mp3';
      if (await File(path).exists()) return path;
    } catch (_) {}
    return null;
  }

  // Download all 114 surahs for a hafiz
  Future<void> downloadHafiz(
    String hafizId,
    void Function(double progress, int current, int total) onProgress, {
    void Function()? onComplete,
    void Function(String error)? onError,
  }) async {
    if (_downloading[hafizId] == true) return;
    _downloading[hafizId] = true;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final hafizDir = Directory('${dir.path}/audio/$hafizId');
      if (!await hafizDir.exists()) await hafizDir.create(recursive: true);

      for (int i = 1; i <= 114; i++) {
        if (_downloading[hafizId] != true) break; // cancelled
        final filePath = '${hafizDir.path}/$i.mp3';
        if (await File(filePath).exists()) {
          onProgress(i / 114, i, 114);
          continue;
        }
        try {
          await _dio.download(
            '$_baseUrl/$hafizId/$i.mp3',
            filePath,
            onReceiveProgress: (received, total) {},
          );
        } catch (e) {
          // Skip failed surah, continue
        }
        onProgress(i / 114, i, 114);
      }
      onComplete?.call();
    } catch (e) {
      onError?.call(e.toString());
    } finally {
      _downloading.remove(hafizId);
    }
  }

  void cancelDownload(String hafizId) {
    _downloading.remove(hafizId);
  }

  Future<bool> isHafizDownloaded(String hafizId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final hafizDir = Directory('${dir.path}/audio/$hafizId');
      if (!await hafizDir.exists()) return false;
      int count = 0;
      await for (final f in hafizDir.list()) {
        if (f is File && f.path.endsWith('.mp3')) count++;
      }
      return count >= 114;
    } catch (_) {
      return false;
    }
  }

  Future<int> getDownloadedSurahCount(String hafizId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final hafizDir = Directory('${dir.path}/audio/$hafizId');
      if (!await hafizDir.exists()) return 0;
      int count = 0;
      await for (final f in hafizDir.list()) {
        if (f is File && f.path.endsWith('.mp3')) count++;
      }
      return count;
    } catch (_) {
      return 0;
    }
  }

  Future<void> deleteHafiz(String hafizId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final hafizDir = Directory('${dir.path}/audio/$hafizId');
      if (await hafizDir.exists()) await hafizDir.delete(recursive: true);
    } catch (_) {}
  }

  Future<List<String>> getDownloadedHafizList() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${dir.path}/audio');
      if (!await audioDir.exists()) return [];
      final result = <String>[];
      await for (final entity in audioDir.list()) {
        if (entity is Directory) {
          result.add(entity.path.split(Platform.pathSeparator).last);
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }
}
