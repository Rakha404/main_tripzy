import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../core/api_client.dart';

typedef JsonMap = Map<String, dynamic>;

class BureauService {
  final ApiClient _client = ApiClient();

  Future<MultipartFile> _toMultipartFile(PlatformFile file) async {
    final ext = (file.extension ?? '').toLowerCase();
    final contentType = ext == 'pdf'
        ? DioMediaType('application', 'pdf')
        : ext == 'png'
            ? DioMediaType('image', 'png')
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

  Future<JsonMap> applyBureau({
    required String companyName,
    required String companyPhone,
    required String address,
    required String city,
    required String description,
    required PlatformFile nibFile,
    required PlatformFile npwpFile,
    required PlatformFile picKtpFile,
    required PlatformFile siupFile,
  }) async {
    try {
      final formData = FormData.fromMap({
        'companyName': companyName,
        'companyPhone': companyPhone,
        'address': address,
        'city': city,
        if (description.isNotEmpty) 'description': description,
        'nibDocument': await _toMultipartFile(nibFile),
        'npwpDocument': await _toMultipartFile(npwpFile),
        'picKtpDocument': await _toMultipartFile(picKtpFile),
        'siupDocument': await _toMultipartFile(siupFile),
      });

      final response = await _client.dio.post(
        '/bureaus/apply',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      return JsonMap.from(response.data['data']);
    } on DioException catch (e) {
      final resData = e.response?.data;
      if (resData is Map) {
        final errors = resData['errors'];
        if (errors is List && errors.isNotEmpty) {
          throw errors
              .map((item) => item is Map ? item['message'] : item.toString())
              .join(', ');
        }
        final msg = resData['message'];
        if (msg is List) throw msg.join(', ');
        if (msg is String) throw msg;
      }
      throw 'Gagal mengirim pengajuan mitra biro';
    }
  }
}