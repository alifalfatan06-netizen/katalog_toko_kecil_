import 'package:flutter/material.dart';

import 'screens/add_product_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/login_screen.dart';
import 'utils/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Toko Kecil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      initialRoute: AppRoutes.login,
      // 5 screen dengan named route.
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.catalog: (context) => const CatalogScreen(),
        AppRoutes.detail: (context) => const DetailScreen(),
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.addProduct: (context) => const AddProductScreen(),
      },
    );
  }
}