import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'package:flutter/services.dart';

class CommandExecutorCard extends StatefulWidget {
  final ValueChanged<String> onRun;
  final String? output;
  final bool isLoading;

  const CommandExecutorCard({
    super.key,
    required this.onRun,
    this.output,
    this.isLoading = false,
  });

  @override
  State<CommandExecutorCard> createState() => _CommandExecutorCardState();
}

class _CommandExecutorCardState extends State<CommandExecutorCard> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Run Command', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: terminalTextStyle,
                    decoration: const InputDecoration(
                      hintText: 'e.g. nvidia-smi',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: widget.isLoading ? null : () => widget.onRun(_controller.text),
                  icon: widget.isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.play_arrow),
                  label: const Text('Run'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.output != null)
              Container(
                height: 200,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: Colors.black,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      child: SelectableText(
                        widget.output!,
                        style: terminalTextStyle,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        icon: const Icon(Icons.copy, size: 16, color: Colors.white54),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: widget.output!));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
