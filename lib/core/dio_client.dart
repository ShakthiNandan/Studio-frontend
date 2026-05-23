import 'package:dio/dio.dart';
import 'constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer $apiToken';
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          final errorMessage = _handleError(e);
          final newError = DioException(
            requestOptions: e.requestOptions,
            error: errorMessage,
            type: e.type,
            response: e.response,
          );
          return handler.next(newError);
        },
      ),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
  }

  String _handleError(DioException error) {
    if (error.response != null && error.response?.data != null) {
      if (error.response?.data is Map) {
         return error.response?.data['detail'] ?? error.response?.data['message'] ?? 'Unknown error occurred';
      }
      return error.response?.data.toString() ?? 'Unknown error occurred';
    }
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout';
      case DioExceptionType.sendTimeout:
        return 'Send timeout';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout';
      case DioExceptionType.badResponse:
        return 'Bad response: ${error.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Request cancelled';
      default:
        return 'Network error';
    }
  }
}
