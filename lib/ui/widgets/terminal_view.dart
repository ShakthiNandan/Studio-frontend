import 'package:flutter/material.dart';
import '../../core/theme.dart';

class TerminalView extends StatefulWidget {
  final String outputBuffer;
  final String connectionState;

  const TerminalView({
    super.key,
    required this.outputBuffer,
    required this.connectionState,
  });

  @override
  State<TerminalView> createState() => _TerminalViewState();
}

class _TerminalViewState extends State<TerminalView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(TerminalView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.outputBuffer != oldWidget.outputBuffer) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.connectionState == 'connecting') {
      return const Center(
        child: Text('Connecting to SSH...', style: TextStyle(color: Colors.grey)),
      );
    }
    
    return Container(
      color: Colors.black,
      width: double.infinity,
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.all(8.0),
        children: [
          SelectableText(
            widget.outputBuffer,
            style: terminalTextStyle,
          ),
        ],
      ),
    );
  }
}
