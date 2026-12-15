import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'tambah_obat_page.dart';

class DaftarObatPage extends StatefulWidget {
  const DaftarObatPage({super.key});

  @override
  State<DaftarObatPage> createState() => _DaftarObatPageState();
}

class _DaftarObatPageState extends State<DaftarObatPage> {
  late Future<List<Map<String, dynamic>>> _dataObat;

  @override
  void initState() {
    super.initState();
    _dataObat = SupabaseService.getObat();
  }

  Future<void> _refreshData() async {
    setState(() {
      _dataObat = SupabaseService.getObat();
    });

    await _dataObat;
  }

  Future<void> _hapusObat(
    int obatId,
    String namaObat,
  ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Obat'),
          content: Text(
            'Apakah kamu yakin ingin menghapus obat "$namaObat"?',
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
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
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
      await SupabaseService.hapusObat(
        obatId: obatId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Obat berhasil dihapus'),
        ),
      );

      await _refreshData();
    } catch (e) {
      if (!mounted) return;

      final pesanError = e.toString();

      if (pesanError.contains('pengobatan_obat_fkey') ||
          pesanError.contains('foreign key constraint')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Obat tidak dapat dihapus karena sudah digunakan dalam riwayat pengambilan obat.',
            ),
            duration: Duration(seconds: 4),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menghapus obat: $e',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Obat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Obat',
            onPressed: () async {
              final hasil = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TambahObatPage(),
                ),
              );

              if (hasil == true) {
                await _refreshData();
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dataObat,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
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
                physics:
                    const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Icon(
                    Icons.medication_outlined,
                    size: 70,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada data obat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Tambahkan obat terlebih dahulu.',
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
                final obat = data[index];

                final obatId =
                    (obat['id'] as num).toInt();

                final namaObat =
                    obat['nama_obat']?.toString() ?? '-';

                final kegunaan =
                    obat['kegunaan']?.toString() ?? '-';

                final fotoUrl =
                    obat['foto_url']?.toString();

                return Card(
                  margin:
                      const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.all(12),

                    leading:
                        fotoUrl != null &&
                                fotoUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(8),
                                child: Image.network(
                                  fotoUrl,
                                  width: 55,
                                  height: 55,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (
                                    context,
                                    error,
                                    stackTrace,
                                  ) {
                                    return const SizedBox(
                                      width: 55,
                                      height: 55,
                                      child: Icon(
                                        Icons
                                            .medication_outlined,
                                        size: 35,
                                      ),
                                    );
                                  },
                                ),
                              )
                            : const SizedBox(
                                width: 55,
                                height: 55,
                                child: Icon(
                                  Icons
                                      .medication_outlined,
                                  size: 35,
                                ),
                              ),

                    title: Text(
                      namaObat,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Padding(
                      padding:
                          const EdgeInsets.only(top: 4),
                      child: Text(kegunaan),
                    ),

                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          final hasil = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TambahObatPage(
                                obat: obat,
                              ),
                            ),
                          );

                          if (hasil == true) {
                            await _refreshData();
                          }
                        }

                        if (value == 'hapus') {
                          _hapusObat(
                            obatId,
                            namaObat,
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 10),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              SizedBox(width: 10),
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
    );
  }
}