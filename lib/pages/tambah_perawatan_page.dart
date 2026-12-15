import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/supabase_service.dart';

class TambahPerawatanPage extends StatefulWidget {
  const TambahPerawatanPage({super.key});

  @override
  State<TambahPerawatanPage> createState() =>
      _TambahPerawatanPageState();
}

class _TambahPerawatanPageState
    extends State<TambahPerawatanPage> {
  final _formKey = GlobalKey<FormState>();

  final _keluhanController = TextEditingController();
  final _catatanController = TextEditingController();

  final _mahasantriController = TextEditingController();

  late Future<List<Map<String, dynamic>>> _dataMahasantri;

  String? _selectedMahasantriId;
  String? _selectedMahasantriNama;
  String? _selectedMahasantriJenisKelamin;

  bool _menambahMahasantri = false;
  bool _saving = false;

  String _kataKunciMahasantri = '';
  String _jenisKelaminBaru = 'Putra';

  File? _fotoPerawatan;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _dataMahasantri = SupabaseService.getMahasantri();
  }

  void _cariMahasantri(String value) {
    setState(() {
      _kataKunciMahasantri =
          value.trim().toLowerCase();

      if (_selectedMahasantriId != null) {
        _selectedMahasantriId = null;
        _selectedMahasantriNama = null;
        _selectedMahasantriJenisKelamin = null;
      }
    });
  }

  void _pilihMahasantri(
    Map<String, dynamic> mahasantri,
  ) {
    final id = mahasantri['id'].toString();

    final nama =
        mahasantri['nama']?.toString() ?? '-';

    final jenisKelamin =
        mahasantri['jenis_kelamin']?.toString() ?? '-';

    setState(() {
      _selectedMahasantriId = id;
      _selectedMahasantriNama = nama;
      _selectedMahasantriJenisKelamin =
          jenisKelamin;

      _mahasantriController.text = nama;
      _kataKunciMahasantri = '';
      _menambahMahasantri = false;
    });
  }

  void _bukaFormTambahMahasantri() {
    setState(() {
      _menambahMahasantri = true;
      _jenisKelaminBaru = 'Putra';
    });
  }

  void _batalTambahMahasantri() {
    setState(() {
      _menambahMahasantri = false;
      _jenisKelaminBaru = 'Putra';
    });
  }

  Future<void> _simpanMahasantriBaru() async {
    if (_saving) return;

    final nama =
        _mahasantriController.text.trim();

    if (nama.isEmpty) {
      final messenger =
          ScaffoldMessenger.of(context);

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Nama mahasantri wajib diisi.',
          ),
        ),
      );

      return;
    }

    final messenger =
        ScaffoldMessenger.of(context);

    setState(() {
      _saving = true;
    });

    try {
      final id =
          await SupabaseService.tambahMahasantri(
        nama: nama,
        jenisKelamin: _jenisKelaminBaru,
      );

      if (!mounted) return;

      setState(() {
        _selectedMahasantriId = id.toString();
        _selectedMahasantriNama = nama;
        _selectedMahasantriJenisKelamin =
            _jenisKelaminBaru;

        _mahasantriController.text = nama;
        _kataKunciMahasantri = '';

        _menambahMahasantri = false;
      });

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Mahasantri berhasil ditambahkan.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menambahkan mahasantri: $e',
          ),
          behavior:
              SnackBarBehavior.floating,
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

  // ============================================================
  // PILIH FOTO DARI GALERI
  // ============================================================
  Future<void> _pilihFotoDariGaleri() async {
    if (_saving) return;

    try {
      final XFile? pickedFile =
          await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (pickedFile == null) return;

      setState(() {
        _fotoPerawatan = File(pickedFile.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih foto: $e',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // AMBIL FOTO DARI KAMERA
  // ============================================================
  Future<void> _ambilFotoDenganKamera() async {
    if (_saving) return;

    try {
      final XFile? pickedFile =
          await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (pickedFile == null) return;

      setState(() {
        _fotoPerawatan = File(pickedFile.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil foto: $e',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // PILIH SUMBER FOTO
  // ============================================================
  Future<void> _pilihSumberFoto() async {
    if (_saving) return;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Tambah Foto Bukti Perawatan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                ),
                title: const Text(
                  'Ambil Foto dengan Kamera',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _ambilFotoDenganKamera();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                ),
                title: const Text(
                  'Pilih dari Galeri',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pilihFotoDariGaleri();
                },
              ),
              if (_fotoPerawatan != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Hapus Foto',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    setState(() {
                      _fotoPerawatan = null;
                    });
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _simpanPerawatan() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedMahasantriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih mahasantri terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await SupabaseService.tambahPerawatan(
        mahasantriId:
            int.parse(_selectedMahasantriId!),
        keluhan:
            _keluhanController.text.trim(),
        catatan:
            _catatanController.text.trim().isEmpty
                ? null
                : _catatanController.text.trim(),
        fotoFile: _fotoPerawatan,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data perawatan berhasil disimpan.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan data perawatan: $e',
          ),
          behavior:
              SnackBarBehavior.floating,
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
    _keluhanController.dispose();
    _catatanController.dispose();
    _mahasantriController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF174A3A);
    const ivory = Color(0xFFF8F7F1);
    const textDark = Color(0xFF202820);
    const textSoft = Color(0xFF788078);
    const gold = Color(0xFFF2C230);

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Tambah Perawatan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body:
          FutureBuilder<List<Map<String, dynamic>>>(
        future: _dataMahasantri,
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
                padding:
                    const EdgeInsets.all(24),
                child: Text(
                  'Gagal mengambil data mahasantri:\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final dataMahasantri =
              snapshot.data ?? [];

          final hasilPencarian =
              dataMahasantri.where(
            (mahasantri) {
              final nama =
                  mahasantri['nama']
                          ?.toString()
                          .toLowerCase() ??
                      '';

              return nama.contains(
                _kataKunciMahasantri,
              );
            },
          ).toList();

          return SingleChildScrollView(
            padding:
                const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Perawatan',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Catat mahasantri yang sedang mendapatkan perawatan.',
                    style: TextStyle(
                      color: textSoft,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Mahasantri',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller:
                        _mahasantriController,
                    enabled: !_saving,
                    decoration:
                        InputDecoration(
                      prefixIcon:
                          const Icon(
                        Icons.person_outline,
                      ),
                      labelText:
                          'Nama Mahasantri',
                      hintText:
                          'Ketik nama mahasantri...',
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                    onChanged:
                        _cariMahasantri,
                  ),

                  if (_selectedMahasantriId !=
                      null) ...[
                    const SizedBox(height: 10),

                    Container(
                      width:
                          double.infinity,
                      padding:
                          const EdgeInsets.all(
                        14,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            primary.withValues(
                          alpha: 0.08,
                        ),
                        border:
                            Border.all(
                          color:
                              primary.withValues(
                            alpha: 0.25,
                          ),
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            child: Icon(
                              Icons.person,
                            ),
                          ),
                          const SizedBox(
                            width: 12,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  _selectedMahasantriNama ??
                                      '-',
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                Text(
                                  _selectedMahasantriJenisKelamin ??
                                      '-',
                                  style:
                                      const TextStyle(
                                    color:
                                        Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: _saving
                                ? null
                                : () {
                                    setState(() {
                                      _selectedMahasantriId =
                                          null;
                                      _selectedMahasantriNama =
                                          null;
                                      _selectedMahasantriJenisKelamin =
                                          null;
                                      _mahasantriController
                                          .clear();
                                      _kataKunciMahasantri =
                                          '';
                                    });
                                  },
                            icon: const Icon(
                              Icons.close,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_menambahMahasantri) ...[
                    const SizedBox(height: 12),

                    Container(
                      width:
                          double.infinity,
                      padding:
                          const EdgeInsets.all(
                        14,
                      ),
                      decoration:
                          BoxDecoration(
                        border: Border.all(
                          color:
                              Colors.grey.shade300,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tambah Mahasantri Baru',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          DropdownButtonFormField<
                              String>(
                            initialValue:
                                _jenisKelaminBaru,
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Jenis Kelamin',
                              prefixIcon:
                                  Icon(
                                Icons.wc_outlined,
                              ),
                              border:
                                  OutlineInputBorder(),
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
                            onChanged:
                                _saving
                                    ? null
                                    : (value) {
                                        if (value !=
                                            null) {
                                          setState(
                                            () {
                                              _jenisKelaminBaru =
                                                  value;
                                            },
                                          );
                                        }
                                      },
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          Row(
                            children: [
                              Expanded(
                                child:
                                    OutlinedButton(
                                  onPressed:
                                      _saving
                                          ? null
                                          : _batalTambahMahasantri,
                                  child:
                                      const Text(
                                    'Batal',
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child:
                                    ElevatedButton.icon(
                                  onPressed:
                                      _saving
                                          ? null
                                          : _simpanMahasantriBaru,
                                  icon: _saving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth:
                                                2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons
                                              .save_outlined,
                                        ),
                                  label:
                                      Text(
                                    _saving
                                        ? 'Menyimpan...'
                                        : 'Simpan',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (!_menambahMahasantri &&
                      _selectedMahasantriId ==
                          null &&
                      _kataKunciMahasantri
                          .isNotEmpty) ...[
                    const SizedBox(height: 8),

                    if (hasilPencarian
                        .isNotEmpty)
                      Column(
                        children:
                            hasilPencarian
                                .map(
                          (mahasantri) {
                            final nama =
                                mahasantri[
                                            'nama']
                                        ?.toString() ??
                                    '-';

                            final jenisKelamin =
                                mahasantri[
                                            'jenis_kelamin']
                                        ?.toString() ??
                                    '-';

                            return Card(
                              margin:
                                  const EdgeInsets
                                      .only(
                                bottom: 6,
                              ),
                              child:
                                  ListTile(
                                leading:
                                    const CircleAvatar(
                                  child: Icon(
                                    Icons.person,
                                  ),
                                ),
                                title: Text(
                                  nama,
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .w600,
                                  ),
                                ),
                                subtitle:
                                    Text(
                                  jenisKelamin,
                                ),
                                trailing:
                                    const Icon(
                                  Icons
                                      .arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: () {
                                  _pilihMahasantri(
                                    mahasantri,
                                  );
                                },
                              ),
                            );
                          },
                        ).toList(),
                      )
                    else
                      Container(
                        width:
                            double.infinity,
                        padding:
                            const EdgeInsets.all(
                          14,
                        ),
                        decoration:
                            BoxDecoration(
                          border:
                              Border.all(
                            color:
                                Colors.grey.shade300,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            const Text(
                              'Mahasantri belum ditemukan',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight
                                        .w600,
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            const Text(
                              'Belum ada nama yang cocok dengan pencarian.',
                              style: TextStyle(
                                color:
                                    Colors.grey,
                              ),
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            OutlinedButton
                                .icon(
                              onPressed:
                                  _saving
                                      ? null
                                      : _bukaFormTambahMahasantri,
                              icon:
                                  const Icon(
                                Icons
                                    .person_add_outlined,
                              ),
                              label:
                                  const Text(
                                'Tambah Mahasantri',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],

                  const SizedBox(height: 22),

                  const Text(
                    'Keluhan',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    controller:
                        _keluhanController,
                    maxLines: 3,
                    decoration:
                        InputDecoration(
                      labelText: 'Keluhan',
                      hintText:
                          'Contoh: Demam dan pusing',
                      prefixIcon:
                          const Icon(
                        Icons.sick_outlined,
                      ),
                      alignLabelWithHint: true,
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Keluhan wajib diisi';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Catatan',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    controller:
                        _catatanController,
                    maxLines: 4,
                    decoration:
                        InputDecoration(
                      labelText:
                          'Catatan (opsional)',
                      hintText:
                          'Contoh: Perlu istirahat dan dipantau',
                      prefixIcon:
                          const Icon(
                        Icons.notes_outlined,
                      ),
                      alignLabelWithHint: true,
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ==================================================
                  // FOTO BUKTI PERAWATAN
                  // ==================================================
                  const Text(
                    'Foto Bukti Perawatan',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (_fotoPerawatan == null)
                    InkWell(
                      onTap:
                          _saving
                              ? null
                              : _pilihSumberFoto,
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                      child: Container(
                        width:
                            double.infinity,
                        height: 160,
                        decoration:
                            BoxDecoration(
                          border: Border.all(
                            color:
                                Colors.grey.shade300,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                          children: [
                            Icon(
                              Icons
                                  .add_a_photo_outlined,
                              size: 42,
                              color:
                                  Colors.grey,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Text(
                              'Tambah Foto Bukti',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                            SizedBox(
                              height: 4,
                            ),
                            Text(
                              'Kamera atau Galeri',
                              style: TextStyle(
                                color:
                                    Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      width:
                          double.infinity,
                      decoration:
                          BoxDecoration(
                        border: Border.all(
                          color:
                              Colors.grey.shade300,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius:
                                const BorderRadius
                                    .vertical(
                              top: Radius.circular(
                                12,
                              ),
                            ),
                            child: Image.file(
                              _fotoPerawatan!,
                              width:
                                  double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets
                                    .all(10),
                            child: Row(
                              children: [
                                Expanded(
                                  child:
                                      OutlinedButton
                                          .icon(
                                    onPressed:
                                        _saving
                                            ? null
                                            : _pilihSumberFoto,
                                    icon:
                                        const Icon(
                                      Icons
                                          .edit_outlined,
                                    ),
                                    label:
                                        const Text(
                                      'Ganti Foto',
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                IconButton(
                                  tooltip:
                                      'Hapus foto',
                                  onPressed:
                                      _saving
                                          ? null
                                          : () {
                                              setState(
                                                () {
                                                  _fotoPerawatan =
                                                      null;
                                                },
                                              );
                                            },
                                  icon:
                                      const Icon(
                                    Icons
                                        .delete_outline,
                                    color:
                                        Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width:
                        double.infinity,
                    height: 54,
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          _saving
                              ? null
                              : _simpanPerawatan,
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            primary,
                        foregroundColor:
                            Colors.white,
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),
                      ),
                      icon: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                                color:
                                    Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons
                                  .save_outlined,
                            ),
                      label: Text(
                        _saving
                            ? 'Menyimpan...'
                            : 'Simpan Perawatan',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Container(
                    width:
                        double.infinity,
                    padding:
                        const EdgeInsets.all(
                      14,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          gold.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color:
                              Color(0xFF9A7600),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Text(
                            'Tanggal mulai dan status perawatan akan dibuat otomatis saat data disimpan.',
                            style: TextStyle(
                              color:
                                  Color(
                                0xFF6F5A00,
                              ),
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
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
  }
}