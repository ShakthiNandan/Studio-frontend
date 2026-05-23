import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/constants.dart';
import '../models/terminal_message.dart';

class TerminalWebSocket {
  WebSocketChannel? _channel;
  String? sessionId;
  final _outputController = StreamController<TerminalMessage>.broadcast();
  bool _isConnecting = false;

  Stream<TerminalMessage> get outputStream => _outputController.stream;

  Future<void> connect() async {
    if (_isConnecting) return;
    _isConnecting = true;
    try {
      final uri = Uri.parse('$wsUrl/terminal/connect?token=$apiToken');
      _channel = WebSocketChannel.connect(uri);
      
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            final termMsg = TerminalMessage.fromJson(data);
            if (termMsg.type == 'connected' && termMsg.sessionId != null) {
              sessionId = termMsg.sessionId;
            }
            _outputController.add(termMsg);
          } catch (e) {
            print('WS parse error: $e');
          }
        },
        onError: (error) {
          _outputController.add(TerminalMessage(type: 'error', data: error.toString()));
          _isConnecting = false;
        },
        onDone: () {
          _outputController.add(TerminalMessage(type: 'error', data: 'Disconnected'));
          _isConnecting = false;
        },
      );
    } catch (e) {
      _outputController.add(TerminalMessage(type: 'error', data: e.toString()));
      _isConnecting = false;
    }
  }

  void sendInput(String data) {
    if (_channel != null && sessionId != null) {
      _channel!.sink.add(jsonEncode({"type": "input", "data": data}));
    }
  }

  void sendSpecialKey(String key) {
    String data;
    switch (key) {
      case 'ctrl_c': data = '\u0003'; break;
      case 'ctrl_d': data = '\u0004'; break;
      case 'tab': data = '\t'; break;
      case 'esc': data = '\u001b'; break;
      case 'up': data = '\u001b[A'; break;
      case 'down': data = '\u001b[B'; break;
      default: return;
    }
    sendInput(data);
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    sessionId = null;
    _isConnecting = false;
  }
}
