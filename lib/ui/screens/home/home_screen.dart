import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/studio_provider.dart';
import '../../widgets/status_badge.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studios = ref.watch(studioListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('⚡ StudioControl', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
            Text('Lightning AI Manager', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
      body: studios.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.computer, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No studios added yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: studios.length,
                itemBuilder: (context, index) {
                  final studio = studios[index];
                  return Consumer(builder: (context, ref, child) {
                    final statusAsync = ref.watch(studioStatusProvider(studio.name));
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => context.push('/studio/${studio.name}'),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(studio.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  statusAsync.when(
                                    data: (status) => StatusBadge(status: status.status),
                                    loading: () => const StatusBadge(status: 'Loading'),
                                    error: (_, __) => const StatusBadge(status: 'Error'),
                                  ),
                                  Text(
                                    statusAsync.valueOrNull?.machine ?? studio.machine,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (c) => Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 16, right: 16, top: 16),
              child: _AddStudioSheet(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Studio'),
        backgroundColor: const Color(0xFF7C3AED),
      ),
    );
  }
}

class _AddStudioSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AddStudioSheet> createState() => _AddStudioSheetState();
}

class _AddStudioSheetState extends ConsumerState<_AddStudioSheet> {
  final _controller = TextEditingController();
  
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add Studio', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Studio Name', hintText: 'e.g. my-awesome-studio'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_controller.text.trim().isNotEmpty) {
                ref.read(studioListProvider.notifier).addStudio(_controller.text.trim(), 'CPU');
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
            child: const Text('Add'),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
