import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.63:5001/api';

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['data']['token']);
        await prefs.setString('role', data['data']['user']['role']);
        await prefs.setString('nama', data['data']['user']['nama']);
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print("ERROR LOGIN: $e");
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<String?> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  static Future<String?> getNama() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('nama');
  }

  static Future<List<dynamic>> getProduk() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/produk'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      print("ERROR GET PRODUK: $e");
      return [];
    }
  }

  static Future<Map<String, dynamic>> createPesanan(
    List<Map<String, dynamic>> items,
  ) async {
    try {
      String? token = await getToken();

      final response = await http.post(
        Uri.parse('$baseUrl/pesanan'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'items': items}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print("ERROR CHECKOUT: $e");
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

  static Future<List<dynamic>> getPesanan() async {
    try {
      String? token = await getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/pesanan'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      }
      return [];
    } catch (e) {
      print("ERROR GET PESANAN: $e");
      return [];
    }
  }

  static Future<Map<String, dynamic>> uploadBuktiBayar(
    int pesananId,
    String filePath,
  ) async {
    try {
      String? token = await getToken();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/pesanan/$pesananId/bukti-bayar'),
      );
      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        await http.MultipartFile.fromPath('bukti_bayar', filePath),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'bukti bayar berhasil diupload'};
      } else {
        return {'success': false, 'message': 'gagal upload bukti bayar'};
      }
    } catch (e) {
      print("ERROR UPLOAD BUKTI: $e");
      return {'success': false, 'message': 'error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateStatusPesanan(
    int id,
    String status,
  ) async {
    try {
      String? token = await getToken();
      final response = await http.put(
        Uri.parse('$baseUrl/pesanan/$id/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'status diperbarui'};
      }
      return {'success': false, 'message': 'gagal update'};
    } catch (e) {
      print("ERROR UPDATE STATUS: $e");
      return {'success': false, 'message': 'error'};
    }
  }

    static Future<Map<String, dynamic>> register(
    String nama,
    String email,
    String password,
    String no_hp,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': nama,
          'email': email,
          'password': password,
          'no_hp': no_hp,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print("ERROR REGISTER: $e");
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

    static Future<Map<String, dynamic>> tambahProduk({
    required String kategoriId,
    required String nama,
    required String harga,
    required String stok,
    required String satuan,
    required String deskripsi,
    required String filePath,
  }) async {
    try {
      String? token = await getToken();
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/produk'));
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['kategori_id'] = kategoriId;
      request.fields['nama'] = nama;
      request.fields['harga'] = harga;
      request.fields['stok'] = stok;
      request.fields['satuan'] = satuan;
      request.fields['deskripsi'] = deskripsi;

      if (filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('foto', filePath));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'gagal menambah produk',
        };
      }
    } catch (e) {
      print("ERROR TAMBAH PRODUK: $e");
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

    static Future<Map<String, dynamic>> hapusProduk(int id) async {
    try {
      String? token = await getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl/produk/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message']};
    } catch (e) {
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

  static Future<Map<String, dynamic>> editProduk({
    required int id,
    required String kategoriId,
    required String nama,
    required String harga,
    required String stok,
    required String satuan,
    required String deskripsi,
    String? filePath, // Boleh null kalau tidak ganti gambar
  }) async {
    try {
      String? token = await getToken();
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/produk/$id'),
      );
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['kategori_id'] = kategoriId;
      request.fields['nama'] = nama;
      request.fields['harga'] = harga;
      request.fields['stok'] = stok;
      request.fields['satuan'] = satuan;
      request.fields['deskripsi'] = deskripsi;

      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('foto', filePath));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message']};
    } catch (e) {
      return {'success': false, 'message': 'gagal terhubung ke server'};
    }
  }

}
