class TeknisiModel {
  final int     id;
  final String  nama;
  final String  email;
  final String? telepon;
  final String? foto;
  final String? deskripsi;
  final int     pengalamanTahun;
  final int?    idKecamatan;
  final String  statusKetersediaan;
  final bool    isVerified;
  final bool    isAktif;
  final double  rataRating;
  final int     totalPesanan;
  final Map<String, dynamic>? kecamatan;

  TeknisiModel({
    required this.id,
    required this.nama,
    required this.email,
    this.telepon,
    this.foto,
    this.deskripsi,
    this.pengalamanTahun = 0,
    this.idKecamatan,
    this.statusKetersediaan = 'tersedia',
    this.isVerified = false,
    this.isAktif = false,
    this.rataRating = 0,
    this.totalPesanan = 0,
    this.kecamatan,
  });

  factory TeknisiModel.fromJson(Map<String, dynamic> json) {
    return TeknisiModel(
      id:                  json['id'],
      nama:                json['nama'] ?? '',
      email:               json['email'] ?? '',
      telepon:             json['telepon'],
      foto:                json['foto'],
      deskripsi:           json['deskripsi'],
      pengalamanTahun:     json['pengalaman_tahun'] ?? 0,
      idKecamatan:         json['id_kecamatan'],
      statusKetersediaan:  json['status_ketersediaan'] ?? 'tersedia',
      isVerified:          json['is_verified'] == true || json['is_verified'] == 1,
      isAktif:             json['is_aktif'] == true || json['is_aktif'] == 1,
      rataRating:          (json['rata_rating'] ?? 0).toDouble(),
      totalPesanan:        json['total_pesanan'] ?? 0,
      kecamatan:           json['kecamatan'],
    );
  }

  String get namaKecamatan {
    if (kecamatan == null) return '';
    return kecamatan!['nama_kecamatan'] ?? '';
  }

  String get namaKabupaten {
    if (kecamatan == null) return '';
    final kab = kecamatan!['kabupaten'];
    if (kab == null) return '';
    return kab['nama_kabupaten'] ?? '';
  }

  String get lokasi {
    final kec = namaKecamatan;
    final kab = namaKabupaten;
    if (kec.isEmpty && kab.isEmpty) return '-';
    if (kab.isEmpty) return kec;
    return '$kec, $kab';
  }
}
