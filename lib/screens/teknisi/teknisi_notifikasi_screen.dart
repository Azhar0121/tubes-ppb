import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/teknisi_notifikasi_provider.dart';

class TeknisiNotifikasiScreen extends StatefulWidget {
  const TeknisiNotifikasiScreen({super.key});

  @override
  State<TeknisiNotifikasiScreen> createState() =>
      _TeknisiNotifikasiScreenState();
}

class _TeknisiNotifikasiScreenState extends State<TeknisiNotifikasiScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeknisiNotifikasiProvider>().ambilNotifikasi();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi Teknisi'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<TeknisiNotifikasiProvider>(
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
                    Icons.notifications_none,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada notifikasi baru.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.ambilNotifikasi(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notifikasi.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = provider.notifikasi[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: item.isDibaca ? Colors.white : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isDibaca
                          ? Colors.grey.shade200
                          : Colors.blue.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.judul,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: item.isDibaca
                              ? Colors.black87
                              : Colors.blue[900],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(item.isi, style: TextStyle(color: Colors.grey[700])),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.createdAt,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                          if (!item.isDibaca)
                            GestureDetector(
                              onTap: () => provider.tandaiDibaca(item.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Tandai dibaca',
                                  style: TextStyle(
                                    color: Color(0xFF1565C0),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
