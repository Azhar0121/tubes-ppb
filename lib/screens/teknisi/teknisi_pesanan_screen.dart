import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/teknisi_pesanan_provider.dart';
import '../../models/pesanan_model.dart';
import 'teknisi_pesanan_detail_screen.dart';

class TeknisiPesananScreen extends StatefulWidget {
  const TeknisiPesananScreen({super.key});

  @override
  State<TeknisiPesananScreen> createState() => _TeknisiPesananScreenState();
}

class _TeknisiPesananScreenState extends State<TeknisiPesananScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _statusTab = [
    'Semua',
    'pending',
    'diterima',
    'menuju_lokasi',
    'dalam_pengerjaan',
    'selesai',
    'dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTab.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeknisiPesananProvider>().ambilPesanan();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Pesanan Teknisi',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabAlignment: TabAlignment.start,
          tabs: _statusTab.map((s) {
            final label = s == 'Semua'
                ? 'Semua'
                : s == 'pending'
                ? 'Menunggu'
                : s == 'diterima'
                ? 'Diterima'
                : s == 'menuju_lokasi'
                ? 'Menuju'
                : s == 'dalam_pengerjaan'
                ? 'Proses'
                : s == 'selesai'
                ? 'Selesai'
                : 'Dibatalkan';
            return Tab(text: label);
          }).toList(),
        ),
      ),
      body: Consumer<TeknisiPesananProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: _statusTab.map((status) {
              final list = status == 'Semua'
                  ? provider.pesanan
                  : provider.pesanan.where((p) => p.status == status).toList();

              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada pesanan',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => provider.ambilPesanan(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) => _PesananCard(pesanan: list[i]),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _PesananCard extends StatelessWidget {
  final PesananModel pesanan;
  const _PesananCard({required this.pesanan});

  Color _statusColor(String status) {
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

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'diterima':
        return 'Diterima';
      case 'menuju_lokasi':
        return 'Menuju';
      case 'dalam_pengerjaan':
        return 'Proses';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TeknisiPesananDetailScreen(idPesanan: pesanan.id),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${pesanan.id.toString().padLeft(4, '0')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(pesanan.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(pesanan.status),
                    style: TextStyle(
                      color: _statusColor(pesanan.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  pesanan.tanggalServis.substring(0, 10),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  pesanan.jamServis,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (pesanan.catatan != null && pesanan.catatan!.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Catatan: ${pesanan.catatan}',
                style: const TextStyle(color: Colors.black87, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
