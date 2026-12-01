import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/format.dart';
import '../widgets/favorite_button.dart';
import '../widgets/quantity_selector.dart';

/// Screen 3: Detail produk.
/// - Menerima Product lewat arguments.
/// - Mengembalikan jumlah beli lewat Navigator.pop(context, qty).
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    final theme = Theme.of(context);
    final total = product.price * _qty;

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              // Bisa di-scroll agar tidak overflow di landscape.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Container(
                              height: 180,
                              width: double.infinity,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                product.emoji,
                                style: const TextStyle(fontSize: 80),
                              ),
                            ),
                            const Positioned(
                              top: 4,
                              right: 4,
                              child: FavoriteButton(),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  product.category,
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(product.name, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              formatRupiah(product.price),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Ekspresi kondisional: label harga.
                            Chip(
                              label: Text(
                                product.price >= 50000
                                    ? 'Harga premium'
                                    : 'Harga terjangkau',
                              ),
                            ),
                            // `if` di dalam list widget.
                            if (product.price >= 100000) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.star, color: Colors.amber),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(product.description, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            const Text('Jumlah'),
                            const Spacer(),
                            QuantitySelector(
                              initial: _qty,
                              onChanged: (value) => setState(() => _qty = value),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  // Kembalikan jumlah beli ke screen sebelumnya.
                  onPressed: () => Navigator.pop(context, _qty),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text('Tambah $_qty ke Keranjang • ${formatRupiah(total)}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}