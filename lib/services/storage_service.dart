import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/sale.dart';

class StorageService {
  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final value = _prefs;
    if (value == null) {
      throw StateError('StorageService.initialize() must be called first.');
    }
    return value;
  }

  List<Product> loadProducts() {
    final raw = _store.getString('products');
    if (raw == null) return Product.demoProducts();
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return Product.demoProducts();
    }
  }

  List<Sale> loadSales() {
    final raw = _store.getString('sales');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) => Sale.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  bool loadDarkMode() => _store.getBool('darkMode') ?? false;

  Future<void> saveProducts(List<Product> products) async {
    await _store.setString('products', jsonEncode(products.map((p) => p.toJson()).toList()));
  }

  Future<void> saveSales(List<Sale> sales) async {
    await _store.setString('sales', jsonEncode(sales.map((s) => s.toJson()).toList()));
  }

  Future<void> saveDarkMode(bool value) async {
    await _store.setBool('darkMode', value);
  }

  Future<void> clearBusinessData() async {
    await _store.remove('products');
    await _store.remove('sales');
  }
}
