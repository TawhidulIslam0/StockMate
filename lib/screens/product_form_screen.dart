import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});
  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sku;
  late final TextEditingController _category;
  late final TextEditingController _quantity;
  late final TextEditingController _cost;
  late final TextEditingController _price;
  late final TextEditingController _threshold;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _sku = TextEditingController(text: p?.sku ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _quantity = TextEditingController(text: '${p?.quantity ?? 0}');
    _cost = TextEditingController(text: p == null ? '' : p.costPrice.toStringAsFixed(2));
    _price = TextEditingController(text: p == null ? '' : p.sellingPrice.toStringAsFixed(2));
    _threshold = TextEditingController(text: '${p?.lowStockThreshold ?? 5}');
    _notes = TextEditingController(text: p?.notes ?? '');
  }

  @override
  void dispose() {
    for (final controller in [_name, _sku, _category, _quantity, _cost, _price, _threshold, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label is required' : null;

  String? _nonNegativeNumber(String? value, String label, {bool integer = false}) {
    final parsed = integer ? int.tryParse(value ?? '') : double.tryParse(value ?? '');
    if (parsed == null || parsed < 0) return 'Enter a valid non-negative $label';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.product;
    final product = Product(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      sku: _sku.text.trim(),
      category: _category.text.trim().isEmpty ? 'Other' : _category.text.trim(),
      quantity: int.parse(_quantity.text),
      costPrice: double.parse(_cost.text),
      sellingPrice: double.parse(_price.text),
      lowStockThreshold: int.parse(_threshold.text),
      notes: _notes.text.trim(),
      createdAt: old?.createdAt ?? DateTime.now(),
    );
    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit product' : 'Add product')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(editing ? 'Update your catalog item' : 'Add a new catalog item', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            _field(_name, 'Product name', validator: (v) => _required(v, 'Product name'), icon: Icons.inventory_2_outlined),
            const SizedBox(height: 12),
            _field(_sku, 'SKU / product code', validator: (v) => _required(v, 'SKU'), icon: Icons.qr_code_2_outlined),
            const SizedBox(height: 12),
            _field(_category, 'Category (e.g. Accessories)', icon: Icons.category_outlined),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _field(_quantity, 'Quantity', keyboard: TextInputType.number, validator: (v) => _nonNegativeNumber(v, 'quantity', integer: true), icon: Icons.numbers)),
              const SizedBox(width: 12),
              Expanded(child: _field(_threshold, 'Low-stock alert', keyboard: TextInputType.number, validator: (v) => _nonNegativeNumber(v, 'threshold', integer: true), icon: Icons.warning_amber_outlined)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _field(_cost, 'Cost price (\$)', keyboard: const TextInputType.numberWithOptions(decimal: true), validator: (v) => _nonNegativeNumber(v, 'cost price'), icon: Icons.shopping_bag_outlined)),
              const SizedBox(width: 12),
              Expanded(child: _field(_price, 'Selling price (\$)', keyboard: const TextInputType.numberWithOptions(decimal: true), validator: (v) => _nonNegativeNumber(v, 'selling price'), icon: Icons.sell_outlined)),
            ]),
            const SizedBox(height: 12),
            _field(_notes, 'Notes (optional)', maxLines: 3, icon: Icons.notes_outlined),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(editing ? 'Save changes' : 'Save product'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    IconData? icon,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboard,
    maxLines: maxLines,
    decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
  );
}
