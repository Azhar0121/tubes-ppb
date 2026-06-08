import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/pengguna_model.dart';
import '../config/app_config.dart';

class AuthProvider with ChangeNotifier {
  PenggunaModel? _pengguna;
  String?        _token;
  bool           _isLoading    = false;
  String?        _errorMessage;

  PenggunaModel? get pengguna     => _pengguna;
  String?        get token        => _token;
  bool           get isLoading    => _isLoading;
  String?        get errorMessage => _errorMessage;
  bool           get isLoggedIn   => _token != null && _pengguna != null;

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  AuthProvider() {
    _loadSession();
    _initGoogle();
  }

  // ─── Load sesi dari SharedPreferences ───────────────────────
  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');

    final id      = prefs.getString('pengguna_id');
    final nama    = prefs.getString('pengguna_nama');
    final email   = prefs.getString('pengguna_email');
    final telepon = prefs.getString('pengguna_telepon');

    if (id != null && nama != null && email != null) {
      _pengguna = PenggunaModel(
        id:      int.parse(id),
        nama:    nama,
        email:   email,
        telepon: telepon,
      );
    }
    notifyListeners();
  }

  // ─── Init Google Sign-In v7.x ────────────────────────────────
  Future<void> _initGoogle() async {
    if (_googleInitialized) return;
    _googleInitialized = true;
    await _googleSignIn.initialize();
    _googleSignIn.attemptLightweightAuthentication();
  }

  // ─── Login Email & Password ──────────────────────────────────
  Future<bool> login(String email, String password) async {
    _isLoading    = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
        body: json.encode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);

      if (data['status'] == true) {
        await _simpanSesi(data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'];
        _isLoading    = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Koneksi gagal. Periksa jaringan Anda.';
      _isLoading    = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Register ────────────────────────────────────────────────
  Future<bool> register(
    String nama,
    String email,
    String password,
    String telepon,
  ) async {
    _isLoading    = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
        body: json.encode({
          'nama':                  nama,
          'email':                 email,
          'password':              password,
          'password_confirmation': password,
          'telepon':               telepon,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);
      _isLoading = false;
      notifyListeners();

      if (data['status'] == true) {
        return true;
      } else {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          _errorMessage = errors.values.first[0];
        } else {
          _errorMessage = data['message'];
        }
        return false;
      }
    } catch (e) {
      _errorMessage = 'Koneksi gagal. Periksa jaringan Anda.';
      _isLoading    = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Login Google v7.x ───────────────────────────────────────
  Future<bool> loginWithGoogle() async {
    _isLoading    = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final GoogleSignInAccount googleUser =
          await _googleSignIn.authenticate();

      final String? idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        _errorMessage = 'Gagal mendapatkan ID Token Google';
        _isLoading    = false;
        notifyListeners();
        return false;
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _firebaseAuth.signInWithCredential(credential);

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/login/google'),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
        body: json.encode({'id_token': idToken}),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);

      if (data['status'] == true) {
        await _simpanSesi(data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'];
        _isLoading    = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login Google gagal: $e';
      _isLoading    = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Update Profil ───────────────────────────────────────────
  Future<bool> updateProfile({
    required String nama,
    required String telepon,
  }) async {
    _isLoading    = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${AppConfig.baseUrl}/auth/profile'),
        headers: {
          'Content-Type':  'application/json',
          'Accept':        'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'nama':    nama,
          'telepon': telepon,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);
      _isLoading = false;

      if (data['status'] == true) {
        // Update data lokal
        _pengguna = PenggunaModel(
          id:      _pengguna!.id,
          nama:    nama,
          email:   _pengguna!.email,
          telepon: telepon,
        );

        // Update SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('pengguna_nama',    nama);
        await prefs.setString('pengguna_telepon', telepon);

        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Koneksi gagal: $e';
      _isLoading    = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Simpan Sesi ke SharedPreferences ────────────────────────
  Future<void> _simpanSesi(Map<String, dynamic> data) async {
    _token    = data['data']['token'];
    _pengguna = PenggunaModel.fromJson(data['data']['pengguna']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token',            _token!);
    await prefs.setString('pengguna_id',      _pengguna!.id.toString());
    await prefs.setString('pengguna_nama',    _pengguna!.nama);
    await prefs.setString('pengguna_email',   _pengguna!.email);
    await prefs.setString('pengguna_telepon', _pengguna!.telepon ?? '');
  }

  // ─── Logout ──────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/logout'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept':        'application/json',
          'Content-Type':  'application/json',
        },
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Logout API error: $e');
    }

    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google signout error: $e');
    }

    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      debugPrint('Firebase signout error: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _token    = null;
    _pengguna = null;
    notifyListeners();
  }
}