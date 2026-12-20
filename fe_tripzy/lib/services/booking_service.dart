import 'dart:convert';
import 'package:http/http.dart' as http;

import 'trip_service.dart';

typedef JsonMap = Map<String, dynamic>;
typedef StringMap = Map<String, String>;
typedef JsonList = List<JsonMap>;

class BookingService {
  // Samakan dengan baseUrl di trip_service.dart / api_config.dart
  static const String baseUrl = 'http://10.0.2.2:3000';

  final TripService _tripService = TripService();

  Future<StringMap> _jsonHeaders() async {
    final headers = await _tripService.getAuthHeaders();
    return {
      'Content-Type': 'application/json',
      ...headers,
    };
  }

  String _extractError(http.Response res, String fallback) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        final msg = decoded['message'];
        if (msg is List && msg.isNotEmpty) return msg.join('\n');
        if (msg is String && msg.isNotEmpty) return msg;
      }
    } catch (_) {}
    return fallback;
  }

  JsonMap _unwrapMap(dynamic decoded) {
    if (decoded is Map) {
      final data = decoded['data'];
      if (data is Map) return JsonMap.from(data);
      return JsonMap.from(decoded);
    }
    return JsonMap();
  }

  JsonList _unwrapList(dynamic decoded) {
    dynamic list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map) {
      final data = decoded['data'];
      if (data is List) {
        list = data;
      } else if (data is Map && data['items'] is List) {
        list = data['items'];
      } else if (decoded['items'] is List) {
        list = decoded['items'];
      }
    }
    if (list is List) {
      return list
          .where((e) => e is Map)
          .map((e) => JsonMap.from(e as Map))
          .toList();
    }
    return [];
  }

  /// POST /bookings
  Future<JsonMap> createBooking({
    required String tripId,
    required int participantCount,
    String? pickupPointId,
    String? notes,
    JsonList? passengers,
  }) async {
    final body = JsonMap();
    body['tripId'] = tripId;
    body['participantCount'] = participantCount;
    if (pickupPointId != null && pickupPointId.isNotEmpty) {
      body['pickupPointId'] = pickupPointId;
    }
    if (notes != null && notes.trim().isNotEmpty) {
      body['notes'] = notes.trim();
    }
    if (passengers != null && passengers.isNotEmpty) {
      body['passengers'] = passengers;
    }

    final res = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: await _jsonHeaders(),
      body: jsonEncode(body),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(res, 'Gagal membuat pesanan (${res.statusCode})'),
    );
  }

  /// GET /bookings?tab=WAITING|ACTIVE|DONE|CANCELLED
  Future<JsonList> getMyBookings({String? tab}) async {
    final query = StringMap();
    if (tab != null && tab.isNotEmpty) {
      query['tab'] = tab;
    }
    final uri = Uri.parse('$baseUrl/bookings').replace(
      queryParameters: query.isEmpty ? null : query,
    );

    final res = await http.get(uri, headers: await _jsonHeaders());

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapList(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(res, 'Gagal memuat pesanan (${res.statusCode})'),
    );
  }

  /// GET /bookings/:id
  Future<JsonMap> getBookingDetail(String bookingId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/bookings/$bookingId'),
      headers: await _jsonHeaders(),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(res, 'Gagal memuat detail pesanan (${res.statusCode})'),
    );
  }

  /// GET /bookings/:id/cancel-preview
  Future<JsonMap> getCancelPreview(String bookingId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/bookings/$bookingId/cancel-preview'),
      headers: await _jsonHeaders(),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(
        res,
        'Gagal memuat info pembatalan (${res.statusCode})',
      ),
    );
  }

  /// PATCH /bookings/:id/cancel
  Future<JsonMap> cancelBooking(
    String bookingId, {
    String? reason,
    String? refundAccount,
  }) async {
    final body = JsonMap();
    if (reason != null && reason.trim().isNotEmpty) {
      body['reason'] = reason.trim();
    }
    if (refundAccount != null && refundAccount.trim().isNotEmpty) {
      body['refundAccount'] = refundAccount.trim();
    }

    final res = await http.patch(
      Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
      headers: await _jsonHeaders(),
      body: jsonEncode(body),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(res, 'Gagal membatalkan pesanan (${res.statusCode})'),
    );
  }

  /// POST /bookings/:id/payment
  Future<JsonMap> createPayment(String bookingId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/bookings/$bookingId/payment'),
      headers: await _jsonHeaders(),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(res, 'Gagal membuat pembayaran (${res.statusCode})'),
    );
  }

  /// GET /bookings/:id/payment-status
  Future<JsonMap> getPaymentStatus(String bookingId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/bookings/$bookingId/payment-status'),
      headers: await _jsonHeaders(),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _unwrapMap(jsonDecode(res.body));
    }
    throw Exception(
      _extractError(
        res,
        'Gagal memeriksa status pembayaran (${res.statusCode})',
      ),
    );
  }
}