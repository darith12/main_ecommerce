import 'package:get/get.dart';
import '../model/product.dart';

class SearchProductController extends GetxController {
  var allProducts = <Product>[].obs;
  var searchResults = <Product>[].obs;

 
  void filterProducts(String query) {
    if (query.isEmpty) {
      searchResults.clear();
    } else {
     
      searchResults.assignAll(
        allProducts.where((product) => 
          product.name.toLowerCase().startsWith(query.toLowerCase())
        ).toList()
      );
    }
  }

  void updateAllProducts(List<Product> products) {
    allProducts.assignAll(products);
    print("Search Engine: Loaded ${allProducts.length} items from server");
  }
}