import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/format.dart';
import '../utils/product_utils.dart';
import '../widgets/quantity_selector.dart';

/// Screen 4: Keranjang.
/// Menerima Map<Product, int> (produk -> jumlah) lewat arguments.
/// Map yang sama dimodifikasi di sini, sehingga CatalogScreen ikut ter-update.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<Product, int> get _cart =>
      ModalRoute.of(context)!.settings.arguments as Map<Product, int>;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _askConfirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _confirmClear() async {
    final ok = await _askConfirm(
      title: 'Kosongkan keranjang?',
      message: 'Semua barang di keranjang akan dihapus.',
      confirmLabel: 'Kosongkan',
    );
    if (!ok || !mounted) return;
    setState(() => _cart.clear());
    _showMessage('Keranjang dikosongkan');
  }

  Future<void> _checkout() async {
    final cart = _cart;
    final ok = await _askConfirm(
      title: 'Konfirmasi pesanan',
      message:
          'Total ${formatRupiah(cartTotal(cart))} untuk ${cartCount(cart)} barang. Lanjutkan?',
      confirmLabel: 'Pesan',
    );
    if (!ok || !mounted) return;
    setState(() => cart.clear());
    _showMessage('Pesanan berhasil dibuat 🎉');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = _cart;
    final entries = cart.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang (${cartCount(cart)})'),
        actions: [
          if (cart.isNotEmpty)
            IconButton(
              tooltip: 'Kosongkan keranjang',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64),
                  SizedBox(height: 8),
                  Text('Keranjang masih kosong'),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: entries.length,
                        itemBuilder: (context, i) {
                          final product = entries[i].key;
                          final qty = entries[i].value;
                          return Card(
                            key: ValueKey(product.id),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Text(
                                    product.emoji,
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        // Interpolasi string.
                                        Text(
                                          '$qty x ${formatRupiah(product.price)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        Text(
                                          formatRupiah(product.price * qty),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  QuantitySelector(
                                    initial: qty,
                                    onChanged: (v) => setState(() => cart[product] = v),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus dari keranjang',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => setState(() => cart.remove(product)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Total'),
                                  Text(
                                    formatRupiah(cartTotal(cart)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: _checkout,
                              icon: const Icon(Icons.check),
                              label: const Text('Pesan'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}