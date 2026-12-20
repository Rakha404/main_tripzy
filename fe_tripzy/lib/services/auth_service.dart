import 'package:dio/dio.dart';

import '../core/api_client.dart';

typedef JsonMap = Map<String, dynamic>;

class AuthService {
  final ApiClient _client = ApiClient();

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      await _client.dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'confirmPassword': confirmPassword,
        },
      );
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mendaftar akun');
    }
  }

  Future<JsonMap> login(String email, String password) async {
    try {
      final response = await _client.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = JsonMap.from(response.data['data']);
      await _client.saveTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
      );
      return data;
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal login');
    }
  }

  Future<String> forgotPassword(String email) async {
    try {
      final res = await _client.dio.post(
        '/auth/forgot-password',
        data: {'email': email.trim().toLowerCase()},
      );
      return res.data['message']?.toString() ??
          'Jika email terdaftar, kode OTP telah dikirim ke email Anda.';
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengirim kode OTP');
    }
  }

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      final res = await _client.dio.patch(
        '/auth/reset-password',
        data: {
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
      );
      return res.data['message']?.toString() ??
          'Kata sandi berhasil diperbarui. Silakan login kembali.';
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengatur ulang kata sandi');
    }
  }

  Future<String> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      final res = await _client.dio.patch(
        '/auth/change-password',
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
      );
      return res.data['message']?.toString() ??
          'Password berhasil diubah. Silakan login kembali.';
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal mengganti password');
    }
  }

  Future<JsonMap> getMe() async {
    try {
      final response = await _client.dio.get('/users/me');
      return JsonMap.from(response.data['data']);
    } on DioException catch (e) {
      throw _extractError(e, 'Gagal memuat profil pengguna');
    }
  }

  Future<JsonMap?> getMyBureau() async {
    try {
      final response = await _client.dio.get('/bureaus/me');
      if (response.data['data'] == null) return null;
      return JsonMap.from(response.data['data']);
    } on DioException catch (e) {
      if (e.response?.statusCode == 403 || e.response?.statusCode == 404) {
        return null;
      }
      throw _extractError(e, 'Gagal memuat data biro');
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _client.storage.read(key: 'refreshToken');
      if (refreshToken != null) {
        await _client.dio.post(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Tetap hapus token lokal meskipun request gagal
    } finally {
      await _client.clearTokens();
    }
  }

  String _extractError(
    DioException e, [
    String fallback = 'Terjadi kesalahan koneksi ke server',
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
}