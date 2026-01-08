class Review {
  final int? id;
  final int? rating;
  final String? review;
  final String? userName;

  Review({this.id, this.rating, this.review, this.userName});

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      // AMAN: Konversi paksa ke String lalu ke Int agar tidak crash jika backend kirim "5" (string)
      rating: int.tryParse(json['rating'].toString()) ?? 0,
      // AMAN: Handle jika review null
      review: json['review'] ?? "",
      // Sesuaikan key dengan response backend kamu
      userName: json['user_name'] ?? "Pengguna", 
    );
  }
}