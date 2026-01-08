import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../model/review_model.dart';

class ReviewProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Review> _reviews = [];
  bool _isLoading = false;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;

  // Load Review saat buka halaman detail
  Future<void> fetchReviews(int productId) async {
    _isLoading = true;
    // notifyListeners(); // Opsional: matikan ini jika tidak ingin loading screen penuh

    try {
      _reviews = await _apiService.getReviews(productId);
    } catch (e) {
      print("Error fetch review: $e");
      _reviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tambah Review
Future<bool> submitReview(int productId, String reviewText, int rating) async {
    _isLoading = true;
    notifyListeners();

    try {
      bool success = await _apiService.addReview(productId, reviewText, rating);
      
      if (success) {
        // Refresh data agar review baru muncul
        await fetchReviews(productId);
        
        // PENTING: Matikan loading SEBELUM return true
        _isLoading = false; 
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Error submit review: $e");
    }

    // Jika gagal atau error
    _isLoading = false;
    notifyListeners();
    return false;
  }
}