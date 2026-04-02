import 'package:flutter/material.dart';
import 'product_cards.dart';
import '../model/product.dart';
import '../service/product_service.dart';

class ExploreSectionsView extends StatelessWidget {
  const ExploreSectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      // "Explore" returns all products for the trending list
      future: ProductService().fetchProducts("Explore"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 250,
            child: Center(
              child: CircularProgressIndicator(color: Colors.orange),
            ),
          );
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const SizedBox(
            height: 250,
            child: Center(
              child: Text(
                "No trending items",
                style: TextStyle(color: Colors.white54),
              ),
            ),
          );
        }

        return SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                // Reverted to your original card name
                child: ProductCardModern(product: products[index]),
              );
            },
          ),
        );
      },
    );
  }
}
