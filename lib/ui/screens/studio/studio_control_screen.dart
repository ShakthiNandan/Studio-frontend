import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/studio_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/machine_chip_selector.dart';
import '../../widgets/command_executor_card.dart';

class StudioControlScreen extends ConsumerStatefulWidget {
  final String studioName;
  const StudioControlScreen({super.key, required this.studioName});

  @override
  ConsumerState<StudioControlScreen> createState() => _StudioControlScreenState();
}

class _StudioControlScreenState extends ConsumerState<StudioControlScreen> {
  String selectedMachine = 'CPU';
  final machines = ['CPU', 'T4', 'L4', 'A10G', 'A100_80G'];

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(studioStatusProvider(widget.studioName));
    final controlState = ref.watch(studioControlProvider(widget.studioName));
    final controlNotifier = ref.read(studioControlProvider(widget.studioName).notifier);

    ref.listen(studioControlProvider(widget.studioName), (prev, next) {
      if (prev?.error != next.error && next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.error!), backgroundColor: Colors.red));
      }
    });

    final isRunning = statusAsync.valueOrNull?.status == 'running';
    final isStopped = statusAsync.valueOrNull?.status == 'stopped';
    
    final currentMachine = statusAsync.valueOrNull?.machine ?? selectedMachine;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.studioName),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: statusAsync.when(
                data: (s) => StatusBadge(status: s.status),
                loading: () => const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                error: (_, __) => const StatusBadge(status: 'Error'),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 0,
              color: const Color(0xFF1E1E1E),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Machine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    MachineChipSelector(
                      machines: machines,
                      selected: selectedMachine,
                      onSelected: (m) => setState(() => selectedMachine = m),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isRunning || controlState.isLoading ? null : () => controlNotifier.startStudio(selectedMachine),
                    icon: controlState.isLoading ? const SizedBox.shrink() : const Icon(Icons.play_arrow),
                    label: const Text('Start'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isStopped || controlState.isLoading ? null : () => controlNotifier.stopStudio(),
                    icon: controlState.isLoading ? const SizedBox.shrink() : const Icon(Icons.stop),
                    label: const Text('Stop'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isStopped || controlState.isLoading ? null : () => controlNotifier.switchMachine(selectedMachine),
                    icon: controlState.isLoading ? const SizedBox.shrink() : const Icon(Icons.swap_horiz),
                    label: const Text('Switch'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7C3AED),
                      side: BorderSide(color: isStopped ? Colors.grey : const Color(0xFF7C3AED)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CommandExecutorCard(
              onRun: (cmd) => controlNotifier.execCommand(cmd),
              output: controlState.commandOutput,
              isLoading: controlState.isLoading,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/terminal'),
                icon: const Icon(Icons.terminal),
                label: const Text('Open Terminal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
