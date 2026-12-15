import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'daftar_mahasantri_page.dart';

class CatatPengambilanObatPage extends StatefulWidget {
  const CatatPengambilanObatPage({super.key});

  @override
  State<CatatPengambilanObatPage> createState() =>
      _CatatPengambilanObatPageState();
}

class _CatatPengambilanObatPageState
    extends State<CatatPengambilanObatPage> {
  final _formKey = GlobalKey<FormState>();

  // =========================
  // MAHASANTRI
  // =========================
  List<Map<String, dynamic>> _mahasantri = [];
  bool _loadingMahasantri = true;

  String? _selectedMahasantriId;

  bool _namaBaru = false;
  String _jenisKelaminBaru = 'Putra';

  final TextEditingController _mahasantriController =
      TextEditingController();

  // =========================
  // OBAT
  // =========================
  List<Map<String, dynamic>> _obat = [];
  bool _loadingObat = true;

  String? _selectedObatId;

  // =========================
  // KELUHAN
  // =========================
  final TextEditingController _keluhanController =
      TextEditingController();

  // =========================
  // SIMPAN
  // =========================
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _loadMahasantri();
    _loadObat();
  }

  // =========================
  // LOAD MAHASANTRI
  // =========================
  Future<void> _loadMahasantri() async {
    try {
      final data = await SupabaseService.getMahasantri();

      if (!mounted) return;

      setState(() {
        _mahasantri = data;
        _loadingMahasantri = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingMahasantri = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat data mahasantri: $e',
          ),
        ),
      );
    }
  }

  // =========================
  // LOAD OBAT
  // =========================
  Future<void> _loadObat() async {
    try {
      final data = await SupabaseService.getObat();

      if (!mounted) return;

      setState(() {
        _obat = data;
        _loadingObat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingObat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat data obat: $e',
          ),
        ),
      );
    }
  }

  // =========================
  // HASIL PENCARIAN
  // =========================
  List<Map<String, dynamic>> get _hasilPencarian {
    final keyword =
        _mahasantriController.text.trim().toLowerCase();

    if (keyword.isEmpty) {
      return [];
    }

    return _mahasantri.where((mahasiswa) {
      final nama =
          mahasiswa['nama']?.toString().toLowerCase() ?? '';

      return nama.contains(keyword);
    }).toList();
  }

  // =========================
  // OBAT TERPILIH
  // =========================
  Map<String, dynamic>? get _obatTerpilih {
    if (_selectedObatId == null) {
      return null;
    }

    for (final obat in _obat) {
      if (obat['id'].toString() == _selectedObatId) {
        return obat;
      }
    }

    return null;
  }

  // =========================
  // PILIH MAHASANTRI LAMA
  // =========================
  void _pilihMahasantri(
    Map<String, dynamic> mahasiswa,
  ) {
    setState(() {
      _selectedMahasantriId =
          mahasiswa['id'].toString();

      _mahasantriController.text =
          mahasiswa['nama']?.toString() ?? '';

      _namaBaru = false;
    });

    FocusScope.of(context).unfocus();
  }

  // =========================
  // KETIKA NAMA DIKETIK
  // =========================
  void _ubahNamaMahasantri(String value) {
    final keyword = value.trim().toLowerCase();

    if (keyword.isEmpty) {
      setState(() {
        _selectedMahasantriId = null;
        _namaBaru = false;
      });

      return;
    }

    final ditemukan = _mahasantri.where((mahasiswa) {
      final nama =
          mahasiswa['nama']?.toString().toLowerCase() ?? '';

      return nama == keyword;
    }).toList();

    setState(() {
      _selectedMahasantriId = null;
      _namaBaru = ditemukan.isEmpty;
    });
  }

  // =========================
  // PILIH OBAT
  // =========================
  void _pilihObat(String id) {
    setState(() {
      _selectedObatId = id;
    });
  }

  // =========================
  // SIMPAN CATATAN
  // =========================
  Future<void> _simpanCatatan() async {
    if (_saving) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedObatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih obat terlebih dahulu',
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      int mahasantriId;

      // =========================
      // MAHASANTRI BARU
      // =========================
      if (_namaBaru) {
        mahasantriId =
            await SupabaseService.tambahMahasantri(
          nama: _mahasantriController.text.trim(),
          jenisKelamin: _jenisKelaminBaru,
        );
      }

      // =========================
      // MAHASANTRI LAMA
      // =========================
      else {
        if (_selectedMahasantriId == null) {
          if (!mounted) return;

          setState(() {
            _saving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Silakan pilih mahasantri terlebih dahulu',
              ),
            ),
          );

          return;
        }

        mahasantriId =
            int.parse(_selectedMahasantriId!);
      }

      // =========================
      // SIMPAN PENGOBATAN
      // =========================
      await SupabaseService.tambahPengobatan(
        mahasantriId: mahasantriId,
        obatId: int.parse(_selectedObatId!),
        catatan: _keluhanController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Catatan pengambilan obat berhasil disimpan',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan catatan: $e',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _mahasantriController.dispose();
    _keluhanController.dispose();

    super.dispose();
  }

  // =========================
  // BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    final hasilPencarian = _hasilPencarian;
    final obatTerpilih = _obatTerpilih;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F1),
      appBar: AppBar(
        title: const Text(
          'Catat Pengambilan Obat',
        ),
        backgroundColor: const Color(0xFF174A3A),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // =========================
              // JUDUL
              // =========================
              const Text(
                'Data Pengambilan Obat',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF174A3A),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Catat mahasantri yang datang untuk mengambil atau mendapatkan obat.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF788078),
                ),
              ),

              const SizedBox(height: 24),
            // =========================
            // DATA MAHASANTRI
            // =========================
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE2E7E3),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1ED),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.people_outline,
                    color: Color(0xFF174A3A),
                  ),
                ),
                title: const Text(
                  'Data Mahasantri',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202820),
                  ),
                ),
                subtitle: const Text(
                  'Lihat, edit, atau hapus data mahasantri',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF788078),
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF174A3A),
                ),
                onTap: _saving
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const DaftarMahasantriPage(),
                          ),
                        );

                        if (!mounted) return;

                        await _loadMahasantri();
                      },
              ),
            ),

            const SizedBox(height: 24),

            // =========================
            // NAMA MAHASANTRI
            // =========================
              const Text(
                'Nama Mahasantri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202820),
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _mahasantriController,
                enabled: !_loadingMahasantri &&
                    !_saving,
                textCapitalization:
                    TextCapitalization.words,
                decoration: InputDecoration(
                  hintText:
                      'Ketik nama mahasantri...',
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: Color(0xFF174A3A),
                  ),
                  suffixIcon:
                      _mahasantriController
                              .text
                              .isNotEmpty
                          ? IconButton(
                              onPressed: _saving
                                  ? null
                                  : () {
                                      setState(() {
                                        _mahasantriController
                                            .clear();

                                        _selectedMahasantriId =
                                            null;

                                        _namaBaru = false;
                                      });
                                    },
                              icon: const Icon(
                                Icons.clear,
                              ),
                            )
                          : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: _ubahNamaMahasantri,
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Nama mahasantri wajib diisi';
                  }

                  if (_selectedMahasantriId == null &&
                      !_namaBaru) {
                    return 'Pilih nama mahasantri';
                  }

                  return null;
                },
              ),

              if (_loadingMahasantri)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child:
                        CircularProgressIndicator(),
                  ),
                ),

              // =========================
              // HASIL PENCARIAN
              // =========================
              if (!_loadingMahasantri &&
                  _mahasantriController
                      .text
                      .trim()
                      .isNotEmpty &&
                  hasilPencarian.isNotEmpty &&
                  _selectedMahasantriId == null)
                Container(
                  margin:
                      const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  child: Column(
                    children:
                        hasilPencarian.map((mahasiswa) {
                      return ListTile(
                        leading:
                            const CircleAvatar(
                          backgroundColor:
                              Color(0xFFE8F1ED),
                          child: Icon(
                            Icons.person,
                            color:
                                Color(0xFF174A3A),
                          ),
                        ),
                        title: Text(
                          mahasiswa['nama']
                                  ?.toString() ??
                              '',
                        ),
                        subtitle: Text(
                          mahasiswa['jenis_kelamin']
                                  ?.toString() ??
                              '',
                        ),
                        trailing: const Icon(
                          Icons.check_circle_outline,
                          color:
                              Color(0xFF174A3A),
                        ),
                        onTap: _saving
                            ? null
                            : () {
                                _pilihMahasantri(
                                  mahasiswa,
                                );
                              },
                      );
                    }).toList(),
                  ),
                ),

              // =========================
              // NAMA BARU
              // =========================
              if (!_loadingMahasantri &&
                  _namaBaru &&
                  _mahasantriController
                      .text
                      .trim()
                      .isNotEmpty)
                Container(
                  width: double.infinity,
                  margin:
                      const EdgeInsets.only(top: 8),
                  padding:
                      const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          const Color(0xFFE2E7E3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_add_alt_1,
                            color:
                                Color(0xFF174A3A),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Nama baru: ${_mahasantriController.text.trim()}',
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    Color(0xFF202820),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        initialValue:
                            _jenisKelaminBaru,
                        decoration:
                            InputDecoration(
                          labelText:
                              'Jenis Kelamin',
                          prefixIcon:
                              const Icon(
                            Icons.wc_outlined,
                            color:
                                Color(0xFF174A3A),
                          ),
                          filled: true,
                          fillColor:
                              const Color(
                                  0xFFF8F7F1),
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        12),
                            borderSide:
                                BorderSide.none,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Putra',
                            child:
                                Text('Putra'),
                          ),
                          DropdownMenuItem(
                            value: 'Putri',
                            child:
                                Text('Putri'),
                          ),
                        ],
                        onChanged: _saving
                            ? null
                            : (value) {
                                if (value == null) {
                                  return;
                                }

                                setState(() {
                                  _jenisKelaminBaru =
                                      value;
                                });
                              },
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Mahasantri ini akan otomatis ditambahkan ketika catatan disimpan.',
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              Color(0xFF788078),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // =========================
              // KELUHAN
              // =========================
              const Text(
                'Keluhan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202820),
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _keluhanController,
                enabled: !_saving,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Contoh: Demam, pusing, batuk...',
                  prefixIcon: const Icon(
                    Icons.sick_outlined,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Keluhan wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              // =========================
              // OBAT
              // =========================
              const Text(
                'Pilih Obat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202820),
                ),
              ),

              const SizedBox(height: 10),

              if (_loadingObat)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child:
                        CircularProgressIndicator(),
                  ),
                )
              else if (_obat.isEmpty)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.medication_outlined,
                        size: 42,
                        color:
                            Color(0xFF174A3A),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada data obat',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Tambahkan obat melalui menu Data Obat.',
                        textAlign:
                            TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color:
                              Color(0xFF788078),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: _obat.map((obat) {
                    final id =
                        obat['id'].toString();

                    final nama =
                        obat['nama_obat']
                                ?.toString() ??
                            '';

                    final kegunaan =
                        obat['kegunaan']
                                ?.toString() ??
                            '';

                    final foto =
                        obat['foto_url']
                                ?.toString() ??
                            '';

                    final dipilih =
                        _selectedObatId == id;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(16),
                        onTap: _saving
                            ? null
                            : () {
                                _pilihObat(id);
                              },
                        child: Container(
                          width: double.infinity,
                          margin:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),
                          padding:
                              const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(
                                    16),
                            border: Border.all(
                              color: dipilih
                                  ? const Color(
                                      0xFF174A3A)
                                  : const Color(
                                      0xFFE2E7E3),
                              width:
                                  dipilih ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              // FOTO OBAT
                              ClipRRect(
                                borderRadius:
                                    BorderRadius
                                        .circular(12),
                                child: foto.isNotEmpty
                                    ? Image.network(
                                        foto,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return _fotoPlaceholder();
                                        },
                                      )
                                    : _fotoPlaceholder(),
                              ),

                              const SizedBox(width: 12),

                              // NAMA + KEGUNAAN
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    Text(
                                      nama,
                                      style:
                                          const TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                            FontWeight.bold,
                                        color:
                                            Color(
                                                0xFF202820),
                                      ),
                                    ),
                                    const SizedBox(
                                        height: 5),
                                    Text(
                                      kegunaan,
                                      maxLines: 2,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                      style:
                                          const TextStyle(
                                        fontSize: 13,
                                        color:
                                            Color(
                                                0xFF788078),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // TANDA PILIH
                              Icon(
                                dipilih
                                    ? Icons
                                        .check_circle
                                    : Icons
                                        .radio_button_unchecked,
                                color: dipilih
                                    ? const Color(
                                        0xFF174A3A)
                                    : const Color(
                                        0xFFB0B8B2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

              // =========================
              // DETAIL OBAT
              // =========================
              if (obatTerpilih != null)
                Container(
                  width: double.infinity,
                  margin:
                      const EdgeInsets.only(
                          top: 4),
                  padding:
                      const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:
                        const Color(0xFFE8F1ED),
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color:
                            Color(0xFF174A3A),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            const Text(
                              'Kegunaan Obat',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Color(
                                        0xFF174A3A),
                              ),
                            ),
                            const SizedBox(
                                height: 4),
                            Text(
                              obatTerpilih[
                                          'kegunaan']
                                      ?.toString() ??
                                  '-',
                              style:
                                  const TextStyle(
                                fontSize: 13,
                                color:
                                    Color(
                                        0xFF788078),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),

              // =========================
              // SIMPAN
              // =========================
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed:
                      _saving ? null : _simpanCatatan,
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.save_outlined,
                        ),
                  label: Text(
                    _saving
                        ? 'Menyimpan...'
                        : 'Simpan Catatan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(
                            0xFF174A3A),
                    foregroundColor:
                        Colors.white,
                    disabledBackgroundColor:
                        const Color(
                            0xFF9AA9A1),
                    disabledForegroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                              14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // PLACEHOLDER FOTO
  // =========================
  Widget _fotoPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: const Color(0xFFE8F1ED),
      child: const Icon(
        Icons.medication_outlined,
        color: Color(0xFF174A3A),
        size: 34,
      ),
    );
  }
}