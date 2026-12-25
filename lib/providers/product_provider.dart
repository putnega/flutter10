import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

abstract class ProductRepository {
  Future<ProductFetchResult> fetchProducts({
    required String query,
    required int page,
    required int limit,
  });

  Future<void> createProduct(ProductModel product);
  Future<void> updateProduct(ProductModel product);
  Future<void> deleteProduct(int id);
  Future<List<ProductModel>> getUnsyncedProducts();
  Future<void> syncFromServer(List<ProductModel> products);
}

class ProductFetchResult {
  const ProductFetchResult({
    required this.items,
    required this.totalItems,
    required this.hasMore,
  });

  final List<ProductModel> items;
  final int totalItems;
  final bool hasMore;
}

class ProductProvider with ChangeNotifier {
  ProductProvider({
    ProductRepository? repository,
    this.pageSize = 10,
  }) : _repository = repository ?? LocalProductRepository();

  final ProductRepository _repository;
  final int pageSize;

  final List<ProductModel> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  bool _hasMore = true;
  bool _hasInitialized = false;
  int _currentPage = 1;
  int _totalItems = 0;
  String _searchQuery = '';
  String? _errorMessage;

  List<ProductModel> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _hasMore;
  bool get hasInitialized => _hasInitialized;
  int get currentPage => _currentPage;
  int get totalItems => _totalItems;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  Future<void> loadProducts({bool refresh = false}) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final result = await _repository.fetchProducts(
        query: _searchQuery,
        page: 1,
        limit: pageSize,
      );

      _products
        ..clear()
        ..addAll(result.items);
      _totalItems = result.totalItems;
      _hasMore = result.hasMore;
      _hasInitialized = true;
    } catch (e) {
      _errorMessage = 'Gagal memuat produk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final result = await _repository.fetchProducts(
        query: _searchQuery,
        page: nextPage,
        limit: pageSize,
      );

      _products.addAll(result.items);
      _currentPage = nextPage;
      _totalItems = result.totalItems;
      _hasMore = result.hasMore;
    } catch (e) {
      _errorMessage = 'Gagal memuat produk selanjutnya: $e';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    final normalized = query.trim();
    if (_searchQuery == normalized && _hasInitialized) return;

    _searchQuery = normalized;
    await loadProducts(refresh: true);
  }

  Future<void> clearSearch() async {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    await loadProducts(refresh: true);
  }

  Future<bool> createProduct({
    required String name,
    required double price,
    required String unit,
    String desc = '',
    double discount = 0,
    String sku = '',
    double stock = 0,
    String image = '',
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.createProduct(
        ProductModel(
          id: 0,
          productId: sku.trim(),
          name: name.trim(),
          price: price,
          discount: discount,
          unit: unit.trim(),
          image: image.trim(),
          desc: desc.trim(),
          stock: stock,
        ),
      );
      await loadProducts(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan produk: $e';
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateProduct(product);
      await loadProducts(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui produk: $e';
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(int id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteProduct(id);
      await loadProducts(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Helper untuk kebutuhan sinkronisasi dengan server di masa depan.
  Future<List<ProductModel>> getUnsyncedProducts() {
    return _repository.getUnsyncedProducts();
  }

  Future<void> syncFromServer(List<ProductModel> serverProducts) async {
    await _repository.syncFromServer(serverProducts);
    await loadProducts(refresh: true);
  }
}

class LocalProductRepository implements ProductRepository {
  @override
  Future<ProductFetchResult> fetchProducts({
    required String query,
    required int page,
    required int limit,
  }) async {
    return const ProductFetchResult(items: [], totalItems: 0, hasMore: false);
  }

  @override
  Future<void> createProduct(ProductModel product) async {}

  @override
  Future<void> updateProduct(ProductModel product) async {}

  @override
  Future<void> deleteProduct(int id) async {}

  @override
  Future<List<ProductModel>> getUnsyncedProducts() async => [];

  @override
  Future<void> syncFromServer(List<ProductModel> products) async {}
}