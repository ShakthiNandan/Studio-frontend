import '../remote/terminal_websocket.dart';

class TerminalRepository {
  final Map<int, TerminalWebSocket> _tabs = {};
  int _nextIndex = 0;

  int openTab() {
    final index = _nextIndex++;
    final ws = TerminalWebSocket();
    _tabs[index] = ws;
    ws.connect();
    return index;
  }

  void closeTab(int index) {
    if (_tabs.containsKey(index)) {
      _tabs[index]!.disconnect();
      _tabs.remove(index);
    }
  }

  TerminalWebSocket? getTab(int index) {
    return _tabs[index];
  }

  int get tabCount => _tabs.length;
}
