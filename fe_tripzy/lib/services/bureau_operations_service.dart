import 'package:dio/dio.dart';
import '../core/api_client.dart';

typedef JsonMap = Map<String, dynamic>;

class BureauOperationsService {
  final ApiClient _client = ApiClient();

  // --- 1. OPEN TRIP BIRO ---
  Future<List<JsonMap>> getMyTrips() async {
    try {
      final res = await _client.dio.get('/trips/my-trips');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => JsonMap.from(e)).toList();
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<JsonMap> createTrip({
    required String title,
    required String destination,
    required String description,
    required int price,
    required int quota,
    required String startDate,
    required String endDate,
    required String meetingPoint,
  }) async {
    try {
      final res = await _client.dio.post(
        '/trips',
        data: {
          'title': title,
          'destination': destination,
          'description': description,
          'price': price,
          'quota': quota,
          'startDate': startDate,
          'endDate': endDate,
          'meetingPoint': meetingPoint,
        },
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  // --- 2. REQUEST TRIP MASUK & PENAWARAN BIRO ---
  Future<List<JsonMap>> getIncomingTripRequests() async {
    try {
      final res = await _client.dio.get('/trip-requests');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => JsonMap.from(e)).toList();
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<JsonMap> sendTripOffer({
    required String requestId,
    required int offeredPrice,
    required String message,
    String? tripId,
  }) async {
    try {
      final res = await _client.dio.post(
        '/trip-requests/$requestId/offers',
        data: {
          'offeredPrice': offeredPrice,
          'message': message,
          if (tripId != null && tripId.isNotEmpty) 'tripId': tripId,
        },
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  // --- 3. CHAT DENGAN WISATAWAN ---
  Future<List<JsonMap>> getChatRooms() async {
    try {
      final res = await _client.dio.get('/chat/rooms');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => JsonMap.from(e)).toList();
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<List<JsonMap>> getRoomMessages(String roomId) async {
    try {
      final res = await _client.dio.get('/chat/rooms/$roomId/messages');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => JsonMap.from(e)).toList();
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<JsonMap> sendMessage(String roomId, String content) async {
    try {
      final res = await _client.dio.post(
        '/chat/rooms/$roomId/messages',
        data: {'content': content},
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  String _extractError(DioException e) {
    final msg = e.response?.data?['message'];
    if (msg is List) return msg.join(', ');
    if (msg is String) return msg;
    return 'Gagal memproses permintaan ke server';
  }

  // --- 4. PESERTA, CHECK-IN & BROADCAST TRIP ---
  Future<List<JsonMap>> getTripParticipants(String tripId) async {
    try {
      final res = await _client.dio.get('/trips/$tripId/participants');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => JsonMap.from(e)).toList();
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<void> checkInParticipant({
    required String bookingId,
    required String participantId,
  }) async {
    try {
      await _client.dio.patch(
        '/bookings/$bookingId/participants/$participantId/check-in',
      );
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<void> sendTripBroadcast({
    required String tripId,
    required String message,
  }) async {
    try {
      await _client.dio.post(
        '/trips/$tripId/broadcast',
        data: {'message': message},
      );
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }
}

