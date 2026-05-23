import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/studio_info.dart';
import '../data/models/studio_status.dart';
import '../data/repositories/studio_repository.dart';

final studioRepositoryProvider = Provider((ref) => StudioRepository());

class StudioListNotifier extends StateNotifier<List<StudioInfo>> {
  StudioListNotifier() : super([]);

  void addStudio(String name, String machine) {
    if (!state.any((s) => s.name == name)) {
      state = [...state, StudioInfo(name: name, status: 'unknown', machine: machine)];
    }
  }
}

final studioListProvider = StateNotifierProvider<StudioListNotifier, List<StudioInfo>>((ref) {
  return StudioListNotifier();
});

final studioStatusProvider = StreamProvider.family<StudioStatus, String>((ref, name) async* {
  final repo = ref.watch(studioRepositoryProvider);
  while (true) {
    final result = await repo.getStatus(name);
    if (result.isSuccess && result.data != null) {
      yield result.data!;
    }
    await Future.delayed(const Duration(seconds: 5));
  }
});

class StudioControlState {
  final StudioStatus? status;
  final bool isLoading;
  final String? error;
  final String? commandOutput;

  StudioControlState({
    this.status,
    this.isLoading = false,
    this.error,
    this.commandOutput,
  });

  StudioControlState copyWith({
    StudioStatus? status,
    bool? isLoading,
    String? error,
    String? commandOutput,
  }) {
    return StudioControlState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      commandOutput: commandOutput ?? this.commandOutput,
    );
  }
}

class StudioControlNotifier extends StateNotifier<StudioControlState> {
  final StudioRepository repository;
  final String name;

  StudioControlNotifier(this.repository, this.name) : super(StudioControlState());

  Future<void> startStudio(String machine) async {
    state = state.copyWith(isLoading: true, error: null);
    final res = await repository.startStudio(name, machine);
    state = state.copyWith(isLoading: false, error: res.error);
  }

  Future<void> stopStudio() async {
    state = state.copyWith(isLoading: true, error: null);
    final res = await repository.stopStudio(name);
    state = state.copyWith(isLoading: false, error: res.error);
  }

  Future<void> switchMachine(String machine) async {
    state = state.copyWith(isLoading: true, error: null);
    final res = await repository.switchMachine(name, machine);
    state = state.copyWith(isLoading: false, error: res.error);
  }

  Future<void> execCommand(String command) async {
    state = state.copyWith(isLoading: true, error: null, commandOutput: null);
    final res = await repository.execCommand(name, command);
    state = state.copyWith(isLoading: false, error: res.error, commandOutput: res.data);
  }
}

final studioControlProvider = StateNotifierProvider.family<StudioControlNotifier, StudioControlState, String>((ref, name) {
  final repo = ref.watch(studioRepositoryProvider);
  return StudioControlNotifier(repo, name);
});
