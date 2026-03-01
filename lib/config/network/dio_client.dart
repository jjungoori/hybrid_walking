// ...existing code...
import 'package:dio/dio.dart';

typedef TokenGetter = Future<String?> Function();

class DioClient {
  final Dio _dio;
  final TokenGetter? tokenGetter;

  DioClient({required String baseUrl, this.tokenGetter})
      : _dio = Dio(BaseOptions(baseUrl: baseUrl, contentType: 'application/json')) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (tokenGetter != null) {
            final token = await tokenGetter!();
            if (token != null) options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  Future<dynamic> post(String path, {dynamic data}) async {
    final r = await _dio.post(path, data: data);
    return r.data;
  }
}

