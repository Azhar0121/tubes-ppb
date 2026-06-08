class PenggunaModel {
  final int    id;
  final String nama;
  final String email;
  final String? telepon;
  final String? foto;
  final String? fcmToken;

  PenggunaModel({
    required this.id,
    required this.nama,
    required this.email,
    this.telepon,
    this.foto,
    this.fcmToken,
  });

  factory PenggunaModel.fromJson(Map<String, dynamic> json) {
    return PenggunaModel(
      id:        json['id'],
      nama:      json['nama'],
      email:     json['email'],
      telepon:   json['telepon'],
      foto:      json['foto'],
      fcmToken:  json['fcm_token'],
    );
  }
}