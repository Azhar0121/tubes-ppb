import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'form_alamat_screen.dart';

class AlamatScreen extends StatefulWidget {
  const AlamatScreen({super.key});

  @override
  State<AlamatScreen> createState() => _AlamatScreenState();
}

class _AlamatScreenState extends State<AlamatScreen> {
  List<dynamic> _alamat = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatAlamat();
  }

  Future<void> _muatAlamat() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/alamat');
      setState(() {
        _alamat = res['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _hapusAlamat(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Alamat'),
        content: const Text('Apakah yakin ingin menghapus alamat ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final res = await ApiService.delete('/alamat/$id');
      if (!mounted) return;

      if (res['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alamat berhasil dihapus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _muatAlamat();
      }
    } catch (e) {
      debugPrint('Error hapus alamat: $e');
    }
  }

  Future<void> _setUtama(int id) async {
    try {
      await ApiService.put('/alamat/$id/utama', {});
      _muatAlamat();
    } catch (e) {
      debugPrint('Error set utama: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Alamat Saya',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _alamat.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada alamat',
                    style: TextStyle(color: Colors.grey[500], fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _tambahAlamat,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Alamat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _muatAlamat,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _alamat.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) => _AlamatCard(
                  alamat: _alamat[i],
                  onHapus: () => _hapusAlamat(_alamat[i]['id']),
                  onEdit: () => _editAlamat(_alamat[i]),
                  onSetUtama: () => _setUtama(_alamat[i]['id']),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahAlamat,
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Tambah Alamat'),
      ),
    );
  }

  void _tambahAlamat() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FormAlamatScreen()))
        .then((_) => _muatAlamat());
  }

  void _editAlamat(Map<String, dynamic> alamat) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => FormAlamatScreen(alamatEdit: alamat),
          ),
        )
        .then((_) => _muatAlamat());
  }
}

// ── Card Alamat ──────────────────────────────────────────────
class _AlamatCard extends StatelessWidget {
  final Map<String, dynamic> alamat;
  final VoidCallback onHapus;
  final VoidCallback onEdit;
  final VoidCallback onSetUtama;

  const _AlamatCard({
    required this.alamat,
    required this.onHapus,
    required this.onEdit,
    required this.onSetUtama,
  });

  @override
  Widget build(BuildContext context) {
    final isUtama = alamat['is_utama'] == true || alamat['is_utama'] == 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isUtama
            ? Border.all(color: const Color(0xFF1565C0), width: 2)
            : null,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF1565C0),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    alamat['label'] ?? 'Alamat',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (isUtama) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Utama',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'hapus') onHapus();
                  if (value == 'utama') onSetUtama();
                },
                itemBuilder: (_) => [
                  if (!isUtama)
                    const PopupMenuItem(
                      value: 'utama',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Jadikan Utama'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'hapus',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outlined,
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text('Hapus', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alamat['nama_penerima'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            alamat['nomor_telepon_lokasi'] ?? '',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${alamat['detail_alamat'] ?? ''}'
            '${alamat['kecamatan'] != null ? ', ${alamat['kecamatan']['nama_kecamatan']}' : ''}',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
