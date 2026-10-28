import 'package:flutter/material.dart';
import 'models/product.dart';
import 'models/sale.dart';
import 'services/storage_service.dart';
import 'screens/main_shell.dart';

class StockMateApp extends StatefulWidget {
  const StockMateApp({super.key, required this.storage});
  final StorageService storage;

  @override
  State<StockMateApp> createState() => _StockMateAppState();
}

class _StockMateAppState extends State<StockMateApp> {
  late List<Product> _products;
  late List<Sale> _sales;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _products = widget.storage.loadProducts();
    _sales = widget.storage.loadSales();
    _darkMode = widget.storage.loadDarkMode();
  }

  Future<void> _persist() async {
    await widget.storage.saveProducts(_products);
    await widget.storage.saveSales(_sales);
    await widget.storage.saveDarkMode(_darkMode);
  }

  void _setProducts(List<Product> products) {
    setState(() => _products = products);
    _persist();
  }

  void _setSales(List<Sale> sales) {
    setState(() => _sales = sales);
    _persist();
  }

  void _setDarkMode(bool value) {
    setState(() => _darkMode = value);
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF167D65);
    return MaterialApp(
      title: 'StockMate',
      debugShowCheckedModeBanner: false,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F6),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      home: MainShell(
        products: _products,
        sales: _sales,
        onProductsChanged: _setProducts,
        onSalesChanged: _setSales,
        darkMode: _darkMode,
        onDarkModeChanged: _setDarkMode,
        onResetDemo: () {
          _setProducts(Product.demoProducts());
          _setSales([]);
        },
      ),
    );
  }
}
