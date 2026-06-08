import 'package:flutter/material.dart';
import '../models/teknisi_model.dart';
import '../models/ulasan_model.dart';
import '../services/api_service.dart';

class TeknisiProvider with ChangeNotifier {
  List<TeknisiModel> _teknisiList = [];
  TeknisiModel?      _selectedTeknisi;
  List<UlasanModel>  _ulasan      = [];
  bool               _isLoading   = false;
  String?            _errorMessage;

  List<TeknisiModel> get teknisiList     => _teknisiList;
  TeknisiModel?      get selectedTeknisi => _selectedTeknisi;
  List<UlasanModel>  get ulasan          => _ulasan;
  bool               get isLoading       => _isLoading;
  String?            get errorMessage    => _errorMessage;

  // Ambil daftar teknisi (opsional filter kecamatan)
  Future<void> ambilTeknisi({int? idKecamatan}) async {
    _isLoading = true;
    notifyListeners();

    try {
      String endpoint = '/teknisi';
      if (idKecamatan != null) {
        endpoint += '?id_kecamatan=$idKecamatan';
      }

      final response = await ApiService.get(endpoint);
      if (response['status'] == true) {
        final data = response['data'] as List;
        _teknisiList = data.map((e) => TeknisiModel.fromJson(e)).toList();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat data teknisi: $e';
      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Ambil detail teknisi
  Future<void> ambilDetailTeknisi(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/teknisi/$id');
      if (response['status'] == true) {
        _selectedTeknisi = TeknisiModel.fromJson(response['data']);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat detail teknisi: $e';
      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Ambil ulasan teknisi
  Future<void> ambilUlasanTeknisi(int idTeknisi) async {
    try {
      final response = await ApiService.get('/teknisi/$idTeknisi/ulasan');
      if (response['status'] == true) {
        final data = response['data']['data'] as List;
        _ulasan = data.map((e) => UlasanModel.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error ambil ulasan: $e');
    }
  }

  void clearSelection() {
    _selectedTeknisi = null;
    _ulasan = [];
    notifyListeners();
  }
}
