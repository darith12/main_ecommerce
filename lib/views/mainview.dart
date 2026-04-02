import 'package:final_ecommerce/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


import 'home_screen.dart';
import 'wishlist_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';


import '../controller/cart_controller.dart';
import '../controller/search_product_controller.dart';
import '../controller/wishlist_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
  
    Get.put(AuthController());
    Get.put(WishlistController());
    Get.put(SearchProductController());
    Get.put(CartController());
  }

  
  final List<Widget> _pages = [
    const HomeScreen(),
    const WishlistScreen(),
    const SearchScreen(), 
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
    
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _index,
        onChanged: (i) {
          setState(() {
            _index = i;
          });
        },
      ),
    );
  }
}
