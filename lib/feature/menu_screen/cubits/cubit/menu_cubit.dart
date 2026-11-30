import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:meta/meta.dart';

part 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  MenuCubit() : super(MenuInitial());

  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> categories = [];
  String selectedCategory = 'All';
  String _searchQuery = '';

  Future<void> getData() async {
    emit(MenuLoading());
    try {
      final data = await FirebaseFirestore.instance.collection('products').get();
      products = data.docs.map((e) => e.data()).toList();

      final catData = await FirebaseFirestore.instance
          .collection('categories')
          .orderBy('order')
          .get();
      categories = [
        {'name': 'All'},
        ...catData.docs.map((e) => e.data()),
      ];

      emit(MenuSuccess(products));
    } catch (e) {
      print('Error In retreving Data');
      emit(MenuError());
    }
  }

  void selectCategory(String category) {
    selectedCategory = category;
    _applyFilters();
  }

  void searchProducts(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applyFilters();
  }

  void _applyFilters() {
    final filtered = products.where((product) {
      final name = product['name']?.toString().toLowerCase() ?? '';
      final category = product['category']?.toString() ?? '';

      final matchesCategory =
          selectedCategory == 'All' || category == selectedCategory;
      final matchesSearch =
          _searchQuery.isEmpty || name.contains(_searchQuery);

      return matchesCategory && matchesSearch;
    }).toList();

    emit(MenuSuccess(filtered));
  }
}
