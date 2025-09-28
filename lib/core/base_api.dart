import 'package:dio/dio.dart';

class BaseApi {
  String defaultUri = 'base url';
  late final Dio dio;

  BaseApi() {
    var options = BaseOptions(baseUrl: defaultUri, headers: {
      'Accept': 'application/json',
    });

    dio = Dio(options);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic> query = const {},
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<Map<String, dynamic>>(
      () => dio.get(path, queryParameters: query),
      onSuccess: process,
    );
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic> query = const {},
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<List<dynamic>>(
      () => dio.get(path, queryParameters: query),
      onSuccess: (res) => res.data as List<dynamic>,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object body = const {},
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<Map<String, dynamic>>(
      () => dio.post(path, data: body),
      onSuccess: (res) {
        return process(res);
      },
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic> body = const {},
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<Map<String, dynamic>>(
      () => dio.patch(path, data: body),
      onSuccess: process,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic> body = const {},
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<Map<String, dynamic>>(
      () => dio.put(path, data: body),
      onSuccess: process,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic> headers = const {},
  }) async {
    dio.options.headers['Authorization'] = '${await getToken()}';
    return await safeRequest<Map<String, dynamic>>(
      () => dio.delete(path),
      onSuccess: process,
    );
  }

  Map<String, dynamic> process(Response response) {
    return Map<String, dynamic>.from(response.data as Map<String, dynamic>);
  }

  Future<T> safeRequest<T>(
    Future<Response> Function() request, {
    required T Function(Response response) onSuccess,
  }) async {
    try {
      final response = await request();
      return onSuccess(response);
    } on DioException catch (e) {
      if (e.response != null &&
          e.response?.data != null &&
          e.response?.data != '') {
        final errorData = e.response?.data;
        throw errorData is Map<String, dynamic>
            ? errorData['message'] ?? 'Request failed'
            : 'Unexpected error format';
      } else {
        throw e.message ?? 'Network error';
      }
    } catch (e) {
      throw 'Unexpected error: $e';
    }
  }

  Future<String?> getToken() async {
    return 'Token';
  }
}
