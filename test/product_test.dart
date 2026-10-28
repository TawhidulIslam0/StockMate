import 'package:flutter_test/flutter_test.dart';
import 'package:stockmate/models/product.dart';
import 'package:stockmate/models/sale.dart';

void main() {
  group('Product', () {
    test('calculates stock value and potential revenue', () {
      final product = Product(
        id: 'p1',
        name: 'Notebook',
        sku: 'NB-1',
        category: 'Stationery',
        quantity: 10,
        costPrice: 2.5,
        sellingPrice: 5,
        lowStockThreshold: 2,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(product.inventoryCostValue, 25);
      expect(product.potentialRevenue, 50);
      expect(product.isLowStock, isFalse);
    });

    test('flags stock at or below threshold', () {
      final product = Product(
        id: 'p1',
        name: 'Notebook',
        sku: 'NB-1',
        category: 'Stationery',
        quantity: 2,
        costPrice: 2,
        sellingPrice: 5,
        lowStockThreshold: 2,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(product.isLowStock, isTrue);
    });

    test('round-trips product JSON', () {
      final product = Product(
        id: 'p1',
        name: 'Bottle',
        sku: 'BT-1',
        category: 'Home',
        quantity: 3,
        costPrice: 4,
        sellingPrice: 8,
        lowStockThreshold: 1,
        notes: 'Blue',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(Product.fromJson(product.toJson()).toJson(), product.toJson());
    });
  });

  test('sale total sums line totals', () {
    const sale = Sale(
      id: 's1',
      lines: [
        SaleLine(productId: 'p1', productName: 'Bottle', quantity: 2, unitPrice: 8),
        SaleLine(productId: 'p2', productName: 'Notebook', quantity: 3, unitPrice: 5),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
    expect(sale.total, 31);
  });
}
