import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/supabase/supabase_config.dart';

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
      final catRows = await SupabaseConfig.client
          .from('categories')
          .select()
          .order('order', ascending: true);
      categories = [
        {'name': 'All'},
        ...catRows.map((e) => Map<String, dynamic>.from(e)),
      ];

      final prodRows = await SupabaseConfig.client
          .from('products')
          .select();
      products = prodRows.map((e) => Map<String, dynamic>.from(e)).toList();
      if (!isClosed) {
        _applyFilters();
      }

      await _productsSub?.cancel();
      _productsSub = SupabaseConfig.client
          .from('products')
          .stream(primaryKey: ['id'])
          .listen(
        (rows) {
          products = rows.map((e) => Map<String, dynamic>.from(e)).toList();
          if (!isClosed) {
            _applyFilters();
          }
        },
        onError: (Object err) {
          debugPrint('Products stream warning: $err');
        },
      );
    } catch (e) {
      if (!isClosed) {
        emit(MenuError(e.toString()));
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
