import 'package:flutter/material.dart';
import '../../models/bike.dart';

/// 「記録」と「ふりかえり」で、表示するバイクを選ぶ。null は全バイク
class BikeFilter extends StatelessWidget {
  final List<Bike> bikes;
  final String? selectedBikeId;
  final ValueChanged<String?> onChanged;

  const BikeFilter({
    super.key,
    required this.bikes,
    required this.selectedBikeId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.motorcycle, size: 20),
          const SizedBox(width: 8),
          DropdownButton<String?>(
            value: selectedBikeId,
            underline: const SizedBox(),
            items: [
              const DropdownMenuItem(value: null, child: Text('すべてのバイク')),
              for (final b in bikes)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
