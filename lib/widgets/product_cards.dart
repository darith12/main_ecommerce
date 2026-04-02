import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/product.dart';
import '../theme/app_theme.dart';
import '../controller/wishlist_controller.dart';
import '../controller/cart_controller.dart'; // Ensure this is imported
import '../views/product_detail_screen.dart';

class ProductCardModern extends StatelessWidget {
  final Product product;

  // Inject the WishlistController so the card can check if it's liked
  final WishlistController wishlistController = Get.find<WishlistController>();

  ProductCardModern({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // 1. Navigation to Details
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 170,
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE SECTION
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.network(
                      product.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.white24,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),

                  // 2. THE HEART BUTTON (Wishlist Toggle)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => wishlistController.toggleWishlist(product),
                      child: Obx(() {
                        final isFavorite = wishlistController.isExist(product);
                        return CircleAvatar(
                          backgroundColor: Colors.black38,
                          radius: 15,
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: isFavorite ? Colors.red : Colors.white,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // INFO SECTION
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Colors.amber,
                      ),
                      Text(
                        " ${product.rating} ",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "(${product.sold} sold)",
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${product.price.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      // ADD TO CART BUTTON (Functional)
                      GestureDetector(
                        onTap: () =>
                            Get.find<CartController>().addToCart(product),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "Add to cart",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
