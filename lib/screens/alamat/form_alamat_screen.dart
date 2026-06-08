import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class FormAlamatScreen extends StatefulWidget {
  final Map<String, dynamic>? alamatEdit;
  const FormAlamatScreen({super.key, this.alamatEdit});

  @override
  State<FormAlamatScreen> createState() => _FormAlamatScreenState();
}

class _FormAlamatScreenState extends State<FormAlamatScreen> {
  final _formKey          = GlobalKey<FormState>();
  final _labelCtrl        = TextEditingController();
  final _namaPenerimaCtrl = TextEditingController();
  final _teleponLokasiCtrl= TextEditingController();
  final _detailAlamatCtrl = TextEditingController();

  List<dynamic> _kecamatan      = [];
  int?          _idKecamatan;
  bool          _isUtama        = false;
  bool          _isLoading      = false;
  bool          _isLoadingData  = true;

  bool get _isEdit => widget.alamatEdit != null;

  @override
  void initState() {
    super.initState();
    _muatKecamatan();
    if (_isEdit) _isiFormEdit();
  }

  void _isiFormEdit() {
    final a = widget.alamatEdit!;
    _labelCtrl.text         = a['label']                ?? '';
    _namaPenerimaCtrl.text  = a['nama_penerima']        ?? '';
    _teleponLokasiCtrl.text = a['nomor_telepon_lokasi'] ?? '';
    _detailAlamatCtrl.text  = a['detail_alamat']        ?? '';
    _isUtama                = a['is_utama'] == true || a['is_utama'] == 1;
    _idKecamatan            = a['id_kecamatan'];
  }

  Future<void> _muatKecamatan() async {
    try {
      // Ambil provinsi dulu
      final resProvinsi = await ApiService.get('/wilayah/provinsi');
      if (resProvinsi['data'] == null || (resProvinsi['data'] as List).isEmpty) {
        setState(() => _isLoadingData = false);
        return;
      }

      final idProvinsi = resProvinsi['data'][0]['id'];
      final resKab     = await ApiService.get(
        '/wilayah/provinsi/$idProvinsi/kabupaten',
      );

      if (resKab['data'] == null || (resKab['data'] as List).isEmpty) {
        setState(() => _isLoadingData = false);
        return;
      }

      final idKab  = resKab['data'][0]['id'];
      final resKec = await ApiService.get(
        '/wilayah/kabupaten/$idKab/kecamatan',
      );

      setState(() {
        _kecamatan    = resKec['data'] ?? [];
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() => _isLoadingData = false);
      debugPrint('Error muat kecamatan: $e');
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_idKecamatan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:         Text('Pilih kecamatan terlebih dahulu'),
          backgroundColor: Colors.red,
          behavior:        SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final body = {
        'label':                _labelCtrl.text.trim(),
        'nama_penerima':        _namaPenerimaCtrl.text.trim(),
        'nomor_telepon_lokasi': _teleponLokasiCtrl.text.trim(),
        'detail_alamat':        _detailAlamatCtrl.text.trim(),
        'id_kecamatan':         _idKecamatan,
        'is_utama':             _isUtama,
      };

      Map<String, dynamic> res;

      if (_isEdit) {
        // UPDATE
        res = await ApiService.put(
          '/alamat/${widget.alamatEdit!['id']}',
          body,
        );
      } else {
        // CREATE
        res = await ApiService.post('/alamat', body);
      }

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (res['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Alamat berhasil diperbarui'
                  : 'Alamat berhasil ditambahkan',
            ),
            backgroundColor: Colors.green,
            behavior:        SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:         Text(res['message'] ?? 'Gagal menyimpan'),
            backgroundColor: Colors.red,
            behavior:        SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error simpan alamat: $e');
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _namaPenerimaCtrl.dispose();
    _teleponLokasiCtrl.dispose();
    _detailAlamatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Alamat' : 'Tambah Alamat',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color:      Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation:       0,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildCard(
                      children: [
                        _buildField(
                          ctrl:       _labelCtrl,
                          label:      'Label Alamat',
                          hint:       'Contoh: Rumah, Kantor',
                          icon:       Icons.label_outlined,
                          validator:  (v) =>
                              v == null || v.isEmpty
                                  ? 'Label wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          ctrl:  _namaPenerimaCtrl,
                          label: 'Nama Penerima',
                          hint:  'Nama lengkap penerima',
                          icon:  Icons.person_outlined,
                          validator: (v) =>
                              v == null || v.isEmpty
                                  ? 'Nama penerima wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          ctrl:         _teleponLokasiCtrl,
                          label:        'Nomor Telepon Lokasi',
                          hint:         '08xxxxxxxxxx',
                          icon:         Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (v) =>
                              v == null || v.isEmpty
                                  ? 'Nomor telepon wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          ctrl:      _detailAlamatCtrl,
                          label:     'Detail Alamat',
                          hint:      'Nama jalan, nomor rumah, RT/RW',
                          icon:      Icons.home_outlined,
                          maxLines:  3,
                          validator: (v) =>
                              v == null || v.isEmpty
                                  ? 'Detail alamat wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 16),

                        // Pilih Kecamatan
                        DropdownButtonFormField<int>(
                          value:   _idKecamatan,
                          decoration: InputDecoration(
                            labelText:  'Kecamatan',
                            prefixIcon: const Icon(Icons.map_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled:    true,
                            fillColor: const Color(0xFFF5F5F5),
                          ),
                          items: _kecamatan.map<DropdownMenuItem<int>>((k) {
                            return DropdownMenuItem<int>(
                              value: k['id'],
                              child: Text(k['nama_kecamatan'] ?? ''),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => _idKecamatan = v),
                          validator: (v) =>
                              v == null ? 'Pilih kecamatan' : null,
                        ),
                        const SizedBox(height: 16),

                        // Toggle Alamat Utama
                        SwitchListTile(
                          title: const Text('Jadikan Alamat Utama'),
                          subtitle: const Text(
                            'Alamat ini akan dipilih otomatis saat booking',
                            style: TextStyle(fontSize: 12),
                          ),
                          value:          _isUtama,
                          activeColor:    const Color(0xFF1565C0),
                          onChanged: (v) => setState(() => _isUtama = v),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Tombol Simpan
                    SizedBox(
                      width:  double.infinity,
                      height: 52,
                      child:  _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton.icon(
                              onPressed: _simpan,
                              icon:  const Icon(Icons.save_outlined),
                              label: Text(
                                _isEdit ? 'Perbarui Alamat' : 'Simpan Alamat',
                                style: const TextStyle(
                                  fontSize:   16,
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

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController ctrl,
    required String                label,
    required String                hint,
    required IconData              icon,
    TextInputType?                 keyboardType,
    int                            maxLines = 1,
    String? Function(String?)?     validator,
  }) {
    return TextFormField(
      controller:   ctrl,
      keyboardType: keyboardType,
      maxLines:     maxLines,
      decoration:   InputDecoration(
        labelText:  label,
        hintText:   hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled:    true,
        fillColor: const Color(0xFFF5F5F5),
      ),
      validator: validator,
    );
  }
}