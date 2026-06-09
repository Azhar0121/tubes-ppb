import 'package:flutter/material.dart';
import '../models/pesanan_model.dart';
import '../services/api_service.dart';

class TeknisiPesananProvider with ChangeNotifier {
  List<PesananModel> _pesanan = [];
  PesananModel? _detailPesanan;
  bool _isLoading = false;
  String? _errorMessage;

  List<PesananModel> get pesanan => _pesanan;
  PesananModel? get detailPesanan => _detailPesanan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> ambilPesanan() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/teknisi/pesanan',
        isTeknisi: true,
      );

      if (response['status'] == true) {
        final rawData = response['data'];
        List<dynamic> list;
        if (rawData is Map && rawData.containsKey('data')) {
          list = rawData['data'] as List;
        } else if (rawData is List) {
          list = rawData;
        } else {
          list = [];
        }

        _pesanan = list.map((e) => PesananModel.fromJson(e)).toList();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat pesanan teknisi: $e';
      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> ambilDetailPesanan(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/teknisi/pesanan/$id',
        isTeknisi: true,
      );
      if (response['status'] == true) {
        _detailPesanan = PesananModel.fromJson(response['data']);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat detail pesanan: $e';
      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> terimaPesanan(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.put(
        '/teknisi/pesanan/$id/terima',
        {},
        isTeknisi: true,
      );
      _isLoading = false;
      notifyListeners();
      return response['status'] == true;
    } catch (e) {
      _errorMessage = 'Gagal menerima pesanan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> tolakPesanan(int id, String alasan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.put('/teknisi/pesanan/$id/tolak', {
        'alasan_penolakan': alasan,
      }, isTeknisi: true);
      _isLoading = false;
      notifyListeners();
      return response['status'] == true;
    } catch (e) {
      _errorMessage = 'Gagal menolak pesanan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStatus(int id, String status, {int? hargaAkhir}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final Map<String, dynamic> body = {'status': status};
      if (hargaAkhir != null) {
        body['harga_akhir'] = hargaAkhir;
      }

      final response = await ApiService.put(
        '/teknisi/pesanan/$id/status',
        body,
        isTeknisi: true,
      );
      _isLoading = false;
      notifyListeners();
      return response['status'] == true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui status pesanan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
