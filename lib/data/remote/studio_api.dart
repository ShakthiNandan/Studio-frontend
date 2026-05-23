import 'package:dio/dio.dart';
import '../../core/dio_client.dart';
import '../models/studio_status.dart';

class AppException implements Exception {
  final String message;
  AppException(this.message);
  @override
  String toString() => message;
}

class StudioApi {
  final Dio _dio = DioClient().dio;

  Future<void> startStudio(String name, String machine) async {
    try {
      await _dio.post('/studio/start', data: {'studio_name': name, 'machine': machine});
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }

  Future<void> stopStudio(String name) async {
    try {
      await _dio.post('/studio/stop', data: {'studio_name': name});
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }

  Future<StudioStatus> getStatus(String name) async {
    try {
      final response = await _dio.get('/studio/status/$name');
      return StudioStatus.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }

  Future<void> switchMachine(String name, String machine) async {
    try {
      await _dio.post('/studio/switch', data: {'studio_name': name, 'machine': machine});
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }

  Future<String> execCommand(String name, String command) async {
    try {
      final response = await _dio.post('/studio/exec', data: {'studio_name': name, 'command': command});
      return response.data['output'] ?? '';
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }

  Future<List<String>> getMachines() async {
    try {
      final response = await _dio.get('/studio/machines');
      return List<String>.from(response.data['machines'] ?? []);
    } on DioException catch (e) {
      throw AppException(e.error.toString());
    }
  }
}
