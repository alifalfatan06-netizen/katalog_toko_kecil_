import 'package:flutter/material.dart';

import '../data/dummy_products.dart';
import '../models/product.dart';
import '../utils/product_utils.dart';
import '../utils/routes.dart';
import '../widgets/category_bar.dart';
import '../widgets/product_card.dart';

/// Screen 2: Katalog produk.
/// - Data linear    : List<Product> _products (ListView.builder / GridView.builder)
/// - Data non-linear: Map<String, List<Product>> (kategori) dan
///                    Map<Product, int> _cart (isi keranjang)
/// - Adaptive       : LayoutBuilder (list < 600 px, grid >= 600 px)
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final List<Product> _products = List.of(dummyProducts);
  final Map<Product, int> _cart = <Product, int>{};
  final TextEditingController _searchController = TextEditingController();
  String _category = 'Semua';
  String _sort = sortOptions.first;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------- Keranjang ----------

  void _addToCart(Product product, int qty) {
    setState(() => _cart[product] = (_cart[product] ?? 0) + qty);

    // SnackBar #1 (dengan aksi BATAL).
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} x$qty masuk keranjang'),
          action: SnackBarAction(
            label: 'BATAL',
            onPressed: () {
              setState(() {
                final left = (_cart[product] ?? 0) - qty;
                if (left <= 0) {
                  _cart.remove(product);
                } else {
                  _cart[product] = left;
                }
              });
            },
          ),
        ),
      );
  }

  // ---------- Navigasi ----------

  /// Kirim Product ke DetailScreen lewat arguments,
  /// lalu terima jumlah beli lewat Navigator.pop(context, qty).
  Future<void> _openDetail(Product product) async {
    final qty = await Navigator.pushNamed<int>(
      context,
      AppRoutes.detail,
      arguments: product,
    );
    if (!mounted) return;
    if (qty != null) _addToCart(product, qty);
  }

  /// Kirim Map keranjang ke CartScreen. Map yang sama diubah di sana,
  /// jadi setelah kembali kita cukup memanggil setState.
  Future<void> _openCart() async {
    await Navigator.pushNamed(context, AppRoutes.cart, arguments: _cart);
    if (!mounted) return;
    setState(() {});
  }

  /// Terima Product baru dari form lewat Navigator.pop(context, product).
  Future<void> _openAddProduct() async {
    final categories = groupByCategory(_products).keys.toList();
    final newProduct = await Navigator.pushNamed<Product>(
      context,
      AppRoutes.addProduct,
      arguments: categories,
    );
    if (!mounted || newProduct == null) return;

    setState(() => _products.add(newProduct));
    // SnackBar #2 (tanpa aksi): produk baru ditambahkan.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('"${newProduct.name}" ditambahkan ke katalog')),
      );
  }

  // ---------- Alert ----------

  Future<void> _confirmDelete(Product product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"${product.name}" akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final index = _products.indexOf(product);
    final qtyInCart = _cart[product];
    setState(() {
      _products.removeAt(index);
      _cart.remove(product);
    });

    // SnackBar #3 (dengan aksi BATAL): item kembali ke posisi semula.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${product.name}" dihapus'),
          action: SnackBarAction(
            label: 'BATAL',
            onPressed: () {
              setState(() {
                _products.insert(index, product);
                if (qtyInCart != null) _cart[product] = qtyInCart;
              });
            },
          ),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Anda akan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  /// BottomSheet untuk memilih urutan list.
  Future<void> _showSortSheet() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        // SingleChildScrollView mencegah overflow di mode landscape.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Urutkan produk',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              for (final option in sortOptions)
                ListTile(
                  title: Text(option),
                  trailing: option == _sort ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(ctx, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) setState(() => _sort = selected);
  }

  // ---------- UI ----------

  Widget _buildCard(Product product, {required bool isGrid}) {
    return ProductCard(
      key: ValueKey(product.id),
      product: product,
      isGrid: isGrid,
      onTap: () => _openDetail(product),
      onAddToCart: () => _addToCart(product, 1),
      onLongPress: () => _confirmDelete(product),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Data yang dikirim dari LoginScreen (username).
    final username = ModalRoute.of(context)?.settings.arguments as String? ?? 'Tamu';

    final groups = groupByCategory(_products);
    // Jika kategori terpilih sudah habis (semua produknya dihapus), kembali ke "Semua".
    final activeCategory =
        (_category == 'Semua' || groups.containsKey(_category)) ? _category : 'Semua';
    final items = filterAndSort(
      _products,
      query: _searchController.text,
      category: activeCategory,
      sort: _sort,
    );
    final cartQty = cartCount(_cart);

    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, $username 👋'),
        actions: [
          IconButton(
            tooltip: 'Urutkan ($_sort)',
            icon: const Icon(Icons.sort),
            onPressed: _showSortSheet,
          ),
          IconButton(
            tooltip: 'Keranjang',
            icon: Badge(
              label: Text('$cartQty'),
              isLabelVisible: cartQty > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: _openCart,
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddProduct,
        icon: const Icon(Icons.add),
        label: const Text('Produk'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}), // saring list langsung saat mengetik
              decoration: InputDecoration(
                hintText: 'Cari produk…',
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          CategoryBar(
            groups: groups,
            selected: activeCategory,
            onSelected: (c) => setState(() => _category = c),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${items.length} produk • urutan $_sort • tekan lama untuk menghapus',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (items.isEmpty) {
                  return const Center(child: Text('Produk tidak ditemukan'));
                }

                final width = constraints.maxWidth;

                // Layar sempit: list satu kolom.
                if (width < 600) {
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 88),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _buildCard(items[i], isGrid: false),
                  );
                }

                // Layar lebar: grid 2 kolom (>= 600 px) atau 3 kolom (>= 900 px).
                final columns = width >= 900 ? 3 : 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: 240,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _buildCard(items[i], isGrid: true),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}