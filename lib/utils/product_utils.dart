import '../models/product.dart';

/// Pilihan urutan yang tampil di BottomSheet.
const List<String> sortOptions = ['A–Z', 'Z–A', 'Termurah', 'Termahal'];

/// STRUKTUR DATA NON-LINEAR:
/// Mengelompokkan List<Product> menjadi Map<kategori, List<Product>>.
Map<String, List<Product>> groupByCategory(List<Product> products) {
  final result = <String, List<Product>>{};
  for (final product in products) {
    result.putIfAbsent(product.category, () => []).add(product);
  }
  return result;
}

/// Menyaring berdasarkan kategori + kata kunci, lalu mengurutkan.
List<Product> filterAndSort(
  List<Product> products, {
  String query = '',
  String category = 'Semua',
  String sort = 'A–Z',
}) {
  final keyword = query.trim().toLowerCase();

  final result = products.where((p) {
    final matchCategory = category == 'Semua' || p.category == category;
    final matchQuery = keyword.isEmpty || p.name.toLowerCase().contains(keyword);
    return matchCategory && matchQuery;
  }).toList();

  if (sort == 'Z–A') {
    result.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
  } else if (sort == 'Termurah') {
    result.sort((a, b) => a.price.compareTo(b.price));
  } else if (sort == 'Termahal') {
    result.sort((a, b) => b.price.compareTo(a.price));
  } else {
    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
  return result;
}

/// Total harga isi keranjang (Map<Product, int> = produk -> jumlah beli).
int cartTotal(Map<Product, int> cart) {
  return cart.entries.fold<int>(0, (sum, e) => sum + e.key.price * e.value);
}

/// Total jumlah barang di keranjang.
int cartCount(Map<Product, int> cart) {
  return cart.values.fold<int>(0, (sum, qty) => sum + qty);
}