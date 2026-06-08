import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifikasi_provider.dart';
import '../../providers/layanan_provider.dart';
import '../../models/layanan_model.dart';
import '../pesanan/buat_pesanan_screen.dart';
import '../pesanan/pesanan_list_screen.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../profile/profile_screen.dart';
import '../../services/fcm_service.dart';
import '../../services/websocket_service.dart';
import '../../providers/pesanan_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _BerandaTab(),
    const PesananListScreen(),
    const NotifikasiScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      // Muat data awal
      await Future.wait([
        context.read<LayananProvider>().ambilLayanan(),
        context.read<NotifikasiProvider>().ambilNotifikasi(),
        context.read<PesananProvider>().ambilPesanan(),
      ]);

      if (!mounted) return;

      // Daftarkan FCM token
      try {
        await FcmService.daftarkanToken();
      } catch (e) {
        debugPrint('FCM token error: $e');
      }

      // WebSocket — tidak block UI jika gagal
      try {
        final auth = context.read<AuthProvider>();
        if (auth.pengguna != null && auth.token != null) {
          await WebSocketService.initialize();
          await WebSocketService.subscribePengguna(
            idPengguna: auth.pengguna!.id,
            token:      auth.token!,
            onEvent:    (data) {
              if (!mounted) return;
              final pesananId = int.tryParse(
                data['pesanan_id']?.toString() ?? '0',
              ) ?? 0;
              if (pesananId > 0) {
                context.read<PesananProvider>().updateStatusDariWebSocket(
                  pesananId,
                  data['status']?.toString() ?? '',
                );
                context.read<NotifikasiProvider>().ambilNotifikasi();
              }
            },
          );
        }
      } catch (e) {
        debugPrint('WebSocket error: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifProvider = context.watch<NotifikasiProvider>();

    return Scaffold(
      body: IndexedStack(
        index:    _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: [
          const NavigationDestination(
            icon:  Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon:  Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: notifProvider.belumDibaca > 0,
              label: Text('${notifProvider.belumDibaca}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: notifProvider.belumDibaca > 0,
              label: Text('${notifProvider.belumDibaca}'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Notifikasi',
          ),
          const NavigationDestination(
            icon:  Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ── Tab Beranda ──────────────────────────────────────────────
class _BerandaTab extends StatelessWidget {
  const _BerandaTab();

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final layanan = context.watch<LayananProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
                    begin:  Alignment.topLeft,
                    end:    Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft:  Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selamat Datang 👋',
                              style: TextStyle(
                                color:   Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              auth.pengguna?.nama ?? 'Pengguna',
                              style: const TextStyle(
                                color:      Colors.white,
                                fontSize:   20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Text(
                            (auth.pengguna?.nama ?? 'P')
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                              color:      Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Banner promo
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.ac_unit, color: Colors.white, size: 32),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Servis AC Profesional',
                                  style: TextStyle(
                                    color:      Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize:   16,
                                  ),
                                ),
                                Text(
                                  'Teknisi berpengalaman & bergaransi',
                                  style: TextStyle(
                                    color:   Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Judul Layanan ────────────────────────────────
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Pilih Layanan',
                  style: TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.bold,
                    color:      Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ),

            // ── Grid Layanan ─────────────────────────────────
            layanan.isLoading
                ? const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver:  SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:   2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing:  12,
                        childAspectRatio: 1.1,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _LayananCard(
                          layanan: layanan.layanan[index],
                        ),
                        childCount: layanan.layanan.length,
                      ),
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ── Card Layanan ─────────────────────────────────────────────
class _LayananCard extends StatelessWidget {
  final LayananModel layanan;
  const _LayananCard({required this.layanan});

  IconData _getIcon(String? namaIkon) {
    switch (namaIkon) {
      case 'wash':   return Icons.water_drop_outlined;
      case 'gas':    return Icons.air_outlined;
      case 'repair': return Icons.build_outlined;
      default:       return Icons.ac_unit_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BuatPesananScreen(
            layananDipilih: layanan,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:       Colors.black.withOpacity(0.05),
              blurRadius:  8,
              offset:      const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:        const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getIcon(layanan.namaIkon),
                color: const Color(0xFF1565C0),
                size:  28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              layanan.namaLayanan,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize:   13,
              ),
              textAlign: TextAlign.center,
              maxLines:  2,
              overflow:  TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Rp ${layanan.hargaMinimum ~/ 1000}k - ${layanan.hargaMaksimum ~/ 1000}k',
              style: const TextStyle(
                color:   Color(0xFF1565C0),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}