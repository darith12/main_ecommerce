import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../model/product.dart';
import '../controller/search_product_controller.dart';

class ProductService {
  final String baseUrl = "http://10.0.2.2:5000/api/products";

  Future<List<Product>> fetchProducts(String category) async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        List<Product> allProducts = body.map((item) => Product.fromJson(item)).toList();

     
        final SearchProductController searchController = Get.find<SearchProductController>();
        searchController.updateAllProducts(allProducts);

        
        if (category == "Explore" || category.isEmpty) return allProducts;
        return allProducts.where((p) => 
          p.category.toLowerCase() == category.toLowerCase()).toList();
      }
    } catch (e) {
      print("Fetch Error: $e");
    }
    return [];
  }
}