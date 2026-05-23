import '../remote/studio_api.dart';
import '../models/studio_status.dart';

class Result<T> {
  final T? data;
  final String? error;
  Result.success(this.data) : error = null;
  Result.error(this.error) : data = null;
  bool get isSuccess => error == null;
}

class StudioRepository {
  final StudioApi _api = StudioApi();
  final Map<String, StudioStatus> _statusCache = {};

  Future<Result<void>> startStudio(String name, String machine) async {
    try {
      await _api.startStudio(name, machine);
      return Result.success(null);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<Result<void>> stopStudio(String name) async {
    try {
      await _api.stopStudio(name);
      return Result.success(null);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<Result<StudioStatus>> getStatus(String name) async {
    try {
      final status = await _api.getStatus(name);
      _statusCache[name] = status;
      return Result.success(status);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<Result<void>> switchMachine(String name, String machine) async {
    try {
      await _api.switchMachine(name, machine);
      return Result.success(null);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<Result<String>> execCommand(String name, String command) async {
    try {
      final output = await _api.execCommand(name, command);
      return Result.success(output);
    } catch (e) {
      return Result.error(e.toString());
    }
  }
}
