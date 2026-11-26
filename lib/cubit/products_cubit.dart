import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/product_api.dart';
import '../models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsError extends ProductsState {
  const ProductsError(this.message);
  final String message;
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded(this.products,
      {required this.total, this.loadingMore = false});
  final List<Product> products;
  final int total;
  final bool loadingMore;
  bool get hasMore => products.length < total;
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(const ProductsLoading());

  final ProductApi _api;

  Future<void> load() async {
    emit(const ProductsLoading());
    await _fetch();
  }

  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    try {
      final page = await _api.getProducts();
      if (isClosed) return;
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  Future<void> loadMore() async {
    final s = state;
    if (s is! ProductsLoaded || s.loadingMore || !s.hasMore) return;
    emit(ProductsLoaded(s.products, total: s.total, loadingMore: true));
    try {
      final page = await _api.getProducts(skip: s.products.length);
      if (isClosed) return;
      emit(ProductsLoaded([...s.products, ...page.products],
          total: page.total));
    } on ApiException {
      if (!isClosed) emit(ProductsLoaded(s.products, total: s.total));
    }
  }
}