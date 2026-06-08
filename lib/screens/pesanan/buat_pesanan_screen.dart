import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/layanan_model.dart';
import '../../providers/pesanan_provider.dart';
import '../../services/api_service.dart';
import '../alamat/form_alamat_screen.dart';
import 'pesanan_list_screen.dart';

class BuatPesananScreen extends StatefulWidget {
  final LayananModel? layananDipilih;
  const BuatPesananScreen({super.key, this.layananDipilih});

  @override
  State<BuatPesananScreen> createState() => _BuatPesananScreenState();
}

class _BuatPesananScreenState extends State<BuatPesananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _catatanCtrl = TextEditingController();

  List<dynamic> _daftarAlamat = [];
  List<dynamic> _daftarTeknisi = [];
  List<LayananModel> _daftarLayanan = [];
  List<int> _layananDipilih = [];

  int? _idAlamatDipilih;
  int? _idTeknisiDipilih;
  DateTime? _tanggalDipilih;
  TimeOfDay? _jamDipilih;

  bool _isLoadingData = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.layananDipilih != null) {
      _layananDipilih.add(widget.layananDipilih!.id);
    }
    _muatData();
  }

  Future<void> _muatData() async {
    try {
      final resAlamat = await ApiService.get('/alamat');
      final resTeknisi = await ApiService.get('/teknisi');
      final resLayanan = await ApiService.get('/layanan');

      setState(() {
        _daftarAlamat = resAlamat['data'] ?? [];
        _daftarTeknisi = resTeknisi['data'] ?? [];
        _daftarLayanan = (resLayanan['data'] as List)
            .map((e) => LayananModel.fromJson(e))
            .toList();

        if (_idAlamatDipilih == null) {
          final utama = _daftarAlamat.firstWhere(
            (a) => a['is_utama'] == true || a['is_utama'] == 1,
            orElse: () => null,
          );
          if (utama != null) {
            _idAlamatDipilih = utama['id'];
          }
        }

        _isLoadingData = false;
      });
    } catch (e) {
      setState(() => _isLoadingData = false);
    }
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF1565C0)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalDipilih = picked);
  }

  Future<void> _pilihJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF1565C0)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _jamDipilih = picked);
  }

  Future<void> _tambahAlamat() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const FormAlamatScreen()));
    await _muatData();
  }

  Future<void> _kirimPesanan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_layananDipilih.isEmpty) {
      _tampilSnackbar('Pilih minimal satu layanan', Colors.red);
      return;
    }
    if (_idAlamatDipilih == null) {
      _tampilSnackbar('Pilih alamat terlebih dahulu', Colors.red);
      return;
    }
    if (_idTeknisiDipilih == null) {
      _tampilSnackbar('Pilih teknisi terlebih dahulu', Colors.red);
      return;
    }
    if (_tanggalDipilih == null) {
      _tampilSnackbar('Pilih tanggal servis', Colors.red);
      return;
    }
    if (_jamDipilih == null) {
      _tampilSnackbar('Pilih jam servis', Colors.red);
      return;
    }

    setState(() => _isSubmitting = true);

    final tanggal =
        '${_tanggalDipilih!.year.toString().padLeft(4, '0')}-'
        '${_tanggalDipilih!.month.toString().padLeft(2, '0')}-'
        '${_tanggalDipilih!.day.toString().padLeft(2, '0')}';
    final jam =
        '${_jamDipilih!.hour.toString().padLeft(2, '0')}:'
        '${_jamDipilih!.minute.toString().padLeft(2, '0')}';

    final berhasil = await context.read<PesananProvider>().buatPesanan(
      idTeknisi: _idTeknisiDipilih!,
      idAlamat: _idAlamatDipilih!,
      tanggalServis: tanggal,
      jamServis: jam,
      catatan: _catatanCtrl.text.trim(),
      layanan: _layananDipilih,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (berhasil) {
      _tampilSnackbar('Pesanan berhasil dibuat!', Colors.green);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PesananListScreen()),
      );
    } else {
      final err = context.read<PesananProvider>().errorMessage;
      _tampilSnackbar(err ?? 'Gagal membuat pesanan', Colors.red);
    }
  }

  void _tampilSnackbar(String pesan, Color warna) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: warna,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Buat Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Pilih Layanan ────────────────────────
                    _SectionCard(
                      title: 'Pilih Layanan',
                      icon: Icons.build_outlined,
                      child: Column(
                        children: _daftarLayanan.map((l) {
                          final dipilih = _layananDipilih.contains(l.id);
                          return CheckboxListTile(
                            value: dipilih,
                            title: Text(l.namaLayanan),
                            subtitle: Text(
                              'Rp ${l.hargaMinimum ~/ 1000}k - '
                              '${l.hargaMaksimum ~/ 1000}k',
                              style: const TextStyle(color: Color(0xFF1565C0)),
                            ),
                            activeColor: const Color(0xFF1565C0),
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _layananDipilih.add(l.id);
                                } else {
                                  _layananDipilih.remove(l.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Pilih Alamat ─────────────────────────
                    _SectionCard(
                      title: 'Alamat Servis',
                      icon: Icons.location_on_outlined,
                      child: _daftarAlamat.isEmpty
                          ? _TombolTambahAlamat(onTap: _tambahAlamat)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: _tambahAlamat,
                                    icon: const Icon(
                                      Icons.add_location_alt_outlined,
                                      color: Color(0xFF1565C0),
                                    ),
                                    label: const Text(
                                      'Tambah Alamat',
                                      style: TextStyle(
                                        color: Color(0xFF1565C0),
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(height: 1),
                                ..._daftarAlamat.map((a) {
                                  return RadioListTile<int>(
                                    value: a['id'],
                                    groupValue: _idAlamatDipilih,
                                    title: Text(
                                      a['label'] ?? 'Alamat',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${a['alamat_lengkap'] ?? a['detail_alamat'] ?? ''}'
                                      ', ${a['kecamatan']?['nama_kecamatan'] ?? ''}',
                                    ),
                                    activeColor: const Color(0xFF1565C0),
                                    onChanged: (v) =>
                                        setState(() => _idAlamatDipilih = v),
                                  );
                                }).toList(),
                              ],
                            ),
                    ),
                    const SizedBox(height: 12),

                    // ── Pilih Teknisi ────────────────────────
                    _SectionCard(
                      title: 'Pilih Teknisi',
                      icon: Icons.engineering_outlined,
                      child: Column(
                        children: _daftarTeknisi.map((t) {
                          return RadioListTile<int>(
                            value: t['id'],
                            groupValue: _idTeknisiDipilih,
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t['nama'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                    Text(
                                      '${t['rata_rating'] ?? 0}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            subtitle: Text(
                              '${t['pengalaman_tahun'] ?? 0} tahun pengalaman',
                            ),
                            activeColor: const Color(0xFF1565C0),
                            onChanged: (v) =>
                                setState(() => _idTeknisiDipilih = v),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Jadwal Servis ────────────────────────
                    _SectionCard(
                      title: 'Jadwal Servis',
                      icon: Icons.calendar_today_outlined,
                      child: Column(
                        children: [
                          // Tanggal
                          ListTile(
                            leading: const Icon(
                              Icons.date_range,
                              color: Color(0xFF1565C0),
                            ),
                            title: Text(
                              _tanggalDipilih == null
                                  ? 'Pilih Tanggal'
                                  : '${_tanggalDipilih!.day}/'
                                        '${_tanggalDipilih!.month}/'
                                        '${_tanggalDipilih!.year}',
                              style: TextStyle(
                                color: _tanggalDipilih == null
                                    ? Colors.grey
                                    : Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _pilihTanggal,
                          ),
                          const Divider(height: 1),
                          // Jam
                          ListTile(
                            leading: const Icon(
                              Icons.access_time,
                              color: Color(0xFF1565C0),
                            ),
                            title: Text(
                              _jamDipilih == null
                                  ? 'Pilih Jam'
                                  : '${_jamDipilih!.hour.toString().padLeft(2, '0')}:'
                                        '${_jamDipilih!.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                color: _jamDipilih == null
                                    ? Colors.grey
                                    : Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _pilihJam,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Catatan ──────────────────────────────
                    _SectionCard(
                      title: 'Catatan Kerusakan',
                      icon: Icons.note_outlined,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: TextFormField(
                          controller: _catatanCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Jelaskan kondisi AC Anda...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF5F5F5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Tombol Kirim ─────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: _isSubmitting
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton.icon(
                              onPressed: _kirimPesanan,
                              icon: const Icon(Icons.send),
                              label: const Text(
                                'Kirim Pesanan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

// ── Widget Helper ────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF1565C0), size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          child,
        ],
      ),
    );
  }
}

class _TombolTambahAlamat extends StatelessWidget {
  final VoidCallback onTap;
  const _TombolTambahAlamat({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Belum ada alamat tersimpan',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Tambah Alamat'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1565C0),
              side: const BorderSide(color: Color(0xFF1565C0)),
            ),
          ),
        ],
      ),
    );
  }
}
