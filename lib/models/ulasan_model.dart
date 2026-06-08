class UlasanModel {
  final int     id;
  final int     idPesanan;
  final int     idPengguna;
  final int     idTeknisi;
  final int     rating;
  final String? komentar;
  final bool    isDitampilkan;
  final String  createdAt;
  final Map<String, dynamic>? pengguna;

  UlasanModel({
    required this.id,
    required this.idPesanan,
    required this.idPengguna,
    required this.idTeknisi,
    required this.rating,
    this.komentar,
    this.isDitampilkan = true,
    required this.createdAt,
    this.pengguna,
  });

  factory UlasanModel.fromJson(Map<String, dynamic> json) {
    return UlasanModel(
      id:             json['id'],
      idPesanan:      json['id_pesanan'],
      idPengguna:     json['id_pengguna'],
      idTeknisi:      json['id_teknisi'],
      rating:         json['rating'],
      komentar:       json['komentar'],
      isDitampilkan:  json['is_ditampilkan'] == true || json['is_ditampilkan'] == 1,
      createdAt:      json['created_at'] ?? '',
      pengguna:       json['pengguna'],
    );
  }

  String get namaPengguna => pengguna?['nama'] ?? 'Anonim';
}
