import 'package:flutter/material.dart';

/// StatefulWidget #1: tombol favorit. Ikon berubah saat ditekan (setState).
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, this.initial = false, this.onChanged});

  final bool initial;
  final ValueChanged<bool>? onChanged;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _isFavorite = widget.initial;

  void _toggle() {
    setState(() => _isFavorite = !_isFavorite);
    widget.onChanged?.call(_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
      onPressed: _toggle,
      icon: Icon(
        _isFavorite ? Icons.favorite : Icons.favorite_border,
        color: _isFavorite ? Colors.red : null,
      ),
    );
  }
}