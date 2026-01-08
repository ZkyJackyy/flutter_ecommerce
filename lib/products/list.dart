import 'package:ecommerce_flutter/cart/cart_screen.dart';
import 'package:ecommerce_flutter/products/detail.dart';
import 'package:ecommerce_flutter/products/produk_from_screen.dart';
import 'package:ecommerce_flutter/providers/cart_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../model/product_model.dart'; // Pastikan nama class di sini ProductModel

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    // Best practice: Load data setelah frame layout selesai
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
      context.read<CartProvider>().fetchCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor:
          Colors.grey[100], // Latar belakang abu muda agar Card terlihat timbul
      appBar: AppBar(
        title: const Text(
          'Daftar Produk',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5, // Bayangan tipis di AppBar
        iconTheme: const IconThemeData(color: Colors.black87),
        // --- TAMBAHAN ACTION DI SINI ---
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {
                  // Pindah ke Halaman Cart
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => const CartScreen())
                  );
                },
              ),
              // Badge Merah (Jumlah Item) - Opsional biar keren
              Positioned(
                right: 5,
                top: 5,
                child: Consumer<CartProvider>(
                  builder: (context, cartProv, child) {
                    if (cartProv.cart == null || cartProv.cart!.items.isEmpty) {
                      return const SizedBox();
                    }
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        // Hitung total quantity
                        cartProv.cart!.items.fold<int>(0, (sum, item) => sum + item.quantity).toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    );
                  },
                ),
              )
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
          if (res == true && mounted) prov.loadProducts();
        },
      ),
      body:
          prov.loading
              ? const Center(child: CircularProgressIndicator())
              : prov.products.isEmpty
              ? _buildEmptyState() // Tampilan jika data kosong
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: prov.products.length,
                itemBuilder: (c, i) {
                  final p = prov.products[i];
                  return _buildProductCard(context, p, prov);
                },
              ),
    );
  }

  // --- WIDGET KARTU PRODUK ---
  Widget _buildProductCard(
    BuildContext context,
    Product p,
    ProductProvider prov,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: p),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // 1. Placeholder Gambar (Kotak Biru)
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(width: 15),

                // 2. Info Produk
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${p.price}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Tombol Aksi (Edit & Hapus)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.add_shopping_cart,
                        color: Colors.green,
                      ),
                      onPressed: () {
                        // Panggil CartProvider
                        context.read<CartProvider>().addItem(
                          p.id,
                          p.name,
                          double.tryParse(p.price.toString()) ?? 0,
                          "https://via.placeholder.com/150", // Gambar dummy sementara
                        );

                        // Tampilkan Notifikasi
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${p.name} masuk keranjang!"),
                            duration: const Duration(seconds: 1),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                      onPressed: () async {
                        final res = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductFormScreen(product: p),
                          ),
                        );
                        if (res == true && mounted) prov.loadProducts();
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => _showDeleteConfirm(context, prov, p),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- TAMPILAN KOSONG (EMPTY STATE) ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "Belum ada produk",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  // --- DIALOG KONFIRMASI HAPUS ---
  void _showDeleteConfirm(
    BuildContext context,
    ProductProvider prov,
    Product p,
  ) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Hapus Produk"),
            content: Text("Yakin ingin menghapus '${p.name}'?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Batal",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () {
                  // Pastikan ID dikirim sebagai String jika provider memintanya
                  prov.delete(p.id);
                  Navigator.pop(ctx);
                },
                child: const Text("Hapus"),
              ),
            ],
          ),
    );
  }
}
