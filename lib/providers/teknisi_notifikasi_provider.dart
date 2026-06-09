import 'package:flutter/material.dart';
import '../models/notifikasi_model.dart';
import '../services/api_service.dart';

class TeknisiNotifikasiProvider with ChangeNotifier {
  List<NotifikasiModel> _notifikasi = [];
  bool _isLoading = false;
  int _belumDibaca = 0;

  List<NotifikasiModel> get notifikasi => _notifikasi;
  bool get isLoading => _isLoading;
  int get belumDibaca => _belumDibaca;

  Future<void> ambilNotifikasi() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/teknisi/notifikasi',
        isTeknisi: true,
      );
      if (response['status'] == true) {
        final data = response['data'];
        final list = data is List ? data : [];
        _notifikasi = list
            .map<NotifikasiModel>((e) => NotifikasiModel.fromJson(e))
            .toList();
        _belumDibaca = _notifikasi.where((notif) => !notif.isDibaca).length;
      }
    } catch (e) {
      debugPrint('Error ambilNotifikasiTeknisi: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> tandaiDibaca(int id) async {
    try {
      await ApiService.put('/teknisi/notifikasi/$id/baca', {}, isTeknisi: true);
      final index = _notifikasi.indexWhere((n) => n.id == id);
      if (index != -1) {
        await ambilNotifikasi();
      }
    } catch (e) {
      debugPrint('Error tandaiDibacaTeknisi: $e');
    }
  }

  Future<void> tandaiSemuaDibaca() async {
    try {
      await ApiService.put(
        '/teknisi/notifikasi/baca-semua',
        {},
        isTeknisi: true,
      );
      await ambilNotifikasi();
    } catch (e) {
      debugPrint('Error tandaiSemuaDibacaTeknisi: $e');
    }
  }
}
