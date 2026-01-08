import 'package:ecommerce_flutter/api/api_service.dart';
import 'package:ecommerce_flutter/model/product_model.dart'; // Pastikan ini sesuai
import 'package:flutter/material.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product; // Ganti tipe data ke ProductModel
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>(); // Kunci untuk validasi
  final nameC = TextEditingController();
  final priceC = TextEditingController();
  final descC = TextEditingController();
  final api = ApiService();
  
  bool _isLoading = false; // Status loading

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      nameC.text = widget.product!.name;
      priceC.text = widget.product!.price.toString();
      descC.text = widget.product!.description ?? '';
    }
  }

  @override
  void dispose() {
    nameC.dispose();
    priceC.dispose();
    descC.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    // 1. Cek validasi form
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final double price = double.parse(priceC.text);
      bool ok;

      if (widget.product == null) {
        // Mode Tambah
        ok = await api.addProduct(
          nameC.text,
          price,
          descC.text,
        );
      } else {
        // Mode Edit (Pastikan ID dikonversi ke string/int sesuai API Anda)
        ok = await api.updateProduct(
          widget.product!.id, 
          nameC.text,
          price,
          descC.text,
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);
        if (ok) {
          Navigator.pop(context, true); // Kembali & refresh list
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menyimpan data')),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Input Nama ---
              _buildInputLabel("Nama Produk"),
              TextFormField(
                controller: nameC,
                decoration: _inputDecoration("Contoh: Sepatu Nike", Icons.shopping_bag_outlined),
                validator: (value) => value!.isEmpty ? 'Nama harus diisi' : null,
              ),
              const SizedBox(height: 20),

              // --- Input Harga ---
              _buildInputLabel("Harga (IDR)"),
              TextFormField(
                controller: priceC,
                keyboardType: TextInputType.number, // Keyboard angka
                decoration: _inputDecoration("Contoh: 150000", Icons.attach_money),
                validator: (value) {
                  if (value!.isEmpty) return 'Harga harus diisi';
                  if (double.tryParse(value) == null) return 'Harga harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Input Deskripsi ---
              _buildInputLabel("Deskripsi"),
              TextFormField(
                controller: descC,
                maxLines: 4, // Input area lebih besar
                decoration: _inputDecoration("Jelaskan detail produk...", Icons.description_outlined),
                validator: (value) => value!.isEmpty ? 'Deskripsi harus diisi' : null,
              ),
              const SizedBox(height: 30),

              // --- Tombol Simpan ---
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24, 
                          width: 24, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                        )
                      : const Text(
                          'Simpan Produk',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk Label
  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
      ),
    );
  }

  // Helper untuk Style Input Field
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    );
  }
}