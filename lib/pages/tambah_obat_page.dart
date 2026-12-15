import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/supabase_service.dart';

class TambahObatPage extends StatefulWidget {
  final Map<String, dynamic>? obat;

  const TambahObatPage({
    super.key,
    this.obat,
  });

  @override
  State<TambahObatPage> createState() => _TambahObatPageState();
}

class _TambahObatPageState extends State<TambahObatPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kegunaanController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  File? _foto;
  bool _loading = false;

  bool get _modeEdit => widget.obat != null;

  String? _fotoLama;

  @override
  void initState() {
    super.initState();

    if (_modeEdit) {
      _namaController.text =
          widget.obat?['nama_obat']?.toString() ?? '';

      _kegunaanController.text =
          widget.obat?['kegunaan']?.toString() ?? '';

      _fotoLama =
          widget.obat?['foto_url']?.toString();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kegunaanController.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (hasil == null) return;

    setState(() {
      _foto = File(hasil.path);
    });
  }

  Future<void> _simpanObat() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Saat tambah, foto wajib dipilih.
    // Saat edit, foto lama boleh tetap digunakan.
    if (!_modeEdit && _foto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih foto obat terlebih dahulu',
          ),
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      String? fotoUrl = _fotoLama;

      // Kalau memilih foto baru, upload foto baru.
      if (_foto != null) {
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${_namaController.text.trim().replaceAll(' ', '_')}.jpg';

        fotoUrl = await SupabaseService.uploadFotoObat(
          filePath: _foto!.path,
          fileName: fileName,
        );
      }

      if (_modeEdit) {
        final obatId =
            (widget.obat?['id'] as num).toInt();

        await SupabaseService.editObat(
          obatId: obatId,
          namaObat: _namaController.text.trim(),
          kegunaan: _kegunaanController.text.trim(),
          fotoUrl: fotoUrl,
        );
      } else {
        await SupabaseService.tambahObat(
          namaObat: _namaController.text.trim(),
          kegunaan: _kegunaanController.text.trim(),
          fotoUrl: fotoUrl,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _modeEdit
                ? 'Obat berhasil diperbarui'
                : 'Obat berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan obat: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Obat' : 'Tambah Obat',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                _modeEdit ? 'Edit Data Obat' : 'Data Obat',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _modeEdit
                    ? 'Perbarui nama, kegunaan, atau foto obat.'
                    : 'Tambahkan nama, kegunaan, dan foto obat.',
              ),

              const SizedBox(height: 28),

              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Obat',
                  hintText: 'Contoh: Paracetamol',
                  prefixIcon:
                      Icon(Icons.medication_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Nama obat wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _kegunaanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Kegunaan Obat',
                  hintText:
                      'Contoh: Untuk meredakan demam dan nyeri',
                  prefixIcon:
                      Icon(Icons.info_outline),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Kegunaan obat wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Foto Obat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: _loading ? null : _pilihFoto,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey,
                    ),
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: _foto != null
                      ? ClipRRect(
                          borderRadius:
                              BorderRadius.circular(12),
                          child: Image.file(
                            _foto!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : _fotoLama != null &&
                              _fotoLama!.isNotEmpty
                          ? ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(12),
                              child: Image.network(
                                _fotoLama!,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (
                                  context,
                                  error,
                                  stackTrace,
                                ) {
                                  return const Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons
                                            .add_a_photo_outlined,
                                        size: 50,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Ganti foto obat',
                                      ),
                                    ],
                                  );
                                },
                              ),
                            )
                          : const Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons
                                      .add_a_photo_outlined,
                                  size: 50,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Pilih foto obat',
                                ),
                              ],
                            ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed:
                      _loading ? null : _simpanObat,
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.save_outlined,
                        ),
                  label: Text(
                    _loading
                        ? 'Menyimpan...'
                        : _modeEdit
                            ? 'Simpan Perubahan'
                            : 'Simpan Obat',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}