class SaleLine {
  const SaleLine({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory SaleLine.fromJson(Map<String, dynamic> json) => SaleLine(
    productId: json['productId'] as String? ?? '',
    productName: json['productName'] as String? ?? 'Item',
    quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
  );
}

class Sale {
  const Sale({
    required this.id,
    required this.lines,
    required this.createdAt,
    this.customer = 'Walk-in customer',
    this.note = '',
  });

  final String id;
  final List<SaleLine> lines;
  final DateTime createdAt;
  final String customer;
  final String note;

  double get total => lines.fold(0, (sum, line) => sum + line.total);

  Map<String, dynamic> toJson() => {
    'id': id,
    'lines': lines.map((line) => line.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'customer': customer,
    'note': note,
  };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    id: json['id'] as String,
    lines: (json['lines'] as List<dynamic>? ?? [])
        .map((line) => SaleLine.fromJson(Map<String, dynamic>.from(line as Map)))
        .toList(),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    customer: json['customer'] as String? ?? 'Walk-in customer',
    note: json['note'] as String? ?? '',
  );
}
