import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pesanan_provider.dart';
import '../../services/api_service.dart';
import '../ulasan/ulasan_screen.dart';

class PesananDetailScreen extends StatefulWidget {
  final int idPesanan;
  const PesananDetailScreen({super.key, required this.idPesanan});

  @override
  State<PesananDetailScreen> createState() => _PesananDetailScreenState();
}

class _PesananDetailScreenState extends State<PesananDetailScreen> {
  Map<String, dynamic>? _detail;
  bool _isLoading = true;
  bool _isBatalkan = false;
  bool _sudahUlasan = false;

  @override
  void initState() {
    super.initState();
    _muatDetail();
  }

  Future<void> _muatDetail() async {
    try {
      final res = await ApiService.get('/pesanan/${widget.idPesanan}');
      setState(() {
        _detail = res['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _batalkanPesanan() async {
    final ctrl = TextEditingController();

    final konfirmasi = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan alasan pembatalan:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: 'Alasan pembatalan...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Batalkan Pesanan'),
          ),
        ],
      ),
    );

    if (konfirmasi == null || konfirmasi.isEmpty) return;

    setState(() => _isBatalkan = true);

    final berhasil = await context.read<PesananProvider>().batalkanPesanan(
      widget.idPesanan,
      konfirmasi,
    );

    setState(() => _isBatalkan = false);

    if (!mounted) return;

    if (berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dibatalkan'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membatalkan pesanan'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _bukaUlasan() async {
    if (_detail == null || _detail!['teknisi'] == null) return;

    final teknisi = _detail!['teknisi'];
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UlasanScreen(
          idPesanan: widget.idPesanan,
          namaTeknisi: teknisi['nama'] ?? 'Teknisi',
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() => _sudahUlasan = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terima kasih atas ulasan Anda!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _muatDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Pesanan #${widget.idPesanan.toString().padLeft(4, '0')}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null
          ? const Center(child: Text('Data tidak ditemukan'))
          : RefreshIndicator(
              onRefresh: _muatDetail,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ── Status ───────────────────────────
                    _StatusBanner(status: _detail!['status']),
                    const SizedBox(height: 16),

                    // ── Info Teknisi ─────────────────────
                    if (_detail!['teknisi'] != null)
                      _InfoCard(
                        title: 'Teknisi',
                        icon: Icons.engineering_outlined,
                        child: _TeknisiInfo(teknisi: _detail!['teknisi']),
                      ),
                    const SizedBox(height: 12),

                    // ── Detail Layanan ───────────────────
                    if (_detail!['detail_pesanan'] != null)
                      _InfoCard(
                        title: 'Layanan Dipesan',
                        icon: Icons.build_outlined,
                        child: Column(
                          children: (_detail!['detail_pesanan'] as List)
                              .map(
                                (d) => ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.check_circle_outline,
                                    color: Color(0xFF1565C0),
                                    size: 20,
                                  ),
                                  title: Text(d['nama_layanan_snapshot'] ?? ''),
                                  subtitle: Text(
                                    'Rp ${d['snapshot_harga_minimum'] ~/ 1000}k'
                                    ' - ${d['snapshot_harga_maksimum'] ~/ 1000}k',
                                    style: const TextStyle(
                                      color: Color(0xFF1565C0),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // ── Jadwal & Alamat ──────────────────
                    _InfoCard(
                      title: 'Jadwal & Lokasi',
                      icon: Icons.location_on_outlined,
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tanggal',
                            value:
                                _detail!['tanggal_servis']
                                    ?.toString()
                                    .substring(0, 10) ??
                                '-',
                          ),
                          _InfoRow(
                            icon: Icons.access_time,
                            label: 'Jam',
                            value:
                                _detail!['jam_servis']?.toString().substring(
                                  0,
                                  5,
                                ) ??
                                '-',
                          ),
                          if (_detail!['alamat'] != null)
                            _InfoRow(
                              icon: Icons.home_outlined,
                              label: 'Alamat',
                              value:
                                  '${_detail!['alamat']['detail_alamat'] ?? ''}'
                                  ', ${_detail!['alamat']['kecamatan']?['nama_kecamatan'] ?? ''}',
                            ),
                          if (_detail!['catatan'] != null &&
                              _detail!['catatan'].toString().isNotEmpty)
                            _InfoRow(
                              icon: Icons.note_outlined,
                              label: 'Catatan',
                              value: _detail!['catatan'] ?? '-',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Harga Akhir ──────────────────────
                    if (_detail!['harga_akhir'] != null)
                      _InfoCard(
                        title: 'Pembayaran',
                        icon: Icons.payments_outlined,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Pembayaran',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                'Rp ${_detail!['harga_akhir'].toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                style: const TextStyle(
                                  color: Color(0xFF1565C0),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    if (_detail!['status'] == 'selesai' && !_sudahUlasan)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _bukaUlasan,
                          icon: const Icon(Icons.rate_review_outlined),
                          label: const Text(
                            'Beri Ulasan Teknisi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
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

                    if (_detail!['status'] == 'pending')
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: _isBatalkan
                            ? const Center(child: CircularProgressIndicator())
                            : OutlinedButton.icon(
                                onPressed: _batalkanPesanan,
                                icon: const Icon(
                                  Icons.cancel_outlined,
                                  color: Colors.red,
                                ),
                                label: const Text(
                                  'Batalkan Pesanan',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.red),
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
class _StatusBanner extends StatelessWidget {
  final String status;
  const _StatusBanner({required this.status});

  Color _warna() {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'diterima':
        return Colors.blue;
      case 'menuju_lokasi':
        return Colors.purple;
      case 'dalam_pengerjaan':
        return Colors.indigo;
      case 'selesai':
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _label() {
    switch (status) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'diterima':
        return 'Pesanan Diterima';
      case 'menuju_lokasi':
        return 'Teknisi Menuju Lokasi';
      case 'dalam_pengerjaan':
        return 'Sedang Dikerjakan';
      case 'selesai':
        return 'Servis Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  IconData _icon() {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'diterima':
        return Icons.check_circle;
      case 'menuju_lokasi':
        return Icons.directions_car;
      case 'dalam_pengerjaan':
        return Icons.build;
      case 'selesai':
        return Icons.task_alt;
      case 'dibatalkan':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _warna().withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warna().withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(_icon(), color: _warna(), size: 48),
          const SizedBox(height: 8),
          Text(
            _label(),
            style: TextStyle(
              color: _warna(),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _InfoCard({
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey, size: 18),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeknisiInfo extends StatelessWidget {
  final Map<String, dynamic> teknisi;
  const _TeknisiInfo({required this.teknisi});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE3F2FD),
            child: Text(
              (teknisi['nama'] ?? 'T').substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teknisi['nama'] ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${teknisi['rata_rating'] ?? 0}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.phone_outlined,
                      color: Colors.grey,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      teknisi['telepon'] ?? '-',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
