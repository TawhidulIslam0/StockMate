import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'product_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.products, required this.onProductsChanged});
  final List<Product> products;
  final ValueChanged<List<Product>> onProductsChanged;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _edit(Product product) async {
    final updated = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    if (updated != null) {
      widget.onProductsChanged(widget.products.map((p) => p.id == updated.id ? updated : p).toList());
    }
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Remove "${product.name}" from inventory? Past sales history will remain.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onProductsChanged(widget.products.where((p) => p.id != product.id).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryNames = widget.products
        .map((p) => p.category)
        .where((category) => category.trim().isNotEmpty)
        .toSet()
        .toList()..sort();
    final categories = ['All', ...categoryNames];
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.products.where((p) {
      final matchesText = p.name.toLowerCase().contains(query) || p.sku.toLowerCase().contains(query);
      final matchesCategory = _category == 'All' || p.category == _category;
      return matchesText && matchesCategory;
    }).toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text('Inventory', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('${widget.products.length} products in your catalog', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search name or SKU',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: categories.map((category) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(category), selected: _category == category, onSelected: (_) => setState(() => _category = category)),
            )).toList()),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            EmptyState(
              icon: Icons.inventory_2_outlined,
              title: widget.products.isEmpty ? 'Your inventory is empty' : 'No matching products',
              message: widget.products.isEmpty ? 'Add products to start tracking your stock.' : 'Try another search or category.',
            )
          else
            ...filtered.map((product) => _InventoryTile(
              product: product,
              onTap: () => _edit(product),
              onEdit: () => _edit(product),
              onDelete: () => _delete(product),
            )),
        ],
      ),
    );
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({required this.product, required this.onTap, required this.onEdit, required this.onDelete});
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.inventory_2_outlined, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('${product.sku} • ${product.category}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 7),
              Text('${money(product.sellingPrice)} each  ·  ${product.quantity} in stock', style: Theme.of(context).textTheme.bodyMedium),
              if (product.isLowStock) ...[
                const SizedBox(height: 5),
                const Text('LOW STOCK', style: TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.8)),
              ],
            ])),
            PopupMenuButton<String>(
              onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
