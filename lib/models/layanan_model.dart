class LayananModel {
  final int    id;
  final String namaLayanan;
  final String? deskripsi;
  final int    hargaMinimum;
  final int    hargaMaksimum;
  final int    estimasiMenit;
  final String? namaIkon;

  LayananModel({
    required this.id,
    required this.namaLayanan,
    this.deskripsi,
    required this.hargaMinimum,
    required this.hargaMaksimum,
    required this.estimasiMenit,
    this.namaIkon,
  });

  factory LayananModel.fromJson(Map<String, dynamic> json) {
    return LayananModel(
      id:             json['id'],
      namaLayanan:    json['nama_layanan'],
      deskripsi:      json['deskripsi'],
      hargaMinimum:   json['harga_minimum'],
      hargaMaksimum:  json['harga_maksimum'],
      estimasiMenit:  json['estimasi_menit'],
      namaIkon:       json['nama_ikon'],
    );
  }
}