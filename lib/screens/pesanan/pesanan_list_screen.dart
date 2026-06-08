import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pesanan_provider.dart';
import '../../models/pesanan_model.dart';
import 'pesanan_detail_screen.dart';
import 'buat_pesanan_screen.dart';

class PesananListScreen extends StatefulWidget {
  const PesananListScreen({super.key});

  @override
  State<PesananListScreen> createState() => _PesananListScreenState();
}

class _PesananListScreenState extends State<PesananListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _statusTab = [
    'Semua', 'pending', 'diterima', 'menuju_lokasi',
    'dalam_pengerjaan', 'selesai', 'dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTab.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PesananProvider>().ambilPesanan();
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
          'Pesanan Saya',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation:       0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller:         _tabController,
          isScrollable:       true,
          labelColor:         Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor:     Colors.white,
          tabAlignment:       TabAlignment.start,
          tabs: _statusTab.map((s) {
            final label = s == 'Semua'              ? 'Semua'
                        : s == 'pending'            ? 'Menunggu'
                        : s == 'diterima'           ? 'Diterima'
                        : s == 'menuju_lokasi'      ? 'Menuju'
                        : s == 'dalam_pengerjaan'   ? 'Proses'
                        : s == 'selesai'            ? 'Selesai'
                        : 'Dibatalkan';
            return Tab(text: label);
          }).toList(),
        ),
      ),
      body: Consumer<PesananProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return TabBarView(
            controller: _tabController,
            children: _statusTab.map((status) {
              final list = status == 'Semua'
                  ? provider.pesanan
                  : provider.pesanan
                      .where((p) => p.status == status)
                      .toList();

              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size:  64,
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
                onRefresh: () =>
                    context.read<PesananProvider>().ambilPesanan(),
                child: ListView.separated(
                  padding:   const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) => _PesananCard(pesanan: list[i]),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BuatPesananScreen()),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        icon:  const Icon(Icons.add),
        label: const Text('Pesan Servis'),
      ),
    );
  }
}

class _PesananCard extends StatelessWidget {
  final PesananModel pesanan;
  const _PesananCard({required this.pesanan});

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':          return Colors.orange;
      case 'diterima':         return Colors.blue;
      case 'menuju_lokasi':    return Colors.purple;
      case 'dalam_pengerjaan': return Colors.indigo;
      case 'selesai':          return Colors.green;
      case 'dibatalkan':       return Colors.red;
      default:                 return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':          return 'Menunggu';
      case 'diterima':         return 'Diterima';
      case 'menuju_lokasi':    return 'Teknisi Menuju';
      case 'dalam_pengerjaan': return 'Sedang Dikerjakan';
      case 'selesai':          return 'Selesai';
      case 'dibatalkan':       return 'Dibatalkan';
      default:                 return status;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'pending':          return Icons.schedule;
      case 'diterima':         return Icons.check_circle_outline;
      case 'menuju_lokasi':    return Icons.directions_car_outlined;
      case 'dalam_pengerjaan': return Icons.build_outlined;
      case 'selesai':          return Icons.task_alt;
      case 'dibatalkan':       return Icons.cancel_outlined;
      default:                 return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PesananDetailScreen(idPesanan: pesanan.id),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${pesanan.id.toString().padLeft(4, '0')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize:   16,
                    color:      Color(0xFF1A1A2E),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical:   4,
                  ),
                  decoration: BoxDecoration(
                    color:        _statusColor(pesanan.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _statusIcon(pesanan.status),
                        size:  14,
                        color: _statusColor(pesanan.status),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _statusLabel(pesanan.status),
                        style: TextStyle(
                          color:      _statusColor(pesanan.status),
                          fontSize:   12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size:  16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  pesanan.tanggalServis.substring(0, 10),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.access_time,
                  size:  16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  pesanan.jamServis.substring(0, 5),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            if (pesanan.catatan != null && pesanan.catatan!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.note_outlined,
                    size:  16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      pesanan.catatan!,
                      style: const TextStyle(
                        color:   Colors.grey,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (pesanan.hargaAkhir != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    size:  16,
                    color: Color(0xFF1565C0),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Rp ${pesanan.hargaAkhir.toString().replaceAllMapped(
                          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                          (m) => '${m[1]}.',
                        )}',
                    style: const TextStyle(
                      color:      Color(0xFF1565C0),
                      fontWeight: FontWeight.bold,
                      fontSize:   13,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Lihat Detail',
                  style: TextStyle(
                    color:      Color(0xFF1565C0),
                    fontWeight: FontWeight.w600,
                    fontSize:   13,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_ios,
                  size:  12,
                  color: Color(0xFF1565C0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}