import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../views/search_screen.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        // When tapped, it navigates to the real Search Screen
        onTap: () => Get.to(
          () => const SearchScreen(),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 300),
        ),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Colors.white54),
              const SizedBox(width: 12),
              const Text(
                "Search products...",
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),
              const Spacer(),
              // Added a filter icon for a more "Search Engine" look
              Icon(Icons.tune_rounded, color: AppTheme.primaryColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
