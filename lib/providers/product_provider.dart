import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService();
});

final productNotifierProvider = NotifierProvider<ProductNotifier, ProductState>(
  ProductNotifier.new,
);

class ProductState {
  const ProductState({
    this.products = const <Product>[],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.errorMessage,
  });

  final List<Product> products;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;

  ProductState copyWith({
    List<Product>? products,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProductNotifier extends Notifier<ProductState> {
  int _offset = 0;
  final int _limit = 20;

  @override
  ProductState build() {
    return const ProductState();
  }

  Future<void> fetchInitialProducts() async {
    state = state.copyWith(
      products: const <Product>[],
      isLoading: true,
      isLoadingMore: false,
      hasMore: true,
      clearError: true,
    );

    _offset = 0;

    try {
      final fetched = await ref
          .read(productServiceProvider)
          .fetchProducts(offset: _offset, limit: _limit);

      _offset += fetched.length;
      state = state.copyWith(
        products: List<Product>.unmodifiable(fetched),
        isLoading: false,
        hasMore: fetched.length == _limit,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> fetchMoreProducts() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final fetched = await ref
          .read(productServiceProvider)
          .fetchProducts(offset: _offset, limit: _limit);

      final updated = <Product>[...state.products, ...fetched];
      _offset += fetched.length;

      state = state.copyWith(
        products: List<Product>.unmodifiable(updated),
        isLoadingMore: false,
        hasMore: fetched.length == _limit,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
