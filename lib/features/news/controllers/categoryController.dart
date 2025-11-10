// controllers/category_controller.dart
import 'package:get/get.dart';

class CategoryController extends GetxController {
  final RxString activeCategory = 'Coaches'.obs;
  final RxString searchQuery = ''.obs;

  void selectCategory(String category) {
    activeCategory.value = category;
    searchQuery.value = ''; // Clear search when switching categories
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchQuery.value = '';
  }
}