
import 'package:flutter/material.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, int> _items = {};
  final Map<int, Product> _products = {};

  Map<int, int> get items => _items;
  Map<int, Product> get products => _products;

  int get itemCount =>
      _items.values.fold(0, (sum, quantity) => sum + quantity);

  double get totalPrice {
    double total = 0;

    _items.forEach((id, quantity) {
      final product = _products[id];
      if (product != null) {
        total += product.price * quantity;
      }
    });

    return total;
  }

  void addToCart(Product product) {
    _products[product.id] = product;
    _items.update(
      product.id,
      (quantity) => quantity + 1,
      ifAbsent: () => 1,
    );
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _items.remove(productId);
    _products.remove(productId);
    notifyListeners();
  }

  void decreaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]! > 1) {
      _items[productId] = _items[productId]! - 1;
    } else {
      removeFromCart(productId);
      return;
    }

    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _products.clear();
    notifyListeners();
  }
}
