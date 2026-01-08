import 'dart:convert';
import 'package:ecommerce_flutter/model/cart.dart';
import 'package:ecommerce_flutter/model/review_model.dart';
import 'package:ecommerce_flutter/model/user_model.dart';
import 'package:http/http.dart' as http;
import '../model/product_model.dart';

class ApiService {
  static const String _baseUrlProduct = 'http://10.211.61.246:3000/products';
  static const String _baseUrlCart = "http://10.211.61.246:8000";
  static const String _baseUrlAuth = "http://10.211.61.246:4000";
  static const String _baseUrlReview = "http://10.211.61.246:5002";

  // GET ALL
  Future<List<Product>> fetchProducts() async {
    final res = await http.get(Uri.parse(_baseUrlProduct));
    if (res.statusCode == 200) {
      final data = json.decode(res.body)['data'] as List;
      return data.map((e) => Product.fromJson(e)).toList();
    }
    throw Exception('Gagal ambil produk');
  }

  // GET DETAIL
  Future<Product> fetchDetail(int id) async {
    final res = await http.get(Uri.parse('$_baseUrlProduct/$id'));
    if (res.statusCode == 200) {
      return Product.fromJson(json.decode(res.body)['data']);
    }
    throw Exception('Produk tidak ditemukan');
  }

  // ADD
  Future<bool> addProduct(String name, double price, String desc) async {
    final res = await http.post(
      Uri.parse(_baseUrlProduct),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'price': price, 'description': desc}),
    );
    return res.statusCode == 200;
  }

  // UPDATE
  Future<bool> updateProduct(
    int id,
    String name,
    double price,
    String desc,
  ) async {
    final res = await http.put(
      Uri.parse('$_baseUrlProduct/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'price': price, 'description': desc}),
    );
    return res.statusCode == 200;
  }

  // DELETE
  Future<bool> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse('$_baseUrlProduct/$id'));
    return res.statusCode == 200;
  }

  // 1. Ambil Data Keranjang
  Future<Cart> getCart() async {
    final response = await http.get(Uri.parse('$_baseUrlCart/carts'));

    if (response.statusCode == 200) {
      return Cart.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal load cart');
    }
  }

  // 2. Tambah ke Keranjang
  Future<bool> addToCart(
    int productId,
    String name,
    double price,
    String imageUrl,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrlCart/carts'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "product_id": productId,
        "name": name,
        "price": price,
        "quantity": 1,
        "image_url": imageUrl,
      }),
    );

    return response.statusCode == 200;
  }

  // 3. Hapus Item dari Keranjang
  Future<bool> deleteCartItem(int productId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrlCart/carts/$productId'),
    );
    return response.statusCode == 200;
  }

  // 1. REGISTER
  Future<bool> register(String name, String email, String password, String role) async {
    final response = await http.post(
      Uri.parse('$_baseUrlAuth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password, // Kirim password mentah sesuai backend
        'role': role,
      }),
    );

    if (response.statusCode == 201) {
      return true;
    } else {
      // Ambil pesan error dari backend jika ada
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Gagal Register');
    }
  }

  // 2. LOGIN
  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrlAuth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Backend mengirim format: { "message": "...", "user": { ... } }
      return User.fromJson(data['user']);
    } else {
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Gagal Login');
    }
  }

  // 1. Ambil Review
  // 1. Ambil Review (DIPERBAIKI)
  Future<List<Review>> getReviews(int productId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrlReview/reviews/$productId'));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        // CEK DULU: Apakah key 'data' ada dan berbentuk List?
        if (jsonResponse['data'] != null && jsonResponse['data'] is List) {
          final data = jsonResponse['data'] as List;
          return data.map((e) => Review.fromJson(e)).toList();
        }
      }
    } catch (e) {
      print("Error koneksi ke Review Service: $e");
    }
    return []; // Return list kosong jika error/gagal, JANGAN biarkan crash
  }

  // 2. Kirim Review Baru
  Future<bool> addReview(int productId, String review, int rating) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrlReview/review'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "product_id": productId,
          "review": review,
          "rating": rating
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error kirim review: $e");
      return false;
    }
  }
}
