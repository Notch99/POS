import 'dart:async';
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
  StreamSubscription? _productsSub;

  Future<void> getData() async {
    emit(MenuLoading());
    try {
      final catData = await FirebaseFirestore.instance
          .collection('categories')
          .orderBy('order')
          .get();
      categories = [
        {'name': 'All'},
        ...catData.docs.map((e) => e.data()),
      ];

      _productsSub?.cancel();
      _productsSub = FirebaseFirestore.instance
          .collection('products')
          .snapshots()
          .listen((snapshot) {
        products = snapshot.docs.map((e) {
          final data = Map<String, dynamic>.from(e.data());
          data['id'] = e.id;
          return data;
        }).toList();
        if (!isClosed) {
          _applyFilters();
        }
      });
    } catch (e) {
      if (!isClosed) {
        emit(MenuError());
      }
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
      final isAvailable = product['isAvailable'] as bool? ?? true;
      if (!isAvailable) return false;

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

  @override
  Future<void> close() {
    _productsSub?.cancel();
    return super.close();
  }
}
