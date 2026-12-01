# Katalog Toko Kecil (Flutter)

Project ujian Flutter — tema **Katalog Toko Kecil**.

## Anggota & Peran

| Nama | Peran |
|------|-------|
| Alif Alfatan | Fondasi & navigasi: `models/`, `data/`, `utils/`, `main.dart`, Login, README, diagram navigasi, build APK |
| Mahendra | Katalog: `catalog_screen.dart`, `product_card.dart`, `category_bar.dart` (layout adaptif, cari, BottomSheet, SnackBar, AlertDialog hapus) |
| Altaf | Transaksi: `detail_screen.dart`, `cart_screen.dart`, `add_product_screen.dart`, `favorite_button.dart`, `quantity_selector.dart` |

> Setiap anggota wajib commit dari akunnya sendiri.

## Deskripsi Aplikasi

Aplikasi katalog toko kecil. Pengguna login, melihat daftar produk (dengan pencarian,
filter kategori, dan urutan), membuka detail produk, memasukkan barang ke keranjang,
serta menambah/menghapus produk. Data disimpan di memori (tanpa database/API).

## Diagram Alur Navigasi

```
 Login ──(pushReplacementNamed, kirim username)──► Katalog
                                                     │
        ┌────────────────────────────────────────────┼───────────────────────┐
        │ kirim Product                              │ kirim Map keranjang   │ kirim List kategori
        ▼                                            ▼                       ▼
     Detail                                       Keranjang             Tambah Produk
        │                                                                    │
        └─ pop(context, qty) ──► Katalog ◄──── pop(context, Product) ────────┘

 Katalog ──(Logout + AlertDialog, pushReplacementNamed)──► Login
```

| Dari → Ke | Route | Data dikirim | Data dikembalikan |
|-----------|-------|--------------|-------------------|
| Login → Katalog | `/catalog` | `String` username | – |
| Katalog → Detail | `/detail` | `Product` | `int` jumlah beli (`pop`) |
| Katalog → Keranjang | `/cart` | `Map<Product,int>` | – |
| Katalog → Tambah Produk | `/add-product` | `List<String>` kategori | `Product` baru (`pop`) |

## Struktur Folder

```
lib/
├── main.dart                  # MaterialApp + daftar named route
├── models/product.dart        # model Product
├── data/dummy_products.dart   # data awal (List<Product>)
├── utils/
│   ├── routes.dart            # konstanta nama route
│   ├── format.dart            # formatRupiah
│   └── product_utils.dart     # groupByCategory, filterAndSort, cartTotal
├── widgets/
│   ├── product_card.dart      # Stateless
│   ├── category_bar.dart      # Stateless
│   ├── favorite_button.dart   # Stateful
│   └── quantity_selector.dart # Stateful
└── screens/
    ├── login_screen.dart
    ├── catalog_screen.dart
    ├── detail_screen.dart
    ├── cart_screen.dart
    └── add_product_screen.dart
```

## Letak Setiap Kriteria Wajib

| Kriteria | Dipenuhi di (file) |
|----------|--------------------|
| 2 StatelessWidget buatan sendiri | `widgets/product_card.dart`, `widgets/category_bar.dart` |
| 2 StatefulWidget buatan sendiri | `widgets/favorite_button.dart`, `widgets/quantity_selector.dart` |
| Form `TextField` + `TextEditingController` | `screens/login_screen.dart`, `screens/add_product_screen.dart`, kolom cari di `screens/catalog_screen.dart` |
| Perubahan tampilan dengan `setState` | `screens/catalog_screen.dart`, `screens/cart_screen.dart`, widget favorit & jumlah |
| `Row`/`Column`/`Stack`/`Expanded` | `widgets/product_card.dart`, `screens/detail_screen.dart` (Stack) |
| `ListView` / `GridView` | `screens/catalog_screen.dart`, `screens/cart_screen.dart` |
| Layout adaptif (`LayoutBuilder`) | `screens/catalog_screen.dart` (< 600 px list; ≥ 600 px grid 2 kolom; ≥ 900 px 3 kolom) |
| Tanpa overflow landscape | `SingleChildScrollView` di login, detail, form, BottomSheet |
| ≥ 4 screen + named route | `main.dart` (5 screen) |
| Kirim data ke screen tujuan | `catalog_screen.dart` (`_openDetail`, `_openCart`, `_openAddProduct`) |
| Terima data kembali `Navigator.pop(context, data)` | `detail_screen.dart` (qty), `add_product_screen.dart` (Product) |
| `pushReplacementNamed` | `login_screen.dart` (`_submit`), `catalog_screen.dart` (`_confirmLogout`) |
| SnackBar ≥ 2 kejadian, 1 dengan aksi BATAL | `catalog_screen.dart` (`_addToCart`, `_confirmDelete` dengan BATAL; produk baru), `login_screen.dart`, `cart_screen.dart` |
| AlertDialog konfirmasi | `catalog_screen.dart` (hapus produk, logout), `cart_screen.dart` (kosongkan, pesan) |
| BottomSheet | `catalog_screen.dart` (`_showSortSheet`) |
| Validasi input | `login_screen.dart`, `add_product_screen.dart` |
| Ekspresi (perbandingan, logika, `? :`, `if` di list, interpolasi) | `detail_screen.dart`, `product_card.dart`, `quantity_selector.dart`, `catalog_screen.dart` |
| Modular (`models/ screens/ widgets/ utils/`) | seluruh folder `lib/` |
| Struktur data linear | `List<Product>` + `ListView.builder` / `GridView.builder` (`catalog_screen.dart`) |
| Struktur data non-linear | `Map<String, List<Product>>` (`utils/product_utils.dart` → `groupByCategory`), `Map<Product,int>` keranjang (`catalog_screen.dart`, `cart_screen.dart`) |

## Cara Menjalankan

```bash
flutter create katalog_toko        # jika belum ada project
# salin folder lib/ dan README.md ini ke dalam project
flutter pub get
flutter run
```

Login: username bebas (min. 3 karakter), password min. 6 karakter.
Tekan lama sebuah produk di katalog untuk menghapusnya.
