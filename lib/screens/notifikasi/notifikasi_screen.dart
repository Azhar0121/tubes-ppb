import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notifikasi_provider.dart';
import '../../models/notifikasi_model.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotifikasiProvider>().ambilNotifikasi();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor:           const Color(0xFF1565C0),
        foregroundColor:           Colors.white,
        elevation:                 0,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () =>
                context.read<NotifikasiProvider>().tandaiSemuaDibaca(),
            child: const Text(
              'Baca Semua',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
      body: Consumer<NotifikasiProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.notifikasi.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_outlined,
                    size:  80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada notifikasi',
                    style: TextStyle(
                      color:    Colors.grey[500],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<NotifikasiProvider>().ambilNotifikasi(),
            child: ListView.separated(
              padding:   const EdgeInsets.all(16),
              itemCount: provider.notifikasi.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) =>
                  _NotifikasiCard(notif: provider.notifikasi[i]),
            ),
          );
        },
      ),
    );
  }
}

class _NotifikasiCard extends StatelessWidget {
  final NotifikasiModel notif;
  const _NotifikasiCard({required this.notif});

  IconData _getIcon(String tipe) {
    switch (tipe) {
      case 'pesanan_baru':      return Icons.add_circle_outline;
      case 'pesanan_diterima':  return Icons.check_circle_outline;
      case 'pesanan_ditolak':   return Icons.cancel_outlined;
      case 'pesanan_dibatalkan':return Icons.cancel_outlined;
      case 'update_status':     return Icons.update;
      default:                  return Icons.notifications_outlined;
    }
  }

  Color _getColor(String tipe) {
    switch (tipe) {
      case 'pesanan_baru':      return Colors.blue;
      case 'pesanan_diterima':  return Colors.green;
      case 'pesanan_ditolak':   return Colors.red;
      case 'pesanan_dibatalkan':return Colors.red;
      case 'update_status':     return Colors.orange;
      default:                  return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!notif.isDibaca) {
          context.read<NotifikasiProvider>().tandaiDibaca(notif.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.isDibaca ? Colors.white : const Color(0xFFE3F2FD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: notif.isDibaca
                ? Colors.transparent
                : const Color(0xFF1565C0).withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset:     const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:        _getColor(notif.tipe).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getIcon(notif.tipe),
                color: _getColor(notif.tipe),
                size:  22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notif.judul,
                          style: TextStyle(
                            fontWeight: notif.isDibaca
                                ? FontWeight.w500
                                : FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!notif.isDibaca)
                        Container(
                          width:  8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color:  Color(0xFF1565C0),
                            shape:  BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.isi,
                    style: const TextStyle(
                      color:   Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notif.createdAt.substring(0, 16).replaceAll('T', ' '),
                    style: const TextStyle(
                      color:   Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}