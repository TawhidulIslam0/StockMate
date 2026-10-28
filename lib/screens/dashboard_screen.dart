import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../utils/formatters.dart';
import '../widgets/metric_card.dart';
import '../widgets/section_heading.dart';
import '../widgets/empty_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.products,
    required this.sales,
    required this.onNavigate,
    required this.onAddProduct,
  });

  final List<Product> products;
  final List<Sale> sales;
  final ValueChanged<int> onNavigate;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    final lowStock = products.where((p) => p.isLowStock).toList();
    final inventoryValue = products.fold<double>(0, (sum, p) => sum + p.inventoryCostValue);
    final revenue = sales.fold<double>(0, (sum, sale) => sum + sale.total);
    final units = products.fold<int>(0, (sum, p) => sum + p.quantity);
    final recentSales = [...sales]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('StockMate', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                  Text('Your business at a glance', style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              IconButton(onPressed: () => onNavigate(3), icon: const Icon(Icons.settings_outlined), tooltip: 'Settings'),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('INVENTORY COST VALUE', style: TextStyle(color: Colors.white70, letterSpacing: 1.1, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(money(inventoryValue), style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text('$units units across ${products.length} products', style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.18,
            children: [
              MetricCard(label: 'Products', value: '${products.length}', icon: Icons.inventory_2_outlined, tint: const Color(0xFF167D65), helper: 'Unique items'),
              MetricCard(label: 'Low stock', value: '${lowStock.length}', icon: Icons.warning_amber_rounded, tint: const Color(0xFFD97706), helper: 'Needs attention'),
              MetricCard(label: 'Sales recorded', value: '${sales.length}', icon: Icons.receipt_long_outlined, tint: const Color(0xFF2563EB), helper: 'Transactions'),
              MetricCard(label: 'Sales revenue', value: money(revenue), icon: Icons.trending_up_rounded, tint: const Color(0xFF7C3AED), helper: 'Before expenses'),
            ],
          ),
          const SizedBox(height: 25),
          SectionHeading(
            title: 'Low-stock alerts',
            action: TextButton(onPressed: () => onNavigate(1), child: const Text('View inventory')),
          ),
          const SizedBox(height: 10),
          if (lowStock.isEmpty)
            const _InlineNotice(icon: Icons.check_circle_outline, message: 'All products are above their low-stock threshold.')
          else
            ...lowStock.take(3).map((product) => _ProductAlert(product: product)),
          const SizedBox(height: 25),
          SectionHeading(
            title: 'Recent sales',
            action: TextButton(onPressed: () => onNavigate(2), child: const Text('See all')),
          ),
          const SizedBox(height: 10),
          if (recentSales.isEmpty)
            EmptyState(
              icon: Icons.point_of_sale_outlined,
              title: 'No sales yet',
              message: 'Record your first sale to see activity here.',
              action: FilledButton.tonal(onPressed: () => onNavigate(2), child: const Text('Record a sale')),
            )
          else
            ...recentSales.take(4).map((sale) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: const Icon(Icons.receipt_long_outlined)),
              title: Text(sale.customer, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(fullDateTime(sale.createdAt)),
              trailing: Text(money(sale.total), style: const TextStyle(fontWeight: FontWeight.bold)),
            )),
          const SizedBox(height: 20),
          OutlinedButton.icon(onPressed: onAddProduct, icon: const Icon(Icons.add), label: const Text('Add a product')),
        ],
      ),
    );
  }
}

class _ProductAlert extends StatelessWidget {
  const _ProductAlert({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
    ),
    child: Row(children: [
      const Icon(Icons.inventory_2_outlined),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(product.sku, style: Theme.of(context).textTheme.bodySmall),
      ])),
      Text('${product.quantity} left', style: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold)),
    ]),
  );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10), Expanded(child: Text(message))]),
  );
}
