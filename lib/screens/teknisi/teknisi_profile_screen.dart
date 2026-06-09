import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/teknisi_auth_provider.dart';

class TeknisiProfileScreen extends StatelessWidget {
  const TeknisiProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<TeknisiAuthProvider>();
    final teknisi = auth.teknisi;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Teknisi'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Akun',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _ProfileTile(label: 'Nama', value: teknisi?.nama ?? '-'),
            const SizedBox(height: 12),
            _ProfileTile(label: 'Email', value: teknisi?.email ?? '-'),
            const SizedBox(height: 12),
            _ProfileTile(label: 'Telepon', value: teknisi?.telepon ?? '-'),
            const SizedBox(height: 12),
            _ProfileTile(label: 'Kecamatan', value: teknisi?.lokasi ?? '-'),
            const SizedBox(height: 12),
            _ProfileTile(
              label: 'Pengalaman',
              value: teknisi != null ? '${teknisi.pengalamanTahun} tahun' : '-',
            ),
            const SizedBox(height: 12),
            _ProfileTile(
              label: 'Status',
              value:
                  teknisi?.statusKetersediaan.toUpperCase() ?? 'Belum tersedia',
            ),
            const SizedBox(height: 12),
            _ProfileTile(
              label: 'Verifikasi',
              value: teknisi?.isVerified == true ? 'Terverifikasi' : 'Menunggu',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  await auth.logout();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDE3C4B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Keluar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
