import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../model/cart.dart';

class CartProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Cart? _cart;
  bool _isLoading = false;

  Cart? get cart => _cart;
  bool get isLoading => _isLoading;

  // Function ambil data cart
  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      _cart = await _apiService.getCart();
    } catch (e) {
      print("Error fetch cart: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Function tambah item
  Future<void> addItem(int productId, String name, double price, String imageUrl) async {
    bool success = await _apiService.addToCart(productId, name, price, imageUrl);
    if (success) {
      // Refresh data cart setelah berhasil nambah
      await fetchCart(); 
    }
  }

  // Function Hapus Item
  Future<void> removeItem(int productId) async {
    bool success = await _apiService.deleteCartItem(productId);
    if (success) {
      await fetchCart(); // Refresh data setelah dihapus
    }
  }
}