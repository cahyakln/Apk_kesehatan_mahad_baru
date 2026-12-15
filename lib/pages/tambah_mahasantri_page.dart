import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class TambahMahasantriPage extends StatefulWidget {
  final Map<String, dynamic>? mahasantri;

  const TambahMahasantriPage({
    super.key,
    this.mahasantri,
  });

  @override
  State<TambahMahasantriPage> createState() => _TambahMahasantriPageState();
}

class _TambahMahasantriPageState extends State<TambahMahasantriPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();

  String? _jenisKelamin;
  bool _loading = false;

  bool get _modeEdit => widget.mahasantri != null;

  @override
  void initState() {
    super.initState();

    if (_modeEdit) {
      _namaController.text =
          widget.mahasantri!['nama']?.toString() ?? '';

      _jenisKelamin =
          widget.mahasantri!['jenis_kelamin']?.toString();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _simpanMahasantri() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      if (_modeEdit) {
        await SupabaseService.editMahasantri(
          mahasantriId: (widget.mahasantri!['id'] as num).toInt(),
          nama: _namaController.text.trim(),
          jenisKelamin: _jenisKelamin!,
        );
      } else {
        await SupabaseService.tambahMahasantri(
          nama: _namaController.text.trim(),
          jenisKelamin: _jenisKelamin!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _modeEdit
                ? 'Data mahasantri berhasil diperbarui'
                : 'Mahasantri berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _modeEdit
                ? 'Gagal memperbarui data: $e'
                : 'Gagal menyimpan data: $e',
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
          _modeEdit
              ? 'Edit Mahasantri'
              : 'Tambah Mahasantri',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _modeEdit
                    ? 'Edit Data Mahasantri'
                    : 'Data Mahasantri',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _modeEdit
                    ? 'Perbarui informasi mahasantri.'
                    : 'Masukkan data mahasantri yang akan dicatat.',
              ),

              const SizedBox(height: 28),

              TextFormField(
                controller: _namaController,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                decoration: const InputDecoration(
                  labelText: 'Nama Mahasantri',
                  hintText: 'Contoh: Ahmad Fauzan',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: _jenisKelamin,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin',
                  prefixIcon: Icon(Icons.wc),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Putra',
                    child: Text('Putra'),
                  ),
                  DropdownMenuItem(
                    value: 'Putri',
                    child: Text('Putri'),
                  ),
                ],
                onChanged: _loading
                    ? null
                    : (value) {
                        setState(() {
                          _jenisKelamin = value;
                        });
                      },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jenis kelamin wajib dipilih';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed:
                      _loading ? null : _simpanMahasantri,
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _loading
                        ? 'Menyimpan...'
                        : _modeEdit
                            ? 'Simpan Perubahan'
                            : 'Simpan Mahasantri',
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