import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/product.dart';
import '../theme/app_theme.dart';

class WishlistController extends GetxController {
  var wishlistItems = <Product>[].obs;

  void toggleWishlist(Product product) {
    if (isExist(product)) {
      wishlistItems.removeWhere((item) => item.id == product.id);

    
      Get.snackbar(
        "Removed",
        "${product.name} removed from wishlist",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white10,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
        margin: const EdgeInsets.all(15),
      );
    } else {
      wishlistItems.add(product);

    
      Get.snackbar(
        "Wishlist",
        "${product.name} added to wishlist",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primaryColor,
        colorText: Colors.white,
        icon: const Icon(Icons.favorite, color: Colors.white),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(15),
      );
    }
  }

  bool isExist(Product product) {
    return wishlistItems.any((item) => item.id == product.id);
  }
}
