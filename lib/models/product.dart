/// Model data satu produk di katalog.
class Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final String description;
  final String emoji;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.emoji = '📦',
  });

  // Dua produk dianggap sama jika id-nya sama. Ini dibutuhkan agar Product
  // bisa dipakai sebagai key pada Map<Product, int> (isi keranjang).
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;
}