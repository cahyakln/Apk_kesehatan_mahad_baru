import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'tambah_mahasantri_page.dart';

class DaftarMahasantriPage extends StatefulWidget {
  const DaftarMahasantriPage({super.key});

  @override
  State<DaftarMahasantriPage> createState() => _DaftarMahasantriPageState();
}

class _DaftarMahasantriPageState extends State<DaftarMahasantriPage> {
  late Future<List<Map<String, dynamic>>> _dataMahasantri;

  @override
  void initState() {
    super.initState();
    _dataMahasantri = SupabaseService.getMahasantri();
  }

  Future<void> _refreshData() async {
    setState(() {
      _dataMahasantri = SupabaseService.getMahasantri();
    });

    await _dataMahasantri;
  }

  Future<void> _editMahasantri(
    Map<String, dynamic> mahasantri,
  ) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TambahMahasantriPage(
          mahasantri: mahasantri,
        ),
      ),
    );

    if (hasil == true) {
      await _refreshData();
    }
  }

  Future<void> _hapusMahasantri(
    Map<String, dynamic> mahasantri,
  ) async {
    final nama = mahasantri['nama']?.toString() ?? '-';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Mahasantri?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus data "$nama"?\n\n'
            'Data hanya dapat dihapus jika belum memiliki '
            'riwayat pengobatan atau perawatan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) {
      return;
    }

    try {
      await SupabaseService.hapusMahasantri(
        mahasantriId: (mahasantri['id'] as num).toInt(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Data "$nama" berhasil dihapus',
          ),
        ),
      );

      await _refreshData();
    } catch (e) {
      if (!mounted) return;

      String pesan = e.toString();

      if (pesan.contains('riwayat pengambilan obat')) {
        pesan =
            'Mahasantri tidak dapat dihapus karena sudah '
            'memiliki riwayat pengambilan obat.';
      } else if (pesan.contains('riwayat perawatan')) {
        pesan =
            'Mahasantri tidak dapat dihapus karena sudah '
            'memiliki riwayat perawatan.';
      } else {
        pesan = 'Gagal menghapus data: $e';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasantri'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dataMahasantri,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal mengambil data:\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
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
                  SizedBox(height: 180),
                  Icon(
                    Icons.people_outline,
                    size: 70,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada data mahasantri',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Tambahkan data mahasantri terlebih dahulu.',
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final mahasantri = data[index];

                final nama =
                    mahasantri['nama']?.toString() ?? '-';

                final jenisKelamin =
                    mahasantri['jenis_kelamin']?.toString() ?? '-';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        jenisKelamin == 'Putra'
                            ? Icons.person
                            : Icons.person_outline,
                      ),
                    ),
                    title: Text(
                      nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(jenisKelamin),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editMahasantri(mahasantri);
                        } else if (value == 'hapus') {
                          _hapusMahasantri(mahasantri);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 12),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline),
                              SizedBox(width: 12),
                              Text('Hapus'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const TambahMahasantriPage(),
            ),
          );

          if (hasil == true) {
            await _refreshData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}