import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/terminal_provider.dart';
import '../../widgets/terminal_tab_bar.dart';
import '../../widgets/terminal_view.dart';
import '../../../core/theme.dart';

class TerminalScreen extends ConsumerStatefulWidget {
  const TerminalScreen({super.key});

  @override
  ConsumerState<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends ConsumerState<TerminalScreen> {
  int? activeTabIndex;
  final _inputController = TextEditingController();
  final _inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabs = ref.read(terminalTabsProvider);
      if (tabs.isEmpty) {
        final index = ref.read(terminalTabsProvider.notifier).openTab();
        setState(() => activeTabIndex = index);
      } else {
        setState(() => activeTabIndex = tabs.first.index);
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ref.watch(terminalTabsProvider);
    final activeTab = tabs.where((t) => t.index == activeTabIndex).firstOrNull;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        title: Row(
          children: [
            const Text('Terminal', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFF7C3AED), borderRadius: BorderRadius.circular(12)),
              child: Text('${tabs.length}', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TerminalTabBar(
            tabs: tabs,
            activeIndex: activeTabIndex ?? -1,
            onTabSelected: (idx) => setState(() => activeTabIndex = idx),
            onAddTab: () {
              final idx = ref.read(terminalTabsProvider.notifier).openTab();
              if (idx != -1) setState(() => activeTabIndex = idx);
            },
            onCloseTab: (idx) {
              ref.read(terminalTabsProvider.notifier).closeTab(idx);
              final newTabs = ref.read(terminalTabsProvider);
              if (newTabs.isNotEmpty) {
                setState(() => activeTabIndex = newTabs.first.index);
              } else {
                setState(() => activeTabIndex = null);
              }
            },
          ),
        ),
      ),
      body: activeTab == null
          ? const Center(child: Text('No active terminal sessions', style: TextStyle(color: Colors.grey)))
          : Column(
              children: [
                Expanded(
                  child: TerminalView(
                    outputBuffer: activeTab.outputBuffer,
                    connectionState: activeTab.connectionState,
                  ),
                ),
                _buildSpecialKeysRow(),
                _buildInputRow(),
              ],
            ),
    );
  }

  Widget _buildSpecialKeysRow() {
    final keys = [
      {'label': 'Tab', 'val': 'tab'},
      {'label': 'Ctrl+C', 'val': 'ctrl_c'},
      {'label': 'Ctrl+D', 'val': 'ctrl_d'},
      {'label': 'Esc', 'val': 'esc'},
      {'label': '↑', 'val': 'up'},
      {'label': '↓', 'val': 'down'},
    ];

    return Container(
      color: const Color(0xFF1E1E1E),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: keys.map((k) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: OutlinedButton(
              onPressed: activeTabIndex != null 
                ? () => ref.read(terminalTabsProvider.notifier).sendSpecialKey(activeTabIndex!, k['val']!)
                : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                foregroundColor: Colors.white,
              ),
              child: Text(k['label']!, style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
            ),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildInputRow() {
    return Container(
      color: const Color(0xFF141414),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          const Text('\$', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _inputController,
              focusNode: _inputFocusNode,
              style: terminalTextStyle,
              decoration: const InputDecoration(
                hintText: 'Enter command...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                filled: false,
              ),
              onSubmitted: (val) {
                if (val.isNotEmpty && activeTabIndex != null) {
                  ref.read(terminalTabsProvider.notifier).sendInput(activeTabIndex!, val);
                  _inputController.clear();
                  _inputFocusNode.requestFocus();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Color(0xFF7C3AED)),
            onPressed: () {
              final val = _inputController.text;
              if (val.isNotEmpty && activeTabIndex != null) {
                ref.read(terminalTabsProvider.notifier).sendInput(activeTabIndex!, val);
                _inputController.clear();
              }
            },
          ),
        ],
      ),
    );
  }
}
