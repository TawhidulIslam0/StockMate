import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'sales_screen.dart';
import 'settings_screen.dart';
import 'product_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.products,
    required this.sales,
    required this.onProductsChanged,
    required this.onSalesChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
    required this.onResetDemo,
  });

  final List<Product> products;
  final List<Sale> sales;
  final ValueChanged<List<Product>> onProductsChanged;
  final ValueChanged<List<Sale>> onSalesChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback onResetDemo;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Future<void> _addProduct() async {
    final product = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (_) => const ProductFormScreen()),
    );
    if (product != null) {
      widget.onProductsChanged([...widget.products, product]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        products: widget.products,
        sales: widget.sales,
        onNavigate: (index) => setState(() => _index = index),
        onAddProduct: _addProduct,
      ),
      InventoryScreen(
        products: widget.products,
        onProductsChanged: widget.onProductsChanged,
      ),
      SalesScreen(
        products: widget.products,
        sales: widget.sales,
        onProductsChanged: widget.onProductsChanged,
        onSalesChanged: widget.onSalesChanged,
      ),
      SettingsScreen(
        darkMode: widget.darkMode,
        onDarkModeChanged: widget.onDarkModeChanged,
        onResetDemo: widget.onResetDemo,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.point_of_sale_outlined), selectedIcon: Icon(Icons.point_of_sale), label: 'Sales'),
          NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              onPressed: _addProduct,
              icon: const Icon(Icons.add),
              label: const Text('Add product'),
            )
          : null,
    );
  }
}
