import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import 'product_models.dart';

/// Client endpoint publik & member: produk, artikel, event, portofolio, transaksi.
class ProductApi {
  final ApiClient _client;
  ProductApi(this._client);

  List<Map<String, dynamic>> _list(dynamic body) {
    dynamic data = body is Map ? body['data'] : body;
    // Paginasi Laravel: { data: { data: [...] } }
    if (data is Map && data['data'] is List) data = data['data'];
    if (data is! List) return const [];
    return data.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
  }

  Map<String, dynamic> _obj(dynamic body) {
    final data = body is Map ? body['data'] : null;
    return data is Map ? data.cast<String, dynamic>() : const {};
  }

  Future<List<Fund>> products() async {
    final res = await _client.get('/products');
    final funds = _list(res.data).map(Fund.fromJson).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return funds;
  }

  Future<Fund> product(int id) async {
    final res = await _client.get('/products/$id');
    return Fund.fromJson(_obj(res.data));
  }

  Future<NavHistory> navHistory(int id) async {
    final res = await _client.get('/products/$id/nav-history');
    return NavHistory.fromJson(_obj(res.data));
  }

  Future<List<Article>> articles() async {
    final res = await _client.get('/articles');
    return _list(res.data).map(Article.fromJson).toList();
  }

  Future<Article> article(String slug) async {
    final res = await _client.get('/articles/$slug');
    return Article.fromJson(_obj(res.data));
  }

  Future<List<LifEvent>> events() async {
    final res = await _client.get('/events');
    return _list(res.data).map(LifEvent.fromJson).toList();
  }

  Future<LifEvent> event(String code) async {
    final res = await _client.get('/events/$code');
    return LifEvent.fromJson(_obj(res.data));
  }

  Future<PortfolioSummary> portfolio() async {
    final res = await _client.get('/portfolio');
    final body = res.data;
    var items = _list(body);
    // Beberapa versi API membungkus: { data: { holdings: [...] } }
    if (items.isEmpty && body is Map && body['data'] is Map) {
      final d = body['data'] as Map;
      final h = d['holdings'] ?? d['items'] ?? d['portfolios'];
      if (h is List) items = h.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return PortfolioSummary(items.map(Holding.fromJson).toList());
  }

  Future<List<LifTransaction>> transactions() async {
    final res = await _client.get('/transactions');
    return _list(res.data).map(LifTransaction.fromJson).toList();
  }

  /// POST /transactions/subscribe — body sama dengan web demo.
  Future<Map<String, dynamic>> subscribe({
    required int fundId,
    required double amount,
    required String paymentMethod,
  }) async {
    final res = await _client.post('/transactions/subscribe', data: {
      'fund_id': fundId,
      'amount': amount,
      'payment_method': paymentMethod,
    });
    return _obj(res.data);
  }

  /// POST /transactions/redeem — jual unit.
  Future<Map<String, dynamic>> redeem({required int fundId, required double units}) async {
    final res = await _client.post('/transactions/redeem', data: {
      'fund_id': fundId,
      'units': units,
    });
    return _obj(res.data);
  }

  /// GET /me — profil member (role, kyc_status, sid, ...).
  Future<Map<String, dynamic>> me() async {
    final res = await _client.get('/me');
    return _obj(res.data);
  }
}

final productApiProvider = Provider<ProductApi>((ref) {
  return ProductApi(ref.watch(apiClientProvider));
});

final productsProvider = FutureProvider<List<Fund>>((ref) {
  return ref.watch(productApiProvider).products();
});

final productProvider = FutureProvider.family<Fund, int>((ref, id) {
  return ref.watch(productApiProvider).product(id);
});

final navHistoryProvider = FutureProvider.family<NavHistory, int>((ref, id) {
  return ref.watch(productApiProvider).navHistory(id);
});

final articlesProvider = FutureProvider<List<Article>>((ref) {
  return ref.watch(productApiProvider).articles();
});

final articleProvider = FutureProvider.family<Article, String>((ref, slug) {
  return ref.watch(productApiProvider).article(slug);
});

final eventsProvider = FutureProvider<List<LifEvent>>((ref) {
  return ref.watch(productApiProvider).events();
});

final eventProvider = FutureProvider.family<LifEvent, String>((ref, code) {
  return ref.watch(productApiProvider).event(code);
});

final portfolioProvider = FutureProvider.autoDispose<PortfolioSummary>((ref) {
  return ref.watch(productApiProvider).portfolio();
});

final transactionsProvider = FutureProvider.autoDispose<List<LifTransaction>>((ref) {
  return ref.watch(productApiProvider).transactions();
});

final meProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(productApiProvider).me();
});
