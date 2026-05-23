import 'package:flutter/material.dart';
import '../../providers/terminal_provider.dart';

class TerminalTabBar extends StatelessWidget {
  final List<TerminalTabState> tabs;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onAddTab;
  final ValueChanged<int> onCloseTab;

  const TerminalTabBar({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onAddTab,
    required this.onCloseTab,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141414),
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: tabs.map((tab) {
                  final isActive = tab.index == activeIndex;
                  return GestureDetector(
                    onTap: () => onTabSelected(tab.index),
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Close Tab?'),
                          content: Text('Are you sure you want to close ${tab.label}?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(c);
                                onCloseTab(tab.index);
                              }, 
                              child: const Text('Close', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFF2C2C2C) : Colors.transparent,
                        border: Border(
                          bottom: BorderSide(
                            color: isActive ? const Color(0xFF7C3AED) : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            tab.label,
                            style: TextStyle(
                              color: isActive ? Colors.white : Colors.white54,
                              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          if (tab.connectionState == 'connecting')
                            const Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: tabs.length < 5 ? onAddTab : null,
            tooltip: 'Add Terminal',
          ),
        ],
      ),
    );
  }
}
