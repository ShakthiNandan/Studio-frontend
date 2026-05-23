import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/terminal_repository.dart';

final terminalRepositoryProvider = Provider((ref) => TerminalRepository());

class TerminalTabState {
  final int index;
  final String label;
  final String outputBuffer;
  final String connectionState;
  final String? sessionId;

  TerminalTabState({
    required this.index,
    required this.label,
    this.outputBuffer = '',
    this.connectionState = 'connecting',
    this.sessionId,
  });

  TerminalTabState copyWith({
    String? outputBuffer,
    String? connectionState,
    String? sessionId,
  }) {
    return TerminalTabState(
      index: index,
      label: label,
      outputBuffer: outputBuffer ?? this.outputBuffer,
      connectionState: connectionState ?? this.connectionState,
      sessionId: sessionId ?? this.sessionId,
    );
  }
}

class TerminalTabsNotifier extends StateNotifier<List<TerminalTabState>> {
  final TerminalRepository repository;
  int _tabCounter = 1;

  TerminalTabsNotifier(this.repository) : super([]);

  int openTab() {
    if (state.length >= 5) return -1;
    
    final repoIndex = repository.openTab();
    final tabLabel = 'Terminal $_tabCounter';
    _tabCounter++;
    
    final newState = TerminalTabState(index: repoIndex, label: tabLabel);
    state = [...state, newState];
    
    final ws = repository.getTab(repoIndex);
    ws?.outputStream.listen((msg) {
      if (msg.type == 'connected') {
        _updateTab(repoIndex, connectionState: 'connected', sessionId: msg.sessionId);
      } else if (msg.type == 'output') {
        appendOutput(repoIndex, msg.data ?? '');
      } else if (msg.type == 'error') {
        _updateTab(repoIndex, connectionState: 'disconnected');
        appendOutput(repoIndex, '\n[Error: ${msg.data ?? 'Unknown error'}]\n');
      }
    });
    
    return repoIndex;
  }

  void _updateTab(int index, {String? connectionState, String? sessionId}) {
    state = state.map((t) {
      if (t.index == index) {
        return t.copyWith(connectionState: connectionState, sessionId: sessionId);
      }
      return t;
    }).toList();
  }

  void appendOutput(int index, String data) {
    state = state.map((t) {
      if (t.index == index) {
        return t.copyWith(outputBuffer: t.outputBuffer + data);
      }
      return t;
    }).toList();
  }

  void closeTab(int index) {
    repository.closeTab(index);
    state = state.where((t) => t.index != index).toList();
  }

  void sendInput(int index, String data) {
    final ws = repository.getTab(index);
    ws?.sendInput(data + '\n');
  }

  void sendSpecialKey(int index, String key) {
    final ws = repository.getTab(index);
    ws?.sendSpecialKey(key);
  }
  
  void disposeAll() {
    for (var tab in state) {
      repository.closeTab(tab.index);
    }
    state = [];
  }
}

final terminalTabsProvider = StateNotifierProvider<TerminalTabsNotifier, List<TerminalTabState>>((ref) {
  final repo = ref.watch(terminalRepositoryProvider);
  return TerminalTabsNotifier(repo);
});
