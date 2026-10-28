import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({
    super.key,
    required this.products,
    required this.sales,
    required this.onProductsChanged,
    required this.onSalesChanged,
  });

  final List<Product> products;
  final List<Sale> sales;
  final ValueChanged<List<Product>> onProductsChanged;
  final ValueChanged<List<Sale>> onSalesChanged;

  Future<void> _recordSale(BuildContext context) async {
    final available = products.where((p) => p.quantity > 0).toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add stock before recording a sale.')));
      return;
    }
    final result = await showDialog<_SaleDraft>(
      context: context,
      builder: (_) => _SaleDialog(products: available),
    );
    if (result == null) return;

    final currentById = {for (final p in products) p.id: p};
    for (final line in result.lines) {
      final product = currentById[line.productId];
      if (product == null || product.quantity < line.quantity) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Not enough stock for ${line.productName}. Please try again.')));
        return;
      }
    }
    final updatedProducts = products.map((product) {
      final soldLine = result.lines.where((line) => line.productId == product.id);
      if (soldLine.isEmpty) return product;
      final count = soldLine.fold<int>(0, (sum, line) => sum + line.quantity);
      return product.copyWith(quantity: product.quantity - count);
    }).toList();

    final sale = Sale(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      lines: result.lines,
      createdAt: DateTime.now(),
      customer: result.customer.trim().isEmpty ? 'Walk-in customer' : result.customer.trim(),
      note: result.note.trim(),
    );
    onProductsChanged(updatedProducts);
    onSalesChanged([sale, ...sales]);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sale saved: ${money(sale.total)}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...sales]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final totalRevenue = sales.fold<double>(0, (sum, sale) => sum + sale.total);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text('Sales', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('Record transactions and track revenue', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('TOTAL RECORDED REVENUE', style: Theme.of(context).textTheme.labelMedium?.copyWith(letterSpacing: 1)),
              const SizedBox(height: 8),
              Text(money(totalRevenue), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('${sales.length} transaction${sales.length == 1 ? '' : 's'}'),
            ]),
          ),
          const SizedBox(height: 15),
          FilledButton.icon(
            onPressed: () => _recordSale(context),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Record a sale'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
          ),
          const SizedBox(height: 24),
          Text('Transaction history', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (sorted.isEmpty)
            const EmptyState(icon: Icons.receipt_long_outlined, title: 'Nothing here yet', message: 'Your completed sales will appear here.')
          else
            ...sorted.map((sale) => Card(
              color: Theme.of(context).colorScheme.surface,
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                title: Text(sale.customer, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${fullDateTime(sale.createdAt)} • ${sale.lines.length} item line(s)'),
                trailing: Text(money(sale.total), style: const TextStyle(fontWeight: FontWeight.w800)),
                children: [
                  ...sale.lines.map((line) => ListTile(
                    dense: true,
                    title: Text(line.productName),
                    subtitle: Text('${line.quantity} × ${money(line.unitPrice)}'),
                    trailing: Text(money(line.total)),
                  )),
                  if (sale.note.isNotEmpty)
                    Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: Align(alignment: Alignment.centerLeft, child: Text('Note: ${sale.note}'))),
                ],
              ),
            )),
        ],
      ),
    );
  }
}

class _SaleDraft {
  const _SaleDraft({required this.lines, required this.customer, required this.note});
  final List<SaleLine> lines;
  final String customer;
  final String note;
}

class _SaleDialog extends StatefulWidget {
  const _SaleDialog({required this.products});
  final List<Product> products;

  @override
  State<_SaleDialog> createState() => _SaleDialogState();
}

class _SaleDialogState extends State<_SaleDialog> {
  final _customer = TextEditingController();
  final _note = TextEditingController();
  final Map<String, int> _quantities = {};

  @override
  void dispose() {
    _customer.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.products.where((p) => (_quantities[p.id] ?? 0) > 0).toList();
    final total = selected.fold<double>(0, (sum, p) => sum + p.sellingPrice * (_quantities[p.id] ?? 0));
    return AlertDialog(
      title: const Text('Record a sale'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: _customer, decoration: const InputDecoration(labelText: 'Customer (optional)', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 10),
            TextField(controller: _note, decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(Icons.notes_outlined))),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerLeft, child: Text('Select items', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            ...widget.products.map((product) => Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${money(product.sellingPrice)} · ${product.quantity} available', style: Theme.of(context).textTheme.bodySmall),
              ])),
              IconButton(
                onPressed: (_quantities[product.id] ?? 0) > 0 ? () => setState(() => _quantities[product.id] = (_quantities[product.id] ?? 0) - 1) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${_quantities[product.id] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: (_quantities[product.id] ?? 0) < product.quantity ? () => setState(() => _quantities[product.id] = (_quantities[product.id] ?? 0) + 1) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ])),
            const Divider(),
            Row(children: [const Expanded(child: Text('Sale total', style: TextStyle(fontWeight: FontWeight.bold))), Text(money(total), style: const TextStyle(fontWeight: FontWeight.w900))]),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: selected.isEmpty ? null : () {
            final lines = selected.map((p) => SaleLine(
              productId: p.id,
              productName: p.name,
              quantity: _quantities[p.id]!,
              unitPrice: p.sellingPrice,
            )).toList();
            Navigator.pop(context, _SaleDraft(lines: lines, customer: _customer.text, note: _note.text));
          },
          child: const Text('Save sale'),
        ),
      ],
    );
  }
}
