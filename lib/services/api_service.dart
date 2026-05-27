import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';

class ApiService {

  final String baseUrl =
      "https://ptberkahkaryamansyur.com/api/bkm_api_mysql";

  // ================= HELPER =================
  dynamic _handleResponse(http.Response response) {

    print("================================");
    print("STATUS CODE: ${response.statusCode}");
    print("RAW RESPONSE:");
    print(response.body);
    print("================================");

    final body = response.body.trim();

    if (response.statusCode != 200) {
      throw Exception(
        "Server error: ${response.statusCode}",
      );
    }

    if (body.isEmpty) {
      throw Exception("Response kosong");
    }

    try {

      return jsonDecode(body);

    } catch (e) {

      throw Exception(
        "JSON tidak valid: $e",
      );
    }
  }

  // ================= LOGIN =================
  Future<Map<String, dynamic>> login(
      String email,
      String password,
      ) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/login.php"),
        body: {
          'email': email.trim(),
          'password': password.trim(),
        },
      );

      return _handleResponse(response);

    } catch (e) {

      return {
        "status": "error",
        "message": "Koneksi gagal: $e",
      };
    }
  }

  // ================= DASHBOARD =================
  Future<Map<String, dynamic>>
  getDashboardSummary() async {

    try {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/get_dashboard_summary.php",
        ),
      );

      final data = _handleResponse(response);

      print("DASHBOARD DATA:");
      print(data);

      // SUPPORT DATA WRAPPER
      final result =
          data['data'] ?? data;

      return {

        "total_admin":
        int.tryParse(
          result["total_admin"]
              .toString(),
        ) ?? 0,

        "total_riwayat_login":
        int.tryParse(
          result["total_riwayat_login"]
              .toString(),
        ) ?? 0,

        "total_booking":
        int.tryParse(
          result["total_booking"]
              .toString(),
        ) ?? 0,
      };

    } catch (e) {

      print("ERROR DASHBOARD:");
      print(e);

      return {
        "total_admin": 0,
        "total_riwayat_login": 0,
        "total_booking": 0,
      };
    }
  }

  // ================= GET USERS =================
  Future<List<UserModel>> getUsers() async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/get_users.php"),
      );

      final data = _handleResponse(response);

      if (data is List) {

        return data
            .map(
              (e) => UserModel.fromJson(e),
        )
            .toList();
      }

      if (data is Map &&
          data.containsKey('data')) {

        return (data['data'] as List)
            .map(
              (e) => UserModel.fromJson(e),
        )
            .toList();
      }

      return [];

    } catch (e) {

      throw Exception(
        "Gagal ambil users: $e",
      );
    }
  }

  // ================= ADD USER =================
  Future<void> addUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {

    final response = await http.post(
      Uri.parse("$baseUrl/add_user.php"),
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password.trim(),
        'role': role.trim(),
      },
    );

    final data =
    _handleResponse(response);

    if (data['status'] != 'success') {

      throw Exception(
        data['message'] ??
            'Gagal tambah user',
      );
    }
  }

  // ================= UPDATE USER =================
  Future<void> updateUser({
    required String id,
    required String name,
    required String email,
    required String role,
    String? password,
  }) async {

    final Map<String, String> body = {

      'id': id.toString(),

      'name': name.trim(),

      'email': email.trim(),

      'role': role.trim(),
    };

    // PASSWORD OPTIONAL
    if (password != null &&
        password.trim().isNotEmpty) {

      body['password'] =
          password.trim();
    }

    print("UPDATE BODY:");
    print(body);

    final response = await http.post(
      Uri.parse(
        "$baseUrl/update_user.php",
      ),
      body: body,
    );

    final data =
    _handleResponse(response);

    if (data['status'] != 'success') {

      throw Exception(
        data['message'] ??
            'Gagal update user',
      );
    }
  }

  // ================= DELETE USER =================
  Future<void> deleteUser(
      String id) async {

    final response = await http.post(
      Uri.parse(
        "$baseUrl/delete_user.php",
      ),
      body: {
        'id': id.toString(),
      },
    );

    final data =
    _handleResponse(response);

    if (data['status'] != 'success') {

      throw Exception(
        data['message'] ??
            'Gagal delete user',
      );
    }
  }

  // ================= LOGIN ATTEMPTS =================
  Future<List<dynamic>>
  getLoginAttempts() async {

    try {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/get_login_attempts.php",
        ),
      );

      final data =
      _handleResponse(response);

      if (data is List) {
        return data;
      }

      if (data is Map &&
          data.containsKey('data')) {

        return data['data'];
      }

      return [];

    } catch (e) {

      throw Exception(
        "Gagal ambil login attempts: $e",
      );
    }
  }

  // ================= UNBLOCK IP =================
  Future<bool> unblockIp(
      String ip) async {

    try {

      final response = await http.post(
        Uri.parse(
          "$baseUrl/unblock_ip.php",
        ),
        body: {
          'ip_address': ip.trim(),
        },
      );

      final data =
      _handleResponse(response);

      return data['success'] == true ||
          data['status'] == 'success';

    } catch (e) {

      throw Exception(
        "Gagal unblock IP: $e",
      );
    }
  }

  // ================= GET BOOKINGS =================
  Future<List<dynamic>>
  getBookings() async {

    try {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/get_bookings.php",
        ),
      );

      final data =
      _handleResponse(response);

      if (data is List) {
        return data;
      }

      if (data is Map &&
          data.containsKey('data')) {

        return data['data'];
      }

      return [];

    } catch (e) {

      throw Exception(
        "Gagal ambil bookings: $e",
      );
    }
  }
}