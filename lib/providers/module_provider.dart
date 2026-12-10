// lib/providers/module_provider.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:video1/db/module_db_helper.dart';
import 'package:video1/models/module_offline_model.dart';
import 'package:video1/services/video_cache_service.dart';

/// ====== YOUR API CONFIG ======
const String kBaseUrl = 'http://68.183.228.74';
const String kBearerToken =
    '97|pTsBm37twByloJuQD2MXvwCDdWNuEqwXM73dLQEK79144191';
String _offlineEndpoint(int moduleId) => '/api/modules/$moduleId/offline';

/// =============================

class ModuleProvider extends ChangeNotifier {
  final _db = ModuleDBHelper();

  final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: kBaseUrl,
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 30),
            headers: const {
              'Accept': 'application/json',
              // 'X-Localization': set per-call so you can change language at runtime
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              // Always attach the auth header
              options.headers['Authorization'] = 'Bearer $kBearerToken';
              return handler.next(options);
            },
          ),
        );

  bool loading = false;
  List<ModuleOfflineModel> modules = [];

  /// Per-lesson download progress (0..1). Key: "$moduleId-$lessonId"
  final Map<String, double> _progress = {};

  /// Whether a lesson is actively downloading
  final Set<String> _downloading = {};

  String _key(int moduleId, int lessonId) => '$moduleId-$lessonId';

  double progressFor(int moduleId, int lessonId) =>
      _progress[_key(moduleId, lessonId)] ?? 0.0;

  bool isDownloading(int moduleId, int lessonId) =>
      _downloading.contains(_key(moduleId, lessonId));

  bool isDownloaded(int moduleId, int lessonId) {
    final lesson = _findLesson(moduleId, lessonId);
    return (lesson?.localVideoPath ?? '').isNotEmpty;
  }

  Future<void> loadFromDB() async {
    loading = true;
    notifyListeners();
    try {
      modules = await _db.getModules();
    } catch (e) {
      // Offline storage may be unavailable (e.g. in widget tests where
      // platform channels are not registered). Keep the list empty
      // instead of failing the whole screen.
      if (kDebugMode) debugPrint('loadFromDB error: $e');
      modules = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// ===== FETCH FROM YOUR REAL API (offline endpoint) =====
  ///
  /// Uses your provided request shape:
  /// GET http://68.183.228.74/api/modules/{id}/offline
  /// Headers: `Accept`, `X-Localization`, `Authorization: Bearer <token>`
  ///
  /// If backend returns { "data": {...} } it's handled.
  /// If it returns the module object directly, it's also handled.
  Future<void> fetchFromAPI(
    int moduleId, {
    String locale = 'en', // or 'mm' etc.
  }) async {
    loading = true;
    notifyListeners();
    try {
      final res = await _dio.request(
        _offlineEndpoint(moduleId),
        options: Options(
          method: 'GET',
          headers: {
            // Accept already in base headers; override or add locale here
            'X-Localization': locale,
          },
        ),
      );

      if (res.statusCode == 200) {
        dynamic raw = res.data;
        if (raw is Map && raw['data'] != null) raw = raw['data'];
        if (raw is! Map<String, dynamic>) {
          throw StateError(
            'Unexpected module payload type: ${raw.runtimeType}',
          );
        }

        final module = ModuleOfflineModel.fromJson(raw);

        // Upsert into DB and refresh memory
        await _db.insertModule(module);
        modules = await _db.getModules();
      } else {
        throw StateError('HTTP ${res.statusCode}: ${res.statusMessage}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('fetchFromAPI error: $e');
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteModule(int id) async {
    await _db.deleteModule(id);
    await loadFromDB();
  }

  LessonOfflineModel? _findLesson(int moduleId, int lessonId) {
    final mIndex = modules.indexWhere((m) => m.id == moduleId);
    if (mIndex < 0) return null;
    final lIndex = modules[mIndex].lessons.indexWhere((l) => l.id == lessonId);
    if (lIndex < 0) return null;
    return modules[mIndex].lessons[lIndex];
  }

  /// Download one lesson's video with live progress and persist local path.
  Future<void> downloadLessonVideo({
    required int moduleId,
    required int lessonId,
  }) async {
    final mIndex = modules.indexWhere((m) => m.id == moduleId);
    if (mIndex < 0) return;
    final module = modules[mIndex];

    final lIndex = module.lessons.indexWhere((l) => l.id == lessonId);
    if (lIndex < 0) return;
    final lesson = module.lessons[lIndex];
    if (lesson.videoUrl.isEmpty) return;

    final k = _key(moduleId, lessonId);
    _downloading.add(k);
    _progress[k] = 0.0;
    notifyListeners();

    try {
      final localPath = await VideoCacheService.downloadToAppDir(
        url: lesson.videoUrl,
        preferredFileName: 'module_${module.id}_lesson_${lesson.id}.mp4',
        onProgress: (received, total) {
          if (total <= 0) return;
          _progress[k] = received / total;
          notifyListeners();
        },
      );

      // Update lesson with local path
      module.lessons[lIndex] = LessonOfflineModel(
        id: lesson.id,
        titleEn: lesson.titleEn,
        titleMm: lesson.titleMm,
        descriptionEn: lesson.descriptionEn,
        descriptionMm: lesson.descriptionMm,
        thumbnail: lesson.thumbnail,
        videoUrl: lesson.videoUrl,
        localVideoPath: localPath,
      );

      // Persist
      await _db.updateModule(module);

      // Replace in memory
      modules[mIndex] = module;
      _progress[k] = 1.0;
    } catch (e) {
      _progress[k] = 0.0;
      rethrow;
    } finally {
      _downloading.remove(k);
      notifyListeners();
    }
  }

  /// Local file for playing (returns null if not downloaded)
  Future<File?> getPlayableFile(int moduleId, int lessonId) async {
    final l = _findLesson(moduleId, lessonId);
    if (l == null) return null;
    if ((l.localVideoPath ?? '').isEmpty) return null;
    final f = File(l.localVideoPath!);
    return await f.exists() ? f : null;
  }

  /// Optional: change token/locale at runtime
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void setLocale(String locale) {
    _dio.options.headers['X-Localization'] = locale;
  }
}
