import 'package:flutter_test/flutter_test.dart';
import 'package:lab_final_item_manager/models/item.dart';

void main() {
  test('Item.fromJson reads product data', () {
    final item = Item.fromJson({
      'id': 7,
      'title': 'Latte',
      'description': 'Milk coffee',
      'price': 12,
    });
    expect(item.id, 7);
    expect(item.title, 'Latte');
    expect(item.price, 12.0);
  });

  test('Item.toJson returns fields for create and update requests', () {
    const item = Item(
      id: 2,
      title: 'Espresso',
      description: 'Strong coffee',
      price: 8,
    );
    expect(item.toJson(), {
      'title': 'Espresso',
      'description': 'Strong coffee',
      'price': 8.0,
    });
  });
}
