import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class UlasanScreen extends StatefulWidget {
  final int    idPesanan;
  final String namaTeknisi;
  const UlasanScreen({
    super.key,
    required this.idPesanan,
    required this.namaTeknisi,
  });

  @override
  State<UlasanScreen> createState() => _UlasanScreenState();
}

class _UlasanScreenState extends State<UlasanScreen> {
  final _komentarCtrl = TextEditingController();
  int  _rating        = 5;
  bool _isLoading     = false;

  @override
  void dispose() {
    _komentarCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirimUlasan() async {
    if (_komentarCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:         Text('Tulis komentar terlebih dahulu'),
          backgroundColor: Colors.orange,
          behavior:        SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await ApiService.post(
        '/pesanan/${widget.idPesanan}/ulasan',
        {
          'rating':   _rating,
          'komentar': _komentarCtrl.text.trim(),
        },
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (res['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:         Text('Ulasan berhasil dikirim. Terima kasih!'),
            backgroundColor: Colors.green,
            behavior:        SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:         Text(res['message'] ?? 'Gagal mengirim ulasan'),
            backgroundColor: Colors.red,
            behavior:        SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error kirim ulasan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Beri Ulasan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation:       0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Info Teknisi ────────────────────────────
            Container(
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
                children: [
                  CircleAvatar(
                    radius:          40,
                    backgroundColor: const Color(0xFFE3F2FD),
                    child: Text(
                      widget.namaTeknisi.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color:      Color(0xFF1565C0),
                        fontSize:   28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.namaTeknisi,
                    style: const TextStyle(
                      fontSize:   18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Bagaimana pengalaman servis AC Anda?',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Rating Bintang ──────────────────────────
            Container(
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
                children: [
                  const Text(
                    'Rating',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize:   16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: () => setState(() => _rating = i + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i < _rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size:  40,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _rating == 1 ? 'Sangat Buruk'
                        : _rating == 2 ? 'Buruk'
                        : _rating == 3 ? 'Cukup'
                        : _rating == 4 ? 'Baik'
                        : 'Sangat Baik',
                    style: TextStyle(
                      color:      _rating >= 4 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize:   16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Komentar ────────────────────────────────
            Container(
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
                children: [
                  const Text(
                    'Komentar',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize:   16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _komentarCtrl,
                    maxLines:   4,
                    decoration: InputDecoration(
                      hintText: 'Ceritakan pengalaman servis AC Anda...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled:    true,
                      fillColor: const Color(0xFFF5F5F5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Tombol Kirim ────────────────────────────
            SizedBox(
              width:  double.infinity,
              height: 52,
              child:  _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _kirimUlasan,
                      icon:  const Icon(Icons.send),
                      label: const Text(
                        'Kirim Ulasan',
                        style: TextStyle(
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
    );
  }
}