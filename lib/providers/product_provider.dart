import 'package:flutter/material.dart';
import '../model/product_model.dart';
import '../api/api_service.dart';

class ProductProvider extends ChangeNotifier {
  final api = ApiService();

  List<Product> products = [];
  bool loading = false;

  Future<void> loadProducts() async {
    loading = true;
    notifyListeners();

    products = await api.fetchProducts();

    loading = false;
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await api.deleteProduct(id);
    await loadProducts();
  }
}
