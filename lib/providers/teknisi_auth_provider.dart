import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/teknisi_model.dart';
import '../services/api_service.dart';

class TeknisiAuthProvider with ChangeNotifier {
  TeknisiModel? _teknisi;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  TeknisiModel? get teknisi => _teknisi;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _token != null && _teknisi != null;

  TeknisiAuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token_teknisi');

    if (_token != null) {
      await _loadProfile();
    }

    notifyListeners();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiService.get(
        '/teknisi/auth/profile',
        isTeknisi: true,
      );
      if (response['status'] == true) {
        _teknisi = TeknisiModel.fromJson(response['data']);
      } else {
        await _clearSession();
      }
    } catch (_) {
      await _clearSession();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/teknisi/auth/login', {
        'email': email,
        'password': password,
      }, withAuth: false);

      _isLoading = false;
      notifyListeners();

      if (response['status'] == true) {
        await _saveSession(
          response['data']['token'],
          response['data']['teknisi'],
        );
        return true;
      }

      _errorMessage = response['message'];
      return false;
    } catch (e) {
      _errorMessage = 'Koneksi gagal. Periksa jaringan Anda.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
    String nama,
    String email,
    String password,
    String telepon,
    int idKecamatan,
    int pengalamanTahun,
    String deskripsi,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/teknisi/auth/register', {
        'nama': nama,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'telepon': telepon,
        'id_kecamatan': idKecamatan,
        'pengalaman_tahun': pengalamanTahun,
        'deskripsi': deskripsi,
      }, withAuth: false);

      _isLoading = false;
      notifyListeners();

      if (response['status'] == true) {
        return true;
      }

      if (response['errors'] != null) {
        final errors = response['errors'] as Map<String, dynamic>;
        _errorMessage = errors.values.first[0];
      } else {
        _errorMessage = response['message'];
      }
      return false;
    } catch (e) {
      _errorMessage = 'Koneksi gagal. Periksa jaringan Anda.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token_teknisi');
    _token = null;
    _teknisi = null;
    notifyListeners();
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token_teknisi');
    _token = null;
    _teknisi = null;
    notifyListeners();
  }

  Future<void> _saveSession(
    String token,
    Map<String, dynamic> teknisiJson,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    _token = token;
    _teknisi = TeknisiModel.fromJson(teknisiJson);
    await prefs.setString('token_teknisi', token);
    notifyListeners();
  }
}
