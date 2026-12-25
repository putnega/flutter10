import '../helpers/database_helper.dart';
import '../models/paginated_result.dart';
import '../models/product_model.dart';

// Temporary repository-side fallback until DatabaseHelper exposes sync queries.
extension on DatabaseHelper {
  Future<List<ProductModel>> getUnsyncedProducts() async {
    final unsyncedProducts = <ProductModel>[];
    var page = 1;

    while (true) {
      final products = await readProducts(search: '', page: page, limit: 100);
      unsyncedProducts.addAll(products.where((product) {
        final dynamic value = product;
        try {
          return value.isSynced != true;
        } catch (_) {
          return false;
        }
      }));

      if (products.length < 100) break;
      page++;
    }

    return unsyncedProducts;
  }

  Future<void> markProductAsSynced(int localId, {String? serverId}) async {
    var page = 1;

    while (true) {
      final products = await readProducts(search: '', page: page, limit: 100);
      for (final product in products) {
        if (product.id == localId) {
          final dynamic value = product;
          try {
            value.isSynced = true;
            if (serverId != null) value.serverId = serverId;
            await updateProduct(value as ProductModel);
          } catch (_) {
            final copied = (value as dynamic).copyWith(
              isSynced: true,
              serverId: serverId,
            );
            await updateProduct(copied as ProductModel);
          }
          return;
        }
      }

      if (products.length < 100) break;
      page++;
    }
  }
}

/// Kontrak repository produk agar mudah diperluas dengan remote data source / sync server.
abstract class ProductRepository {
  Future<PaginatedResult<ProductModel>> fetchProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  });

  Future<int> createProduct(ProductModel product);

  Future<int> updateProduct(ProductModel product);

  Future<int> deleteProduct(int id);

  Future<List<ProductModel>> getUnsyncedProducts();

  Future<void> markAsSynced(int localId, {String? serverId});

  Future<void> syncFromServer(List<ProductModel> serverProducts);
}

class LocalProductRepository implements ProductRepository {
  LocalProductRepository({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  @override
  Future<PaginatedResult<ProductModel>> fetchProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    final results = await Future.wait<Object>([
      _db.readProducts(search: query, page: page, limit: limit),
      _db.countProducts(query: query),
    ]);

    return PaginatedResult<ProductModel>(
      items: results[0] as List<ProductModel>,
      page: page,
      limit: limit,
      totalItems: results[1] as int,
    );
  }

  @override
  Future<int> createProduct(ProductModel product) {
    return _db.createProduct(product);
  }

  @override
  Future<int> updateProduct(ProductModel product) {
    return _db.updateProduct(product);
  }

  @override
  Future<int> deleteProduct(int id) {
    return _db.deleteProduct(id);
  }

  @override
  Future<List<ProductModel>> getUnsyncedProducts() {
    return _db.getUnsyncedProducts();
  }

  @override
  Future<void> markAsSynced(int localId, {String? serverId}) {
    return _db.markProductAsSynced(localId, serverId: serverId);
  }

  @override
  Future<void> syncFromServer(List<ProductModel> serverProducts) async {
    for (final product in serverProducts) {
      final updatedRows = await _db.updateProduct(product);
      if (updatedRows == 0) {
        await _db.createProduct(product);
      }
    }
  }
}