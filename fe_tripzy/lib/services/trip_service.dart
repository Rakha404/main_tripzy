import 'package:dio/dio.dart';
import '../core/api_client.dart';

typedef JsonMap = Map<String, dynamic>;

class TripService {
  final ApiClient _client = ApiClient();

  String get baseUrl => _client.dio.options.baseUrl;

  Future<Map<String, String>> getAuthHeaders() async {
    final token = await _client.storage.read(key: 'accessToken');
    if (token == null || token.isEmpty) return {};
    return {'Authorization': 'Bearer $token'};
  }

  String imageUrl(String tripId, String imageId) {
    return '$baseUrl/trips/$tripId/images/$imageId';
  }

  Future<JsonMap> getTrips({
    String? search,
    String? destinationId,
    String? province,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? dateFrom,
    String? dateTo,
    String sort = 'NEWEST', // NEWEST | OLDEST | CHEAPEST
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sort': sort,
      };
      if (search != null && search.trim().isNotEmpty) {
        params['search'] = search.trim();
      }
      if (destinationId != null && destinationId.isNotEmpty) {
        params['destinationId'] = destinationId;
      }
      if (province != null && province.trim().isNotEmpty) {
        params['province'] = province.trim();
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        params['categoryId'] = categoryId;
      }
      if (minPrice != null) params['minPrice'] = minPrice;
      if (maxPrice != null) params['maxPrice'] = maxPrice;
      if (dateFrom != null && dateFrom.isNotEmpty) params['dateFrom'] = dateFrom;
      if (dateTo != null && dateTo.isNotEmpty) params['dateTo'] = dateTo;

      final res = await _client.dio.get('/trips', queryParameters: params);
      final data = res.data['data'];
      if (data is Map) return JsonMap.from(data);
      return {'items': data is List ? data : [], 'total': 0};
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar trip');
    }
  }

  Future<JsonMap> getTripDetail(String tripId) async {
    try {
      final res = await _client.dio.get('/trips/$tripId');
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat detail trip');
    }
  }

  Future<List<dynamic>> getRecommendations({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final res = await _client.dio.get(
        '/trips/recommendations',
        queryParameters: queryParameters,
      );
      final data = res.data['data'];
      if (data is List) return data;
      if (data is Map && data['items'] is List) return data['items'];
      return [];
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat rekomendasi trip');
    }
  }

  String _extractError(DioException e, String fallback) {
    final resData = e.response?.data;
    if (resData is Map) {
      final errors = resData['errors'];
      if (errors is List && errors.isNotEmpty) {
        return errors
            .map((item) => item is Map ? item['message'] : item.toString())
            .join(', ');
      }
      final msg = resData['message'];
      if (msg is List) return msg.join(', ');
      if (msg is String) return msg;
    }
    return fallback;
  }
}