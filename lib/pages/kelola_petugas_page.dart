import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class KelolaPetugasPage extends StatefulWidget {
  const KelolaPetugasPage({super.key});

  @override
  State<KelolaPetugasPage> createState() => _KelolaPetugasPageState();
}

class _KelolaPetugasPageState extends State<KelolaPetugasPage> {
  List<Map<String, dynamic>> _petugas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPetugas();
  }

  Future<void> _loadPetugas() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await SupabaseService.getDaftarPetugas();

      if (!mounted) return;

      setState(() {
        _petugas = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat data petugas: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _setujuiPetugas(
    Map<String, dynamic> petugas,
  ) async {
    final nama = petugas['nama_lengkap']?.toString() ?? 'Petugas';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Setujui Akun?'),
          content: Text(
            'Apakah akun $nama akan disetujui dan diaktifkan?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Setujui'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await SupabaseService.setujuiPetugas(
        userId: petugas['id'].toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Akun $nama berhasil disetujui.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await _loadPetugas();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyetujui akun: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _hapusProfil(
    Map<String, dynamic> petugas,
  ) async {
    final nama = petugas['nama_lengkap']?.toString() ?? 'Petugas';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Data?'),
          content: Text(
            'Hapus data profil $nama dari daftar petugas?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await SupabaseService.hapusProfilPetugas(
        userId: petugas['id'].toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Data profil $nama berhasil dihapus.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await _loadPetugas();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus data: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _warnaStatus(String status) {
    if (status == 'aktif') {
      return Colors.green;
    }

    return Colors.orange;
  }

  String _teksStatus(String status) {
    if (status == 'aktif') {
      return 'AKTIF';
    }

    return 'MENUNGGU';
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF174A3A);
    const gold = Color(0xFFF2C230);
    const ivory = Color(0xFFF8F7F1);

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kelola Akun Petugas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadPetugas,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primary,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadPetugas,
              color: primary,
              child: _petugas.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 150),
                        Icon(
                          Icons.people_outline,
                          size: 70,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Center(
                          child: Text(
                            'Belum ada akun petugas.',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: gold.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings,
                                  color: gold,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Manajemen Petugas',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${_petugas.length} akun petugas terdaftar',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        ..._petugas.map(
                          (petugas) => _buildPetugasCard(petugas),
                        ),
                      ],
                    ),
            ),
    );
  }

  Widget _buildPetugasCard(
    Map<String, dynamic> petugas,
  ) {
    const primary = Color(0xFF174A3A);

    final nama =
        petugas['nama_lengkap']?.toString() ?? '-';

    final username =
        petugas['username']?.toString() ?? '-';

    final status =
        petugas['status']?.toString() ?? 'menunggu';

    final warnaStatus = _warnaStatus(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: primary,
                  size: 28,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202820),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@$username',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF788078),
                      ),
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
                  color: warnaStatus.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _teksStatus(status),
                  style: TextStyle(
                    color: warnaStatus,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              if (status != 'aktif')
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _setujuiPetugas(petugas);
                    },
                    icon: const Icon(
                      Icons.check_circle_outline,
                      size: 18,
                    ),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              if (status != 'aktif')
                const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _hapusProfil(petugas);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                  ),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(
                      color: Colors.red,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}