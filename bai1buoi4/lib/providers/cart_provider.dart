import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  /// Chuyển CartItem thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'title': product.title,
      'price': product.price,
      'quantity': quantity,
      'subtotal': product.price * quantity,
    };
  }
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  void addToCart(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _items.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void increaseQuantity(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity--;
      if (_items[index].quantity <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double getTotalPrice() {
    double total = 0;
    for (final item in _items) {
      total += item.product.price * item.quantity;
    }
    return total;
  }

  int getTotalItems() {
    int total = 0;
    for (final item in _items) {
      total += item.quantity;
    }
    return total;
  }

  /// Lưu đơn hàng lên Firestore
  /// Trả về order ID nếu thành công, null nếu thất bại
  Future<String?> saveOrder() async {
    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('Người dùng chưa đăng nhập');
      }

      if (_items.isEmpty) {
        throw Exception('Giỏ hàng trống');
      }

      final orderData = {
        'userId': currentUser.uid,
        'userEmail': currentUser.email,
        'items': _items.map((item) => item.toMap()).toList(),
        'totalPrice': getTotalPrice(),
        'totalItems': getTotalItems(),
        'orderDate': FieldValue.serverTimestamp(),
        'status': 'pending',
      };

      final docRef =
          await FirebaseFirestore.instance.collection('orders').add(orderData);

      clearCart();
      return docRef.id;
    } catch (e) {
      if (kDebugMode) print('Lỗi lưu đơn hàng: $e');
      return null;
    }
  }
}
