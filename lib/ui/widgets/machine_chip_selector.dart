import 'package:flutter/material.dart';

class MachineChipSelector extends StatelessWidget {
  final List<String> machines;
  final String selected;
  final ValueChanged<String> onSelected;

  const MachineChipSelector({
    super.key,
    required this.machines,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: machines.map((m) {
          final isSelected = m == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(m),
              selected: isSelected,
              onSelected: (val) {
                if (val) onSelected(m);
              },
              selectedColor: const Color(0xFF7C3AED),
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF7C3AED) : Colors.grey.shade800,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
