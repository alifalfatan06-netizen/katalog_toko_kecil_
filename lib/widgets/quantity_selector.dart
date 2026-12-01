import 'package:flutter/material.dart';

/// StatefulWidget #2: pemilih jumlah (- 1 +).
/// Dipakai ulang di DetailScreen dan CartScreen.
class QuantitySelector extends StatefulWidget {
  const QuantitySelector({
    super.key,
    required this.onChanged,
    this.initial = 1,
    this.min = 1,
    this.max = 99,
  });

  final int initial;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<QuantitySelector> {
  late int _value = widget.initial;

  void _change(int delta) {
    final next = _value + delta;
    // Ekspresi logika: tolak jika di luar batas min/max.
    if (next < widget.min || next > widget.max) return;
    setState(() => _value = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: _value > widget.min ? () => _change(-1) : null,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$_value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: _value < widget.max ? () => _change(1) : null,
        ),
      ],
    );
  }
}