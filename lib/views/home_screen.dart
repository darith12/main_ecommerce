import 'package:final_ecommerce/controller/search_product_controller.dart';
import 'package:final_ecommerce/views/cart_screen.dart';
import 'package:final_ecommerce/views/search_screen.dart';
import 'package:final_ecommerce/controller/cart_controller.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/category_list.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/section_title.dart';
import '../widgets/explore_sections_view.dart';
import '../widgets/category_products_view.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "Explore";
  final CartController cartController = Get.find<CartController>();


  final SearchProductController searchController =
      Get.find<SearchProductController>();

  @override
  Widget build(BuildContext context) {
    final isExplore = selectedCategory == "Explore";

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppTheme.backgroundColor,
              elevation: 0,
              title: const Text(
                "Hyper Cart",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              actions: [
              
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () => Get.to(
                        () => const CartScreen(),
                        transition: Transition.rightToLeft,
                      ),
                    ),
                    Obx(
                      () => cartController.items.isNotEmpty
                          ? Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '${cartController.items.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ];
        },
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 10)),

            if (isExplore) ...[
            
              const SliverToBoxAdapter(child: BannerCarousel()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),

             
              SliverToBoxAdapter(
                child: CategoryList(
                  selected: selectedCategory,
                  onChanged: (value) =>
                      setState(() => selectedCategory = value),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

            
              const SliverToBoxAdapter(
                child: SectionTitle(title: "Popular Products"),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              const SliverToBoxAdapter(child: ExploreSectionsView()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              const SliverToBoxAdapter(
                child: SectionTitle(title: "Recommended for you"),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              const SliverToBoxAdapter(child: ExploreSectionsView()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ] else ...[
              
              SliverToBoxAdapter(
                child: CategoryList(
                  selected: selectedCategory,
                  onChanged: (value) =>
                      setState(() => selectedCategory = value),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    selectedCategory,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(
                child: CategoryProductsView(categoryName: selectedCategory),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ],
        ),
      ),
    );
  }
}
