class PesananModel {
  final int     id;
  final int     idPengguna;
  final int     idTeknisi;
  final String  tanggalServis;
  final String  jamServis;
  final String? catatan;
  final String  status;
  final int?    hargaAkhir;
  final String? alasanPembatalan;
  final String? waktuDiterima;
  final String? waktuSelesai;
  final String  createdAt;

  PesananModel({
    required this.id,
    required this.idPengguna,
    required this.idTeknisi,
    required this.tanggalServis,
    required this.jamServis,
    this.catatan,
    required this.status,
    this.hargaAkhir,
    this.alasanPembatalan,
    this.waktuDiterima,
    this.waktuSelesai,
    required this.createdAt,
  });

  factory PesananModel.fromJson(Map<String, dynamic> json) {
    return PesananModel(
      id:                json['id'],
      idPengguna:        json['id_pengguna'],
      idTeknisi:         json['id_teknisi'],
      tanggalServis:     json['tanggal_servis'],
      jamServis:         json['jam_servis'],
      catatan:           json['catatan'],
      status:            json['status'],
      hargaAkhir:        json['harga_akhir'],
      alasanPembatalan:  json['alasan_pembatalan'],
      waktuDiterima:     json['waktu_diterima'],
      waktuSelesai:      json['waktu_selesai'],
      createdAt:         json['created_at'],
    );
  }
}