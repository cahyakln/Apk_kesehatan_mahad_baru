import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'tambah_perawatan_page.dart';

class PerawatanPage extends StatefulWidget {
  const PerawatanPage({super.key});

  @override
  State<PerawatanPage> createState() => _PerawatanPageState();
}

class _PerawatanPageState extends State<PerawatanPage> {
  late Future<List<Map<String, dynamic>>> _dataPerawatan;

  @override
  void initState() {
    super.initState();
    _dataPerawatan = SupabaseService.getPerawatan();
  }

  Future<void> _refreshData() async {
    setState(() {
      _dataPerawatan = SupabaseService.getPerawatan();
    });

    await _dataPerawatan;
  }

  String _formatTanggal(dynamic value) {
    if (value == null) {
      return '-';
    }

    final tanggal = DateTime.tryParse(value.toString());

    if (tanggal == null) {
      return value.toString();
    }

    final local = tanggal.toLocal();

    final hari = local.day.toString().padLeft(2, '0');
    final bulan = local.month.toString().padLeft(2, '0');
    final tahun = local.year.toString();

    final jam = local.hour.toString().padLeft(2, '0');
    final menit = local.minute.toString().padLeft(2, '0');

    return '$hari/$bulan/$tahun • $jam:$menit';
  }

  Future<String?> _getFotoUrl(String? fotoUrl) async {
    if (fotoUrl == null || fotoUrl.isEmpty) {
      return null;
    }

    try {
      return await SupabaseService.getFotoPerawatanUrl(fotoUrl);
    } catch (_) {
      return null;
    }
  }

  Future<void> _selesaikanPerawatan(int perawatanId) async {
    try {
      await SupabaseService.selesaikanPerawatan(
        perawatanId: perawatanId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Perawatan berhasil diselesaikan',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _refreshData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyelesaikan perawatan: $e',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF174A3A);
    const ivory = Color(0xFFF8F7F1);
    const textDark = Color(0xFF202820);
    const textSoft = Color(0xFF788078);

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Perawatan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dataPerawatan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refreshData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 160),
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Gagal mengambil data perawatan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: textSoft,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.healing_outlined,
                    size: 70,
                    color: primary,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada data perawatan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Data mahasantri yang sedang dirawat akan muncul di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textSoft,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final perawatan = data[index];

                final mahasantri =
                    perawatan['mahasantri'] as Map<String, dynamic>?;

                final nama =
                    mahasantri?['nama']?.toString() ?? '-';

                final jenisKelamin =
                    mahasantri?['jenis_kelamin']?.toString() ?? '-';

                final keluhan =
                    perawatan['keluhan']?.toString() ?? '-';

                final status =
                    perawatan['status']?.toString() ?? '-';

                final fotoUrl =
                    perawatan['foto_url']?.toString();

                final catatan =
                    perawatan['catatan']?.toString() ?? '';

                final tanggalMulai =
                    _formatTanggal(perawatan['tanggal_mulai']);

                final sedangDirawat = status == 'dirawat';

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                color: primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nama,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    jenisKelamin,
                                    style: const TextStyle(
                                      color: textSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 16,
                                        color: primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          'Mulai: $tanggalMulai',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: textSoft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: sedangDirawat
                                    ? Colors.orange.withValues(alpha: 0.12)
                                    : Colors.green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                sedangDirawat
                                    ? 'Dirawat'
                                    : 'Selesai',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: sedangDirawat
                                      ? Colors.orange.shade800
                                      : Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.sick_outlined,
                                color: primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Keluhan',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      keluhan,
                                      style: const TextStyle(
                                        color: textSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (catatan.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Catatan: $catatan',
                            style: const TextStyle(
                              color: textSoft,
                              fontSize: 13,
                            ),
                          ),
                        ],

                        if (fotoUrl != null && fotoUrl.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          const Text(
                            'Foto Bukti Perawatan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FutureBuilder<String?>(
                            future: _getFotoUrl(fotoUrl),
                            builder: (context, fotoSnapshot) {
                              if (fotoSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Container(
                                  height: 180,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              final url = fotoSnapshot.data;

                              if (url == null || url.isEmpty) {
                                return Container(
                                  height: 100,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Foto tidak dapat ditampilkan',
                                      style: TextStyle(
                                        color: textSoft,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              return ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  url,
                                  width: double.infinity,
                                  height: 220,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 100,
                                      width: double.infinity,
                                      color: primary.withValues(alpha: 0.06),
                                      child: const Center(
                                        child: Text(
                                          'Gagal memuat foto',
                                          style: TextStyle(
                                            color: textSoft,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                        
                        if (sedangDirawat) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _selesaikanPerawatan(
                                  int.parse(perawatan['id'].toString()),
                                );
                              },
                              icon: const Icon(
                                Icons.check_circle_outline,
                              ),
                              label: const Text(
                                'Selesaikan Perawatan',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        onPressed: () async {
        final hasil = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const TambahPerawatanPage(),
        ),
        );

        if (hasil == true) {
        _refreshData();
        }
    },
    icon: const Icon(Icons.add),
    label: const Text('Tambah'),
    ),
    );
  }
}