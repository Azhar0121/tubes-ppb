import 'package:flutter/material.dart';
import '../models/layanan_model.dart';
import '../services/api_service.dart';

class LayananProvider with ChangeNotifier {
  List<LayananModel> _layanan   = [];
  bool               _isLoading = false;

  List<LayananModel> get layanan    => _layanan;
  bool               get isLoading  => _isLoading;

  Future<void> ambilLayanan() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/layanan');
      if (response['status'] == true) {
        final data = response['data'] as List;
        _layanan = data.map((e) => LayananModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('Error ambil layanan: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}