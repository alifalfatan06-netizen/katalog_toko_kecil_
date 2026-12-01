import 'package:flutter/material.dart';

import '../models/product.dart';

/// StatelessWidget #2: deretan chip kategori + jumlah produk per kategori.
/// Menerima Map<String, List<Product>> (struktur data non-linear).
class CategoryBar extends StatelessWidget {
  const CategoryBar({
    super.key,
    required this.groups,
    required this.selected,
    required this.onSelected,
  });

  final Map<String, List<Product>> groups;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final total = groups.values.fold<int>(0, (sum, list) => sum + list.length);

    // Map nama kategori -> jumlah item (kategori "Semua" di depan).
    final labels = <String, int>{
      'Semua': total,
      for (final entry in groups.entries) entry.key: entry.value.length,
    };

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final entry in labels.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: ChoiceChip(
                  label: Text('${entry.key} (${entry.value})'),
                  selected: selected == entry.key,
                  onSelected: (_) => onSelected(entry.key),
                ),
              ),
            ),
        ],
      ),
    );
  }
}