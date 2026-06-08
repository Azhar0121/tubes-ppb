import 'package:flutter/material.dart';
import '../models/notifikasi_model.dart';
import '../services/api_service.dart';

class NotifikasiProvider with ChangeNotifier {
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
      final response = await ApiService.get('/notifikasi');
      if (response['status'] == true) {
        final data = response['data'];
        final list = data is List ? data : [];
        _notifikasi = list
            .map<NotifikasiModel>((e) => NotifikasiModel.fromJson(e))
            .toList();
        _belumDibaca = _notifikasi.where((notif) => !notif.isDibaca).length;
      }
    } catch (e) {
      debugPrint('Error ambilNotifikasi: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // UPDATE — tandai satu notifikasi dibaca
  Future<void> tandaiDibaca(int id) async {
    try {
      await ApiService.put('/notifikasi/$id/baca', {});
      final index = _notifikasi.indexWhere((n) => n.id == id);
      if (index != -1) {
        await ambilNotifikasi(); // refresh
      }
    } catch (e) {
      debugPrint('Error tandai dibaca: $e');
    }
  }

  // UPDATE — tandai semua dibaca
  Future<void> tandaiSemuaDibaca() async {
    try {
      await ApiService.put('/notifikasi/baca-semua', {});
      await ambilNotifikasi();
    } catch (e) {
      debugPrint('Error tandai semua dibaca: $e');
    }
  }

  // Tambah notifikasi baru dari FCM/WebSocket tanpa fetch ulang
  void tambahNotifikasiBaru(NotifikasiModel notif) {
    _notifikasi.insert(0, notif);
    _belumDibaca++;
    notifyListeners();
  }
}
