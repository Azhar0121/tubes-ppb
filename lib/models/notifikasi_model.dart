class NotifikasiModel {
  final int    id;
  final String judul;
  final String isi;
  final String tipe;
  final bool   isDibaca;
  final String createdAt;

  NotifikasiModel({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tipe,
    required this.isDibaca,
    required this.createdAt,
  });

  factory NotifikasiModel.fromJson(Map<String, dynamic> json) {
    return NotifikasiModel(
      id:        json['id'],
      judul:     json['judul'],
      isi:       json['isi'],
      tipe:      json['tipe'],
      isDibaca:  json['is_dibaca'] == 1 || json['is_dibaca'] == true,
      createdAt: json['created_at'],
    );
  }
}