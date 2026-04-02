import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../model/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartController extends GetxController {
  var items = <String, CartItem>{}.obs;

  void addToCart(Product product) {
    if (items.containsKey(product.id)) {
      items.update(
        product.id,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity + 1,
        ),
      );
    } else {
      items[product.id] = CartItem(product: product);
    }

    Get.snackbar(
      "Cart Updated",
      "${product.name} added to cart",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1A1A1A),
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
    );
  }

  void decreaseQuantity(String productId) {
    if (items.containsKey(productId)) {
      if (items[productId]!.quantity > 1) {
        items.update(
          productId,
          (existing) => CartItem(
            product: existing.product,
            quantity: existing.quantity - 1,
          ),
        );
      } else {
        items.remove(productId);
      }
    }
  }

  void removeFromCart(String productId) {
    items.remove(productId);
  }

  void clearCart() {
    items.clear();
  }

  int get totalItems {
    int total = 0;
    items.forEach((key, cartItem) {
      total += cartItem.quantity;
    });
    return total;
  }

  double get totalAmount {
    double total = 0.0;
    items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }
}
