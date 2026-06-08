class AlamatModel {
  final int     id;
  final int     idPengguna;
  final String  label;
  final String  namaPenerima;
  final String  nomorTeleponLokasi;
  final String  detailAlamat;
  final int     idKecamatan;
  final bool    isUtama;
  final Map<String, dynamic>? kecamatan;

  AlamatModel({
    required this.id,
    required this.idPengguna,
    required this.label,
    required this.namaPenerima,
    required this.nomorTeleponLokasi,
    required this.detailAlamat,
    required this.idKecamatan,
    this.isUtama = false,
    this.kecamatan,
  });

  factory AlamatModel.fromJson(Map<String, dynamic> json) {
    return AlamatModel(
      id:                 json['id'],
      idPengguna:         json['id_pengguna'],
      label:              json['label'] ?? '',
      namaPenerima:       json['nama_penerima'] ?? '',
      nomorTeleponLokasi: json['nomor_telepon_lokasi'] ?? '',
      detailAlamat:       json['detail_alamat'] ?? '',
      idKecamatan:        json['id_kecamatan'],
      isUtama:            json['is_utama'] == true || json['is_utama'] == 1,
      kecamatan:          json['kecamatan'],
    );
  }

  String get alamatLengkap {
    final kec = kecamatan?['nama_kecamatan'] ?? '';
    final kab = kecamatan?['kabupaten']?['nama_kabupaten'] ?? '';
    final prov = kecamatan?['kabupaten']?['provinsi']?['nama_provinsi'] ?? '';
    final parts = [detailAlamat, kec, kab, prov].where((s) => s.isNotEmpty);
    return parts.join(', ');
  }
}
