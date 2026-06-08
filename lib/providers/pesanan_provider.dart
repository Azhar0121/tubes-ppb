import 'package:flutter/material.dart';
import '../models/pesanan_model.dart';
import '../services/api_service.dart';

class PesananProvider with ChangeNotifier {
  List<PesananModel> _pesanan = [];
  PesananModel? _detailPesanan;
  bool _isLoading = false;
  String? _errorMessage;

  List<PesananModel> get pesanan => _pesanan;
  PesananModel? get detailPesanan => _detailPesanan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // READ — ambil semua pesanan
  Future<void> ambilPesanan() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/pesanan');
      if (response['status'] == true) {
        // Backend mengembalikan paginated data
        // struktur: response['data']['data'] berisi list pesanan
        final rawData = response['data'];
        List<dynamic> list;

        if (rawData is Map && rawData.containsKey('data')) {
          // Format paginate Laravel
          list = rawData['data'] as List;
        } else if (rawData is List) {
          // Format list biasa
          list = rawData;
        } else {
          list = [];
        }

        _pesanan = list.map((e) => PesananModel.fromJson(e)).toList();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat pesanan: $e';
      debugPrint('Error ambilPesanan: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> ambilDetailPesanan(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/pesanan/$id');
      if (response['status'] == true) {
        _detailPesanan = PesananModel.fromJson(response['data']);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat detail pesanan: $e';
      debugPrint('Error ambilDetailPesanan: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // CREATE — buat pesanan baru
  Future<bool> buatPesanan({
    required int idTeknisi,
    required int idAlamat,
    required String tanggalServis,
    required String jamServis,
    String? catatan,
    required List<int> layanan,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post('/pesanan', {
        'id_teknisi': idTeknisi,
        'id_alamat': idAlamat,
        'tanggal_servis': tanggalServis,
        'jam_servis': jamServis,
        'catatan': catatan,
        'layanan': layanan,
      });

      _isLoading = false;
      notifyListeners();

      if (response['status'] == true) {
        await ambilPesanan(); // refresh list
        return true;
      } else {
        _errorMessage = response['message'];
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal membuat pesanan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // DELETE — batalkan pesanan
  Future<bool> batalkanPesanan(int id, String alasan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.put('/pesanan/$id/batalkan', {
        'alasan_pembatalan': alasan,
      });

      _isLoading = false;
      notifyListeners();

      if (response['status'] == true) {
        await ambilPesanan(); // refresh list
        return true;
      } else {
        _errorMessage = response['message'];
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal membatalkan pesanan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // UPDATE status realtime dari WebSocket
  void updateStatusDariWebSocket(int pesananId, String statusBaru) {
    final index = _pesanan.indexWhere((p) => p.id == pesananId);
    if (index != -1) {
      ambilPesanan(); // refresh dari server
    }
    if (_detailPesanan?.id == pesananId) {
      ambilDetailPesanan(pesananId);
    }
  }
}
