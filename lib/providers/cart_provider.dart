import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

final cartNotifierProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

class CartState {
  const CartState({this.items = const <int, CartItemModel>{}});

  final Map<int, CartItemModel> items;

  List<CartItemModel> get itemList =>
      List<CartItemModel>.unmodifiable(items.values);

  int get distinctItemCount => items.length;

  int get totalQuantity {
    return items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return items.values.fold(0, (sum, item) => sum + item.subtotal);
  }

  CartState copyWith({Map<int, CartItemModel>? items}) {
    return CartState(items: items ?? this.items);
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() {
    return const CartState();
  }

  void addToCart(Product product) {
    final updated = <int, CartItemModel>{...state.items};
    final existing = updated[product.id];

    if (existing != null) {
      updated[product.id] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      updated[product.id] = CartItemModel(product: product);
    }

    state = state.copyWith(items: updated);
  }

  void increaseQuantity(int productId) {
    final current = state.items[productId];
    if (current == null) return;

    final updated = <int, CartItemModel>{...state.items};
    updated[productId] = current.copyWith(quantity: current.quantity + 1);
    state = state.copyWith(items: updated);
  }

  void decreaseQuantity(int productId) {
    final current = state.items[productId];
    if (current == null) return;

    final updated = <int, CartItemModel>{...state.items};
    if (current.quantity <= 1) {
      updated.remove(productId);
    } else {
      updated[productId] = current.copyWith(quantity: current.quantity - 1);
    }

    state = state.copyWith(items: updated);
  }

  void removeItem(int productId) {
    final updated = <int, CartItemModel>{...state.items};
    updated.remove(productId);
    state = state.copyWith(items: updated);
  }

  void clearCart() {
    state = const CartState();
  }
}
