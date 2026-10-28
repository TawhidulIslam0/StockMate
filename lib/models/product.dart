class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.quantity,
    required this.costPrice,
    required this.sellingPrice,
    required this.lowStockThreshold,
    this.notes = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final int quantity;
  final double costPrice;
  final double sellingPrice;
  final int lowStockThreshold;
  final String notes;
  final DateTime createdAt;

  bool get isLowStock => quantity <= lowStockThreshold;
  double get inventoryCostValue => quantity * costPrice;
  double get potentialRevenue => quantity * sellingPrice;

  Product copyWith({
    String? name,
    String? sku,
    String? category,
    int? quantity,
    double? costPrice,
    double? sellingPrice,
    int? lowStockThreshold,
    String? notes,
  }) => Product(
    id: id,
    name: name ?? this.name,
    sku: sku ?? this.sku,
    category: category ?? this.category,
    quantity: quantity ?? this.quantity,
    costPrice: costPrice ?? this.costPrice,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    notes: notes ?? this.notes,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sku': sku,
    'category': category,
    'quantity': quantity,
    'costPrice': costPrice,
    'sellingPrice': sellingPrice,
    'lowStockThreshold': lowStockThreshold,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    sku: json['sku'] as String? ?? '',
    category: json['category'] as String? ?? 'Other',
    quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0,
    sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0,
    lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 5,
    notes: json['notes'] as String? ?? '',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );

  static List<Product> demoProducts() {
    final now = DateTime.now();
    return [
      Product(id: 'demo-1', name: 'Canvas Tote Bag', sku: 'BAG-001', category: 'Accessories', quantity: 24, costPrice: 5.50, sellingPrice: 14.99, lowStockThreshold: 5, notes: 'Natural cotton tote', createdAt: now),
      Product(id: 'demo-2', name: 'Ceramic Coffee Mug', sku: 'MUG-002', category: 'Home', quantity: 4, costPrice: 4.25, sellingPrice: 12.00, lowStockThreshold: 5, createdAt: now),
      Product(id: 'demo-3', name: 'Notebook Set', sku: 'PAP-003', category: 'Stationery', quantity: 18, costPrice: 3.00, sellingPrice: 8.50, lowStockThreshold: 4, createdAt: now),
      Product(id: 'demo-4', name: 'Steel Water Bottle', sku: 'BOT-004', category: 'Accessories', quantity: 11, costPrice: 8.00, sellingPrice: 19.99, lowStockThreshold: 3, createdAt: now),
    ];
  }
}
