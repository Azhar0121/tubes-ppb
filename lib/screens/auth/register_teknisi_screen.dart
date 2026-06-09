import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/teknisi_auth_provider.dart';
import '../../services/api_service.dart';

class RegisterTeknisiScreen extends StatefulWidget {
  const RegisterTeknisiScreen({super.key});

  @override
  State<RegisterTeknisiScreen> createState() => _RegisterTeknisiScreenState();
}

class _RegisterTeknisiScreenState extends State<RegisterTeknisiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();
  final _teleponController = TextEditingController();
  final _pengalamanController = TextEditingController();
  final _deskripsiController = TextEditingController();

  List<dynamic> _kecamatan = [];
  int? _idKecamatan;
  bool _isLoading = false;
  bool _isLoadingData = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _loadKecamatan();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    _teleponController.dispose();
    _pengalamanController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _loadKecamatan() async {
    try {
      final resProvinsi = await ApiService.get('/wilayah/provinsi');
      if (resProvinsi['status'] != true || resProvinsi['data'] == null) {
        setState(() => _isLoadingData = false);
        return;
      }

      final provinsi = resProvinsi['data'] as List<dynamic>;
      if (provinsi.isEmpty) {
        setState(() => _isLoadingData = false);
        return;
      }

      final idProvinsi = provinsi.first['id'];
      final resKabupaten = await ApiService.get(
        '/wilayah/provinsi/$idProvinsi/kabupaten',
      );
      if (resKabupaten['status'] != true || resKabupaten['data'] == null) {
        setState(() => _isLoadingData = false);
        return;
      }

      final kabupaten = resKabupaten['data'] as List<dynamic>;
      if (kabupaten.isEmpty) {
        setState(() => _isLoadingData = false);
        return;
      }

      final idKabupaten = kabupaten.first['id'];
      final resKecamatan = await ApiService.get(
        '/wilayah/kabupaten/$idKabupaten/kecamatan',
      );
      setState(() {
        _kecamatan = resKecamatan['data'] ?? [];
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() => _isLoadingData = false);
      debugPrint('Error muat kecamatan teknisi: $e');
    }
  }

  Future<void> _registerTeknisi() async {
    if (!_formKey.currentState!.validate()) return;
    if (_idKecamatan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kecamatan terlebih dahulu'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final auth = Provider.of<TeknisiAuthProvider>(context, listen: false);
    setState(() => _isLoading = true);

    final berhasil = await auth.register(
      _namaController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _teleponController.text.trim(),
      _idKecamatan!,
      int.tryParse(_pengalamanController.text.trim()) ?? 0,
      _deskripsiController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registrasi teknisi berhasil. Tunggu verifikasi admin.',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Registrasi teknisi gagal'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Daftar Teknisi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Daftar sebagai Teknisi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Lengkapi data untuk mendaftar teknisi AC. Akun akan diverifikasi admin.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 28),
              if (_isLoadingData)
                const Center(child: CircularProgressIndicator())
              else ...[
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _namaController,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Email wajib diisi';
                          if (!v.contains('@')) return 'Email tidak valid';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _teleponController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Nomor Telepon',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Telepon wajib diisi';
                          if (v.length < 10) return 'Nomor tidak valid';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Password wajib diisi';
                          if (v.length < 8) return 'Minimal 8 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _konfirmasiController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Konfirmasi password wajib diisi';
                          if (v != _passwordController.text)
                            return 'Password tidak cocok';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _idKecamatan,
                        decoration: InputDecoration(
                          labelText: 'Kecamatan',
                          prefixIcon: const Icon(Icons.location_city_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        items: _kecamatan.map<DropdownMenuItem<int>>((item) {
                          return DropdownMenuItem<int>(
                            value: item['id'] as int,
                            child: Text(item['nama_kecamatan'] ?? ''),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _idKecamatan = value),
                        validator: (value) =>
                            value == null ? 'Pilih kecamatan' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pengalamanController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Pengalaman (tahun)',
                          prefixIcon: const Icon(Icons.timeline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Pengalaman wajib diisi';
                          final tahun = int.tryParse(v);
                          if (tahun == null || tahun < 0)
                            return 'Masukkan angka valid';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _deskripsiController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: 'Deskripsi Singkat (opsional)',
                          alignLabelWithHint: true,
                          prefixIcon: const Icon(Icons.description_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _registerTeknisi,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1565C0),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Daftar Teknisi',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
