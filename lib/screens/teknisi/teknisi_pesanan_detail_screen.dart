import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/teknisi_pesanan_provider.dart';
import '../../models/pesanan_model.dart';

class TeknisiPesananDetailScreen extends StatefulWidget {
  final int idPesanan;
  const TeknisiPesananDetailScreen({super.key, required this.idPesanan});

  @override
  State<TeknisiPesananDetailScreen> createState() =>
      _TeknisiPesananDetailScreenState();
}

class _TeknisiPesananDetailScreenState
    extends State<TeknisiPesananDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeknisiPesananProvider>().ambilDetailPesanan(
        widget.idPesanan,
      );
    });
  }

  Future<void> _handleStatusAction(
    TeknisiPesananProvider provider,
    PesananModel pesanan,
  ) async {
    if (pesanan.status == 'pending') {
      final success = await provider.terimaPesanan(pesanan.id);
      if (success) {
        provider.ambilDetailPesanan(pesanan.id);
      }
    } else if (pesanan.status == 'diterima') {
      await _updateStatus(provider, pesanan.id, 'menuju_lokasi');
    } else if (pesanan.status == 'menuju_lokasi') {
      await _updateStatus(provider, pesanan.id, 'dalam_pengerjaan');
    } else if (pesanan.status == 'dalam_pengerjaan') {
      await _updateStatus(provider, pesanan.id, 'selesai');
    }
  }

  Future<void> _updateStatus(
    TeknisiPesananProvider provider,
    int id,
    String status,
  ) async {
    final success = await provider.updateStatus(id, status);
    if (success) {
      provider.ambilDetailPesanan(id);
      provider.ambilPesanan();
    }
  }

  String _nextButtonLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Terima Pesanan';
      case 'diterima':
        return 'Berangkat ke Lokasi';
      case 'menuju_lokasi':
        return 'Mulai Pengerjaan';
      case 'dalam_pengerjaan':
        return 'Selesaikan Pekerjaan';
      default:
        return 'Perbarui';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: const Color(0xFF1565C0),
      ),
      body: Consumer<TeknisiPesananProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading && provider.detailPesanan == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final pesanan = provider.detailPesanan;
          if (pesanan == null) {
            return const Center(child: Text('Detail pesanan tidak ditemukan.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailItem(label: 'ID Pesanan', value: pesanan.id.toString()),
                const SizedBox(height: 12),
                _DetailItem(label: 'Status', value: pesanan.status),
                const SizedBox(height: 12),
                _DetailItem(
                  label: 'Tanggal Servis',
                  value: pesanan.tanggalServis,
                ),
                const SizedBox(height: 12),
                _DetailItem(label: 'Jam Servis', value: pesanan.jamServis),
                const SizedBox(height: 12),
                _DetailItem(label: 'Catatan', value: pesanan.catatan ?? '-'),
                const SizedBox(height: 12),
                _DetailItem(
                  label: 'Harga Akhir',
                  value: pesanan.hargaAkhir != null
                      ? 'Rp ${pesanan.hargaAkhir}'
                      : '-',
                ),
                const SizedBox(height: 24),
                if (!['selesai', 'dibatalkan'].contains(pesanan.status))
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () => _handleStatusAction(provider, pesanan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _nextButtonLabel(pesanan.status),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
