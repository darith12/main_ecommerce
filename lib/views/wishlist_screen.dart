import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/wishlist_controller.dart';
import '../widgets/product_cards.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
  
    final WishlistController wishlistController = Get.find<WishlistController>();

    return Scaffold(
      backgroundColor: Colors.black, // Match your HypeCart theme
      appBar: AppBar(
        title: const Text("My Wishlist", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
      ),
      body: Obx(() {
        if (wishlistController.wishlistItems.isEmpty) {
          return const Center(
            child: Text("No items in wishlist", style: TextStyle(color: Colors.white54)),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: wishlistController.wishlistItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            return ProductCardModern(
              product: wishlistController.wishlistItems[index],
            );
          },
        );
      }),
    );
  }
}