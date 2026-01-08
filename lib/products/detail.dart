import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/product_model.dart';
import '../providers/review_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Load review aman menggunakan addPostFrameCallback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().fetchReviews(widget.product.id);
    });
  }

  // ==========================================
  // FUNGSI MENAMPILKAN FORM REVIEW (PERBAIKAN LENGKAP)
  // ==========================================
  void _showAddReviewDialog() {
    final reviewCtrl = TextEditingController();
    int selectedRating = 5; // Default bintang 5

    showDialog(
      context: context,
      barrierDismissible:
          false, // User harus klik tombol untuk keluar (opsional)
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Center(child: Text("Beri Ulasan")),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Rating Produk:"),
                  const SizedBox(height: 10),

                  // --- PERBAIKAN TAMPILAN (Agar tidak Overflow) ---
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:
                          List.generate(5, (index) {
                                return IconButton(
                                  padding:
                                      EdgeInsets
                                          .zero, // Hilangkan padding default
                                  constraints:
                                      const BoxConstraints(), // Perkecil area sentuh
                                  icon: Icon(
                                    index < selectedRating
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                    size: 40,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedRating = index + 1;
                                    });
                                  },
                                );
                              })
                              // Memberi sedikit jarak antar bintang
                              .expand(
                                (widget) => [widget, const SizedBox(width: 5)],
                              )
                              .take(9)
                              .toList(),
                    ),
                  ),

                  // ------------------------------------------------
                  const SizedBox(height: 15),
                  TextField(
                    controller: reviewCtrl,
                    decoration: const InputDecoration(
                      hintText: "Tulis pengalamanmu...",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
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
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    // 1. Validasi Input (Tambahkan trim() agar spasi kosong tidak dianggap isi)
                    if (reviewCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Ulasan tidak boleh kosong"),
                          duration: Duration(seconds: 1),
                        ),
                      );
                      return;
                    }

                    // 2. Simpan referensi Navigator & Messenger SEBELUM proses async
                    // Ini trik agar aplikasi tidak bingung "context" mana yang dipakai setelah loading selesai
                    final navigator = Navigator.of(ctx); // Context milik Dialog
                    final messenger = ScaffoldMessenger.of(
                      context,
                    ); // Context milik Halaman Utama
                    final provider =
                        context.read<ReviewProvider>(); // Simpan provider

                    // 3. Tutup dialog segera
                    navigator.pop();

                    // 4. Tampilkan Loading
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text("Mengirim ulasan..."),
                        duration: Duration(seconds: 1),
                      ),
                    );

                    try {
                      // 5. Panggil Fungsi di Provider
                      final success = await provider.submitReview(
                        widget.product.id,
                        reviewCtrl.text,
                        selectedRating,
                      );

                      // 6. Cek Mounted (Wajib)
                      if (!mounted) return;

                      // 7. Bersihkan snackbar lama
                      messenger.hideCurrentSnackBar();

                      if (success) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text("Ulasan berhasil dikirim!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        // Jika return false (Gagal dari server tapi bukan crash)
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Gagal mengirim ulasan. Silakan coba lagi.",
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } catch (e) {
                      // 8. Tangkap Error (Crash/Koneksi putus)
                      if (!mounted) return;

                      messenger.hideCurrentSnackBar();

                      // Bersihkan pesan error biar lebih enak dibaca user (Hapus kata "Exception:")
                      final cleanError =
                          e.toString().replaceAll("Exception:", "").trim();

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text("Terjadi kesalahan: $cleanError"),
                          backgroundColor: Colors.red,
                        ),
                      );

                      print("Debug Error: $e"); // Log untuk developer
                    }
                  },
                  child: const Text("Kirim"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewProv = context.watch<ReviewProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Placeholder Gambar
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[200],
              child: const Icon(Icons.image, size: 100, color: Colors.grey),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Rp ${widget.product.price}",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "Deskripsi:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.product.description ?? "Tidak ada deskripsi"),

                  const Divider(height: 40, thickness: 1),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Ulasan Pembeli",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Tulis Review"),
                        onPressed: () => _showAddReviewDialog(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // List Review
                  if (reviewProv.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (reviewProv.reviews.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text(
                          "Belum ada ulasan.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: reviewProv.reviews.length,
                      itemBuilder: (ctx, i) {
                        final r = reviewProv.reviews[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Row(
                                      children: List.generate(5, (index) {
                                        return Icon(
                                          index < (r.rating ?? 0)
                                              ? Icons.star
                                              : Icons
                                                  .star_border, // Null safety
                                          color: Colors.amber,
                                          size: 16,
                                        );
                                      }),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Pengguna",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(r.review ?? ""), // Null safety
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
