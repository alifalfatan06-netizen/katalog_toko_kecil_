import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/format.dart';
import 'favorite_button.dart';

/// StatelessWidget #1: kartu produk.
/// isGrid = false -> tampilan baris (layar sempit, ListView)
/// isGrid = true  -> tampilan kartu vertikal (layar lebar, GridView)
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    this.onLongPress,
    this.isGrid = false,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final VoidCallback? onLongPress;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          // Ekspresi kondisional (ternary) memilih tata letak.
          child: isGrid ? _buildGrid(theme) : _buildRow(theme),
        ),
      ),
    );
  }

  Widget _buildRow(ThemeData theme) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(product.emoji, style: const TextStyle(fontSize: 28)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              Text(product.category, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                formatRupiah(product.price),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const FavoriteButton(),
        IconButton(
          tooltip: 'Tambah ke keranjang',
          icon: const Icon(Icons.add_shopping_cart),
          onPressed: onAddToCart,
        ),
      ],
    );
  }

  Widget _buildGrid(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(product.emoji, style: const TextStyle(fontSize: 48)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        Text(product.category, style: theme.textTheme.bodySmall),
        Text(
          formatRupiah(product.price),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const FavoriteButton(),
            IconButton(
              tooltip: 'Tambah ke keranjang',
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: onAddToCart,
            ),
          ],
        ),
      ],
    );
  }
}