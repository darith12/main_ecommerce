import 'package:flutter/material.dart';
import 'product_cards.dart'; 
import '../model/product.dart';
import '../service/product_service.dart';

class CategoryProductsView extends StatelessWidget {
  final String categoryName;
  const CategoryProductsView({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      // Using your original service method name
      future: ProductService().fetchProducts(categoryName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.orange),
          );
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                "No products in this category",
                style: TextStyle(color: Colors.white54),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              // Reverted to your original card name
              return ProductCardModern(
                product: products[index],
              );
            },
          ),
        );
      },
    );
  }
}