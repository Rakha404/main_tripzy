import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../core/api_client.dart';

typedef JsonMap = Map<String, dynamic>;

class BureauOperationsService {
  final ApiClient _client = ApiClient();

  String _extractError(
    DioException e, [
    String fallback = 'Gagal memproses permintaan ke server',
  ]) {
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

  List<JsonMap> _extractList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => JsonMap.from(e as Map)).toList();
    }
    if (raw is Map) {
      if (raw['items'] is List) {
        return (raw['items'] as List)
            .map((e) => JsonMap.from(e as Map))
            .toList();
      }
      if (raw['messages'] is List) {
        return (raw['messages'] as List)
            .map((e) => JsonMap.from(e as Map))
            .toList();
      }
    }
    return [];
  }

  Future<MultipartFile> _toMultipartFile(PlatformFile file) async {
    final ext = (file.extension ?? '').toLowerCase();
    final contentType = ext == 'png'
        ? DioMediaType('image', 'png')
        : ext == 'webp'
            ? DioMediaType('image', 'webp')
            : DioMediaType('image', 'jpeg');

    if (kIsWeb || file.bytes != null) {
      return MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
        contentType: contentType,
      );
    }
    return MultipartFile.fromFile(
      file.path!,
      filename: file.name,
      contentType: contentType,
    );
  }

  // ===================== 0. MASTER DATA DROPDOWN =====================

  Future<List<JsonMap>> getDestinations({String? province}) async {
    try {
      final response = await _client.dio.get(
        '/destinations',
        queryParameters: {
          if (province != null && province.isNotEmpty) 'province': province,
        },
      );
      return _extractList(response.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar destinasi');
    }
  }

  Future<List<JsonMap>> getCategories() async {
    try {
      final response = await _client.dio.get('/categories');
      return _extractList(response.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar kategori');
    }
  }

  Future<List<JsonMap>> getVehicleTypes() async {
    try {
      final response = await _client.dio.get('/vehicle-types');
      return _extractList(response.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar tipe kendaraan');
    }
  }

  // ===================== 1. OPEN TRIP BIRO =====================

  Future<List<JsonMap>> getMyTrips({String? status}) async {
    try {
      final res = await _client.dio.get(
        '/bureaus/me/trips',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      return _extractList(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar trip biro');
    }
  }

  Future<JsonMap> getMyTripDetail(String tripId) async {
    try {
      final res = await _client.dio.get('/bureaus/me/trips/$tripId');
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat detail trip');
    }
  }

  Future<JsonMap> createTrip({
    required JsonMap payload,
    List<PlatformFile> gallery = const [],
    List<PlatformFile> rundown = const [],
    List<PlatformFile> vehicle = const [],
    List<PlatformFile> accommodation = const [],
  }) async {
    try {
      final map = <String, dynamic>{
        'data': jsonEncode(payload),
      };

      Future<void> attachFiles(String field, List<PlatformFile> files) async {
        if (files.isEmpty) return;
        final list = <MultipartFile>[];
        for (final f in files) {
          list.add(await _toMultipartFile(f));
        }
        map[field] = list;
      }

      await attachFiles('gallery', gallery);
      await attachFiles('rundown', rundown);
      await attachFiles('vehicle', vehicle);
      await attachFiles('accommodation', accommodation);

      final formData = FormData.fromMap(map);
      final res = await _client.dio.post(
        '/bureaus/me/trips',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal membuat paket trip');
    }
  }

  Future<JsonMap> updateTrip({
    required String tripId,
    required JsonMap payload,
  }) async {
    try {
      final cleanPayload = JsonMap.from(payload)..remove('status');
      final res = await _client.dio.patch(
        '/bureaus/me/trips/$tripId',
        data: cleanPayload,
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memperbarui paket trip');
    }
  }

  Future<void> addTripImages({
    required String tripId,
    required String imageType, // GALLERY | RUNDOWN | VEHICLE | ACCOMMODATION
    required List<PlatformFile> files,
  }) async {
    if (files.isEmpty) return;
    try {
      final list = <MultipartFile>[];
      for (final f in files) {
        list.add(await _toMultipartFile(f));
      }
      final formData = FormData.fromMap({
        'imageType': imageType,
        'files': list,
      });
      await _client.dio.post(
        '/bureaus/me/trips/$tripId/images',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengunggah foto $imageType');
    }
  }

  Future<void> removeTripImage({
    required String tripId,
    required String imageId,
  }) async {
    try {
      await _client.dio.delete('/bureaus/me/trips/$tripId/images/$imageId');
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal menghapus foto trip');
    }
  }

  Future<JsonMap> publishTrip(String tripId) async {
    try {
      final res = await _client.dio.patch('/bureaus/me/trips/$tripId/publish');
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal menerbitkan trip');
    }
  }

  Future<JsonMap> closeTrip(String tripId) async {
    try {
      final res = await _client.dio.patch('/bureaus/me/trips/$tripId/close');
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal menutup pendaftaran trip');
    }
  }

  Future<JsonMap> cancelTrip(String tripId) async {
    try {
      final res = await _client.dio.patch('/bureaus/me/trips/$tripId/cancel');
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal membatalkan trip');
    }
  }

  // ===================== 2. REQUEST TRIP MASUK & PENAWARAN BIRO =====================

  Future<List<JsonMap>> getIncomingTripRequests({String? status}) async {
    try {
      final res = await _client.dio.get(
        '/bureaus/me/trip-requests',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      return _extractList(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat permintaan trip');
    }
  }

  Future<List<JsonMap>> getMyOffers({String? status}) async {
    try {
      final res = await _client.dio.get(
        '/bureaus/me/offers',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      return _extractList(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar penawaran');
    }
  }

  Future<JsonMap> sendTripOffer({
    required String requestId,
    required String vehicleTypeId,
    required num pricePerPerson,
    required List<String> facilities,
    required String description,
    required String contactName,
    required String contactPhone,
    PlatformFile? rundownFile,
  }) async {
    try {
      final res = await _client.dio.post(
        '/bureaus/me/trip-requests/$requestId/offers',
        data: {
          'vehicleTypeId': vehicleTypeId,
          'pricePerPerson': pricePerPerson,
          'facilities': facilities,
          'description': description,
          'contactName': contactName,
          'contactPhone': contactPhone,
        },
      );

      final created = JsonMap.from(res.data['data']);
      final offerId = created['id']?.toString();

      if (rundownFile != null && offerId != null && offerId.isNotEmpty) {
        await uploadOfferRundown(offerId: offerId, file: rundownFile);
      }

      return created;
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengirim penawaran trip');
    }
  }

  Future<JsonMap> uploadOfferRundown({
    required String offerId,
    required PlatformFile file,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await _toMultipartFile(file),
      });
      final res = await _client.dio.post(
        '/bureaus/me/offers/$offerId/rundown',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengunggah gambar rundown');
    }
  }

  Future<void> withdrawOffer(String offerId) async {
    try {
      await _client.dio.patch('/bureaus/me/offers/$offerId/withdraw');
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal menarik penawaran');
    }
  }

  // ===================== 3. CHAT DENGAN WISATAWAN (/conversations) =====================

  Future<List<JsonMap>> getChatRooms() async {
    try {
      final res = await _client.dio.get('/conversations');
      return _extractList(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat daftar percakapan');
    }
  }

  Future<List<JsonMap>> getRoomMessages(
    String conversationId, {
    String? before,
    int limit = 50,
  }) async {
    try {
      final res = await _client.dio.get(
        '/conversations/$conversationId/messages',
        queryParameters: {
          if (before != null && before.isNotEmpty) 'before': before,
          'limit': limit,
        },
      );
      return _extractList(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat isi percakapan');
    }
  }

  Future<JsonMap> sendMessage(String conversationId, String body) async {
    try {
      final res = await _client.dio.post(
        '/conversations/$conversationId/messages',
        data: {'body': body},
      );
      return JsonMap.from(res.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengirim pesan');
    }
  }

  Future<void> markConversationRead(String conversationId) async {
    try {
      await _client.dio.patch('/conversations/$conversationId/read');
    } on DioException catch (_) {}
  }

  // ===================== 4. PESERTA, CHECK-IN & BROADCAST TRIP =====================

  Future<List<JsonMap>> getTripParticipants(String tripId) async {
    try {
      final res = await _client.dio.get('/bureaus/me/trips/$tripId/participants');
      return _extractList(res.data['data']);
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
        '/bureaus/me/trips/$tripId/broadcast',
        data: {'message': message},
      );
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<void> deleteDraftTrip(String tripId) async {
    try {
      await _client.dio.delete('/bureaus/me/trips/$tripId');
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal menghapus draft trip');
    }
  }
}