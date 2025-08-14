import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class VideoCacheService {
  static Future<String> downloadToAppDir({
    required String url,
    String? preferredFileName,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final fileName =
        preferredFileName ??
        Uri.parse(
          url,
        ).pathSegments.last.replaceAll(RegExp(r'[^a-zA-Z0-9\.\-_]'), '_');
    final savePath = '${docs.path}/$fileName';

    final f = File(savePath);
    if (await f.exists() && await f.length() > 0) {
      onProgress?.call(1, 1); // consider as complete
      return savePath;
    }

    final dio = Dio();
    await dio.download(
      url,
      savePath,
      cancelToken: cancelToken,
      onReceiveProgress: onProgress,
      options: Options(
        followRedirects: true,
        responseType: ResponseType.bytes,
        validateStatus: (code) => code != null && code >= 200 && code < 400,
      ),
    );
    return savePath;
  }
}
