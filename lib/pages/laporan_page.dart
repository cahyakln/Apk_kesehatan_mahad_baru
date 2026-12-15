import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../services/supabase_service.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  static const Color primary = Color(0xFF174A3A);
  static const Color primaryLight = Color(0xFF236B54);
  static const Color ivory = Color(0xFFF8F7F1);
  static const Color textDark = Color(0xFF202820);
  static const Color textSoft = Color(0xFF788078);

  // =========================================================
  // PERIODE LAPORAN
  // =========================================================

  int _bulanDari = DateTime.now().month;
  int _tahunDari = DateTime.now().year;

  int _bulanSampai = DateTime.now().month;
  int _tahunSampai = DateTime.now().year;

  bool _loading = true;
  bool _exporting = false;
  String? _error;

  List<Map<String, dynamic>> _data = [];

  List<Map<String, dynamic>> _dataPerawatan = [];

  final List<String> _namaBulan = const [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  // =========================================================
  // DAFTAR TAHUN DINAMIS
  // 3 TAHUN KE BELAKANG + SEKARANG + 4 TAHUN KE DEPAN
  // =========================================================

  List<int> get _daftarTahun {
    final tahunSekarang = DateTime.now().year;

    return List.generate(
      8,
      (index) => tahunSekarang - 3 + index,
    );
  }

  // =========================================================
  // VALIDASI PERIODE
  // =========================================================

  bool get _periodeValid {
    final awal = DateTime(
      _tahunDari,
      _bulanDari,
    );

    final akhir = DateTime(
      _tahunSampai,
      _bulanSampai,
    );

    return !awal.isAfter(akhir);
  }

  // =========================================================
  // CEK TANGGAL DALAM PERIODE
  // =========================================================

  bool _dalamPeriode(DateTime tanggal) {
    final local = tanggal.toLocal();

    final awal = DateTime(
      _tahunDari,
      _bulanDari,
      1,
    );

    final akhir = DateTime(
      _tahunSampai,
      _bulanSampai + 1,
      1,
    );

    return !local.isBefore(awal) &&
        local.isBefore(akhir);
  }

  // =========================================================
  // TEXT PERIODE
  // =========================================================

  String get _teksPeriode {
    return '${_namaBulan[_bulanDari - 1]} $_tahunDari'
        ' - '
        '${_namaBulan[_bulanSampai - 1]} $_tahunSampai';
  }

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  // =========================================================
  // LOAD DATA
  // =========================================================

  Future<void> _loadLaporan() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final hasil = await Future.wait([
        SupabaseService.getRiwayatPengobatan(),
        SupabaseService.getPerawatan(),
      ]);

      final dataPengobatan =
          List<Map<String, dynamic>>.from(
        hasil[0] as List,
      );

      final dataPerawatan =
          List<Map<String, dynamic>>.from(
        hasil[1] as List,
      );

      final filteredPengobatan =
          dataPengobatan.where((item) {
        final tanggal = DateTime.tryParse(
          item['tanggal']?.toString() ?? '',
        );

        if (tanggal == null) {
          return false;
        }

        return _dalamPeriode(tanggal);
      }).toList();

      final filteredPerawatan =
          dataPerawatan.where((item) {
        final tanggal = DateTime.tryParse(
          item['tanggal_mulai']?.toString() ?? '',
        );

        if (tanggal == null) {
          return false;
        }

        return _dalamPeriode(tanggal);
      }).toList();

      if (!mounted) return;

      setState(() {
        _data = filteredPengobatan;
        _dataPerawatan = filteredPerawatan;

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // =========================================================
  // REKAP PENGOBATAN
  // =========================================================

  int get _jumlahPengambilan {
    return _data.length;
  }

  int get _jumlahMahasantri {
    final ids = <int>{};

    for (final item in _data) {
      final mahasantri = item['mahasantri'];

      if (mahasantri is Map &&
          mahasantri['id'] != null) {
        ids.add(
          (mahasantri['id'] as num).toInt(),
        );
      }
    }

    return ids.length;
  }

  int get _jumlahJenisObat {
    final ids = <int>{};

    for (final item in _data) {
      final obat = item['obat'];

      if (obat is Map &&
          obat['id'] != null) {
        ids.add(
          (obat['id'] as num).toInt(),
        );
      }
    }

    return ids.length;
  }

  // =========================================================
  // REKAP PERAWATAN
  // =========================================================

  int get _jumlahPerawatan {
    return _dataPerawatan.length;
  }

  int get _jumlahDirawat {
    return _dataPerawatan
        .where(
          (item) =>
              item['status']?.toString() ==
              'dirawat',
        )
        .length;
  }

  int get _jumlahSelesaiDirawat {
    return _dataPerawatan
        .where(
          (item) =>
              item['status']?.toString() ==
              'selesai',
        )
        .length;
  }

  // =========================================================
  // FORMAT TANGGAL
  // =========================================================

  String _formatTanggal(String? value) {
    if (value == null) return '-';

    final tanggal = DateTime.tryParse(value);

    if (tanggal == null) return '-';

    final local = tanggal.toLocal();

    final hari =
        local.day.toString().padLeft(2, '0');

    final bulan =
        local.month.toString().padLeft(2, '0');

    final tahun =
        local.year.toString();

    final jam =
        local.hour.toString().padLeft(2, '0');

    final menit =
        local.minute.toString().padLeft(2, '0');

    return '$hari/$bulan/$tahun • $jam:$menit';
  }

  String _formatTanggalPdf(String? value) {
    if (value == null) return '-';

    final tanggal = DateTime.tryParse(value);

    if (tanggal == null) return '-';

    final local = tanggal.toLocal();

    final hari =
        local.day.toString().padLeft(2, '0');

    final bulan =
        local.month.toString().padLeft(2, '0');

    final tahun =
        local.year.toString();

    final jam =
        local.hour.toString().padLeft(2, '0');

    final menit =
        local.minute.toString().padLeft(2, '0');

    return '$hari/$bulan/$tahun\n$jam:$menit';
  }

  String _pdfDateTime(DateTime value) {
    final hari =
        value.day.toString().padLeft(2, '0');

    final bulan =
        value.month.toString().padLeft(2, '0');

    final tahun =
        value.year.toString();

    final jam =
        value.hour.toString().padLeft(2, '0');

    final menit =
        value.minute.toString().padLeft(2, '0');

    return '$hari/$bulan/$tahun $jam:$menit';
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,

        title: const Text(
          'Laporan Kesehatan',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),

        actions: [
          if (!_loading && _error == null)
            IconButton(
              tooltip: 'Export PDF',
              onPressed:
                  _exporting ? null : _exportPdf,
              icon: _exporting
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
                      Icons.picture_as_pdf_outlined,
                    ),
            ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _loadLaporan,

        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            30,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildFilter(),

              const SizedBox(height: 20),

              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child:
                        CircularProgressIndicator(),
                  ),
                )
              else if (_error != null)
                _buildError()
              else ...[
                _buildLaporan(),
              ],
            ],
          ),
        ),
      ),

      bottomNavigationBar:
          !_loading && _error == null
              ? SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      12,
                    ),
                    child: SizedBox(
                      height: 52,

                      child: ElevatedButton.icon(
                        onPressed:
                            _exporting
                                ? null
                                : _exportPdf,

                        icon: const Icon(
                          Icons
                              .picture_as_pdf_rounded,
                        ),

                        label: Text(
                          _exporting
                              ? 'Membuat PDF...'
                              : 'Export PDF',
                        ),

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              primary,
                          foregroundColor:
                              Colors.white,
                          elevation: 0,

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
    );
  }

  // =========================================================
  // FILTER
  // =========================================================

  Widget _buildFilter() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Text(
            'Periode Laporan',

            style: TextStyle(
              color: textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Expanded(
                child: _buildPeriodeDropdown(
                  label: 'Dari',

                  bulan: _bulanDari,

                  tahun: _tahunDari,

                  onBulanChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _bulanDari = value;
                    });

                    _loadLaporan();
                  },

                  onTahunChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _tahunDari = value;
                    });

                    _loadLaporan();
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _buildPeriodeDropdown(
                  label: 'Sampai',

                  bulan: _bulanSampai,

                  tahun: _tahunSampai,

                  onBulanChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _bulanSampai = value;
                    });

                    _loadLaporan();
                  },

                  onTahunChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _tahunSampai = value;
                    });

                    _loadLaporan();
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Container(
            width: double.infinity,

            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),

            decoration: BoxDecoration(
              color:
                  _periodeValid
                      ? const Color(0xFFEAF4EE)
                      : const Color(0xFFFCE9E7),

              borderRadius:
                  BorderRadius.circular(12),
            ),

            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Icon(
                  _periodeValid
                      ? Icons.date_range_rounded
                      : Icons.warning_amber_rounded,

                  size: 18,

                  color:
                      _periodeValid
                          ? primaryLight
                          : const Color(
                              0xFFB44A43,
                            ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    _periodeValid
                        ? _teksPeriode
                        : 'Periode tidak valid. '
                          'Tanggal Dari harus sebelum '
                          'atau sama dengan Sampai.',

                    style: TextStyle(
                      color:
                          _periodeValid
                              ? primary
                              : const Color(
                                  0xFFB44A43,
                                ),

                      fontSize: 11.5,

                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DROPDOWN PERIODE
  // =========================================================

  Widget _buildPeriodeDropdown({
    required String label,
    required int bulan,
    required int tahun,
    required ValueChanged<int?>
        onBulanChanged,
    required ValueChanged<int?>
        onTahunChanged,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(
            color: textDark,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        DropdownButtonFormField<int>(
          initialValue: bulan,

          isExpanded: true,

          decoration: InputDecoration(
            labelText: 'Bulan',

            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
            ),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
          ),

          items: List.generate(
            12,
            (index) =>
                DropdownMenuItem<int>(
              value: index + 1,

              child: Text(
                _namaBulan[index],
                overflow:
                    TextOverflow.ellipsis,
              ),
            ),
          ),

          onChanged: onBulanChanged,
        ),

        const SizedBox(height: 10),

        DropdownButtonFormField<int>(
          initialValue: tahun,

          isExpanded: true,

          decoration: InputDecoration(
            labelText: 'Tahun',

            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
            ),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
          ),

          items: _daftarTahun.map(
            (tahunItem) {
              return DropdownMenuItem<int>(
                value: tahunItem,

                child: Text(
                  '$tahunItem',
                ),
              );
            },
          ).toList(),

          onChanged: onTahunChanged,
        ),
      ],
    );
  }

  // =========================================================
  // LAPORAN
  // =========================================================

  Widget _buildLaporan() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          'Ringkasan $_teksPeriode',

          style: const TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        _buildSummaryCards(),

        const SizedBox(height: 25),

        const Text(
          'Detail Pengambilan Obat',

          style: TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        _buildDetail(),

        const SizedBox(height: 28),

        const Text(
          'Mahasantri yang Dirawat',

          style: TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        _buildDetailPerawatan(),
      ],
    );
  }

  // =========================================================
  // SUMMARY
  // =========================================================

  Widget _buildSummaryCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.medication_rounded,

                value:
                    '$_jumlahPengambilan',

                label:
                    'Pengambilan',

                iconBackground:
                    const Color(0xFFFFF4C9),

                iconColor:
                    const Color(0xFFB68A00),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.people_outline_rounded,

                value:
                    '$_jumlahMahasantri',

                label:
                    'Mahasantri',

                iconBackground:
                    const Color(0xFFEAF4EE),

                iconColor:
                    primaryLight,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.medication_outlined,

                value:
                    '$_jumlahJenisObat',

                label:
                    'Jenis Obat',

                iconBackground:
                    const Color(0xFFEAF0FA),

                iconColor:
                    const Color(0xFF426A9E),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.local_hospital_rounded,

                value:
                    '$_jumlahPerawatan',

                label:
                    'Perawatan',

                iconBackground:
                    const Color(0xFFFCE9E7),

                iconColor:
                    const Color(0xFFB44A43),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.healing_rounded,

                value:
                    '$_jumlahDirawat',

                label:
                    'Masih Dirawat',

                iconBackground:
                    const Color(0xFFFFF4C9),

                iconColor:
                    const Color(0xFF9A7600),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _SummaryCard(
                icon:
                    Icons.check_circle_outline,

                value:
                    '$_jumlahSelesaiDirawat',

                label:
                    'Selesai',

                iconBackground:
                    const Color(0xFFEAF4EE),

                iconColor:
                    primaryLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // DETAIL PENGOBATAN
  // =========================================================

  Widget _buildDetail() {
    return _buildDetailData(
      _data,
    );
  }

  Widget _buildDetailData(
    List<Map<String, dynamic>> data,
  ) {
    if (data.isEmpty) {
      return Container(
        width: double.infinity,

        padding:
            const EdgeInsets.all(25),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(22),

          border: Border.all(
            color:
                const Color(0xFFE8E8DF),
          ),
        ),

        child: const Column(
          children: [
            Icon(
              Icons.description_outlined,
              size: 48,
              color: textSoft,
            ),

            SizedBox(height: 12),

            Text(
              'Belum ada data',

              style: TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Belum ada pengambilan obat pada periode ini.',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                color: textSoft,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          data.map((item) {
        final mahasantri =
            item['mahasantri'];

        final obat =
            item['obat'];

        final namaMahasantri =
            mahasantri is Map
                ? mahasantri['nama']
                        ?.toString() ??
                    '-'
                : '-';

        final jenisKelamin =
            mahasantri is Map
                ? mahasantri[
                            'jenis_kelamin']
                        ?.toString() ??
                    '-'
                : '-';

        final namaObat =
            obat is Map
                ? obat['nama_obat']
                        ?.toString() ??
                    '-'
                : '-';

        final kegunaan =
            obat is Map
                ? obat['kegunaan']
                        ?.toString() ??
                    '-'
                : '-';

        final catatan =
            item['catatan']
                    ?.toString()
                    .trim() ??
                '';

        final fotoUrl =
            obat is Map
                ? obat['foto_url']
                    ?.toString()
                : null;

        return Container(
          width: double.infinity,

          margin:
              const EdgeInsets.only(
            bottom: 12,
          ),

          padding:
              const EdgeInsets.all(15),

          decoration:
              BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(20),

            border: Border.all(
              color:
                  const Color(0xFFE8E8DF),
            ),
          ),

          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildObatImage(
                fotoUrl,
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      namaMahasantri,

                      style:
                          const TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      jenisKelamin,

                      style:
                          const TextStyle(
                        color: textSoft,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(
                      height: 9,
                    ),

                    Row(
                      children: [
                        const Icon(
                          Icons
                              .medication_outlined,
                          size: 16,
                          color:
                              primaryLight,
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Expanded(
                          child: Text(
                            namaObat,

                            style:
                                const TextStyle(
                              color:
                                  primary,
                              fontSize:
                                  12.5,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      'Kegunaan: $kegunaan',

                      style:
                          const TextStyle(
                        color: textSoft,
                        fontSize: 10.5,
                      ),
                    ),

                    if (catatan.isNotEmpty) ...[
                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        'Keluhan: $catatan',

                        style:
                            const TextStyle(
                          color: textSoft,
                          fontSize: 10.5,
                        ),
                      ),
                    ],

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      _formatTanggal(
                        item['tanggal']
                            ?.toString(),
                      ),

                      style:
                          const TextStyle(
                        color: textSoft,
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // =========================================================
  // DETAIL PERAWATAN
  // =========================================================

  Widget _buildDetailPerawatan() {
    return _buildDetailPerawatanData(
      _dataPerawatan,
    );
  }

  Widget _buildDetailPerawatanData(
    List<Map<String, dynamic>> data,
  ) {
    if (data.isEmpty) {
      return Container(
        width: double.infinity,

        padding:
            const EdgeInsets.all(25),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(22),

          border: Border.all(
            color:
                const Color(0xFFE8E8DF),
          ),
        ),

        child: const Column(
          children: [
            Icon(
              Icons.local_hospital_outlined,
              size: 48,
              color: textSoft,
            ),

            SizedBox(height: 12),

            Text(
              'Belum ada data perawatan',

              style: TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Belum ada mahasantri yang dirawat pada periode ini.',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                color: textSoft,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          data.map((item) {
        final mahasantri =
            item['mahasantri'];

        final namaMahasantri =
            mahasantri is Map
                ? mahasantri['nama']
                        ?.toString() ??
                    '-'
                : '-';

        final jenisKelamin =
            mahasantri is Map
                ? mahasantri[
                            'jenis_kelamin']
                        ?.toString() ??
                    '-'
                : '-';

        final keluhan =
            item['keluhan']
                    ?.toString() ??
                '-';

        final catatan =
            item['catatan']
                    ?.toString()
                    .trim() ??
                '';

        final status =
            item['status']
                    ?.toString() ??
                'dirawat';

        final fotoUrl =
            item['foto_url']
                ?.toString();

        return Container(
          width: double.infinity,

          margin:
              const EdgeInsets.only(
            bottom: 12,
          ),

          padding:
              const EdgeInsets.all(15),

          decoration:
              BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(20),

            border: Border.all(
              color:
                  const Color(0xFFE8E8DF),
            ),
          ),

          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildPerawatanImage(
                fotoUrl,
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      namaMahasantri,

                      style:
                          const TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      jenisKelamin,

                      style:
                          const TextStyle(
                        color: textSoft,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(
                      height: 9,
                    ),

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        const Icon(
                          Icons
                              .medical_information_outlined,
                          size: 17,

                          color:
                              Color(0xFFB44A43),
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Expanded(
                          child: Text(
                            'Keluhan: $keluhan',

                            style:
                                const TextStyle(
                              color:
                                  textDark,
                              fontSize:
                                  12,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    _buildStatusBadge(
                      status,
                    ),

                    if (catatan.isNotEmpty) ...[
                      const SizedBox(
                        height: 5,
                      ),

                      Text(
                        'Catatan: $catatan',

                        style:
                            const TextStyle(
                          color: textSoft,
                          fontSize: 10.5,
                        ),
                      ),
                    ],

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      'Mulai: ${_formatTanggal(item['tanggal_mulai']?.toString())}',

                      style:
                          const TextStyle(
                        color: textSoft,
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),

                    if (item['tanggal_selesai'] !=
                        null)
                      Text(
                        'Selesai: ${_formatTanggal(item['tanggal_selesai']?.toString())}',

                        style:
                            const TextStyle(
                          color:
                              textSoft,
                          fontSize:
                              10.5,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // =========================================================
  // STATUS BADGE
  // =========================================================

  Widget _buildStatusBadge(
    String status,
  ) {
    final selesai =
        status == 'selesai';

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),

      decoration: BoxDecoration(
        color:
            selesai
                ? const Color(0xFFEAF4EE)
                : const Color(0xFFFFF4C9),

        borderRadius:
            BorderRadius.circular(8),
      ),

      child: Text(
        selesai
            ? 'SELESAI'
            : 'DIRAWAT',

        style: TextStyle(
          color:
              selesai
                  ? primaryLight
                  : const Color(0xFF9A7600),

          fontSize: 9,

          fontWeight:
              FontWeight.w800,
        ),
      ),
    );
  }

  // =========================================================
  // FOTO PERAWATAN
  // =========================================================

  Widget _buildPerawatanImage(
    String? fotoUrl,
  ) {
    if (fotoUrl == null ||
        fotoUrl.isEmpty) {
      return Container(
        width: 65,
        height: 65,

        decoration:
            BoxDecoration(
          color:
              const Color(0xFFFCE9E7),

          borderRadius:
              BorderRadius.circular(16),
        ),

        child: const Icon(
          Icons
              .local_hospital_outlined,

          color:
              Color(0xFFB44A43),

          size: 28,
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(16),

      child: Image.network(
        fotoUrl,

        width: 65,
        height: 65,

        fit: BoxFit.cover,

        errorBuilder:
            (context, error, stackTrace) {
          return Container(
            width: 65,
            height: 65,

            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFFCE9E7),

              borderRadius:
                  BorderRadius.circular(16),
            ),

            child: const Icon(
              Icons
                  .local_hospital_outlined,

              color:
                  Color(0xFFB44A43),

              size: 28,
            ),
          );
        },
      ),
    );
  }

  // =========================================================
  // FOTO OBAT
  // =========================================================

  Widget _buildObatImage(
    String? fotoUrl,
  ) {
    if (fotoUrl == null ||
        fotoUrl.isEmpty) {
      return Container(
        width: 65,
        height: 65,

        decoration:
            BoxDecoration(
          color:
              const Color(0xFFEAF4EE),

          borderRadius:
              BorderRadius.circular(16),
        ),

        child: const Icon(
          Icons.medication_outlined,

          color:
              primaryLight,

          size: 28,
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(16),

      child: Image.network(
        fotoUrl,

        width: 65,
        height: 65,

        fit: BoxFit.cover,

        errorBuilder:
            (context, error, stackTrace) {
          return Container(
            width: 65,
            height: 65,

            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFEAF4EE),

              borderRadius:
                  BorderRadius.circular(16),
            ),

            child: const Icon(
              Icons.medication_outlined,

              color:
                  primaryLight,

              size: 28,
            ),
          );
        },
      ),
    );
  }

  // =========================================================
  // ERROR
  // =========================================================

  Widget _buildError() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(20),

      decoration:
          BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          const Icon(
            Icons.error_outline,

            color:
                Colors.redAccent,

            size: 40,
          ),

          const SizedBox(height: 10),

          const Text(
            'Gagal memuat laporan',

            style: TextStyle(
              color: textDark,
              fontWeight:
                  FontWeight.w700,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            _error ??
                'Terjadi kesalahan.',

            textAlign:
                TextAlign.center,

            style:
                const TextStyle(
              color: textSoft,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton(
            onPressed:
                _loadLaporan,

            child:
                const Text(
              'Coba Lagi',
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EXPORT PDF
  // =========================================================

  Future<void> _exportPdf() async {
    if (!_periodeValid) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Periode tidak valid. '
            'Pilih tanggal Dari yang lebih awal '
            'atau sama dengan Sampai.',
          ),
        ),
      );

      return;
    }

    if (_data.isEmpty &&
        _dataPerawatan.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada data untuk diekspor '
            'pada periode yang dipilih.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _exporting = true;
    });

    try {
      final pdf =
          await _buatPdf();

      await Printing.layoutPdf(
        onLayout:
            (format) async {
          return pdf;
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuat PDF: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
        });
      }
    }
  }

  // =========================================================
  // BUAT PDF
  // =========================================================

  Future<Uint8List> _buatPdf() async {
    final document =
        pw.Document();

    final logoMahad =
        await _loadPdfImage(
      'assets/images/logo_mahad.png',
    );

    final logoUnhasy =
        await _loadPdfImage(
      'assets/images/logo_unhasy.png',
    );

    final generatedAt =
        DateTime.now();

    /*
     * Ambil foto perawatan
     * untuk kebutuhan PDF.
     *
     * Key = id perawatan
     * Value = MemoryImage
     */
    final fotoPerawatanPdf =
        <int, pw.MemoryImage>{};

    for (final item
        in _dataPerawatan) {
      final id =
          (item['id'] as num?)
              ?.toInt();

      final fotoUrl =
          item['foto_url']
              ?.toString();

      debugPrint(
        'PDF FOTO ID $id: $fotoUrl',
      );

      if (id == null ||
          fotoUrl == null ||
          fotoUrl.isEmpty) {
        continue;
      }

      final image =
          await _loadNetworkPdfImage(
        fotoUrl,
      );

      debugPrint(
        'HASIL LOAD FOTO ID $id: '
        '${image != null}',
      );

      if (image != null) {
        fotoPerawatanPdf[id] =
            image;
      }
    }

    await _buatPdfPeriode(
      document,
      logoMahad,
      logoUnhasy,
      generatedAt,
      fotoPerawatanPdf,
    );

    return document.save();
  }

  // =========================================================
  // LOAD IMAGE ASSET
  // =========================================================

  Future<pw.MemoryImage?> _loadPdfImage(
    String path,
  ) async {
    try {
      final data =
          await rootBundle.load(path);

      return pw.MemoryImage(
        data.buffer.asUint8List(),
      );
    } catch (_) {
      return null;
    }
  }

  // =========================================================
  // LOAD IMAGE INTERNET
  // =========================================================

  Future<pw.MemoryImage?>
      _loadNetworkPdfImage(
    String url,
  ) async {
    try {
      final uri =
          Uri.tryParse(url);

      if (uri == null) {
        return null;
      }

      String? fotoPath;

      const publicMarker =
          '/storage/v1/object/public/'
          'foto-perawatan/';

      const signedMarker =
          '/storage/v1/object/sign/'
          'foto-perawatan/';

      if (uri.path.contains(
          publicMarker)) {
        fotoPath =
            Uri.decodeComponent(
          uri.path.substring(
            uri.path.indexOf(
                  publicMarker,
                ) +
                publicMarker.length,
          ),
        );
      } else if (uri.path.contains(
          signedMarker)) {
        fotoPath =
            Uri.decodeComponent(
          uri.path.substring(
            uri.path.indexOf(
                  signedMarker,
                ) +
                signedMarker.length,
          ),
        );
      }

      if (fotoPath == null ||
          fotoPath.isEmpty) {
        debugPrint(
          'PATH FOTO TIDAK DITEMUKAN: '
          '$url',
        );

        return null;
      }

      debugPrint(
        'PATH FOTO: $fotoPath',
      );

      final signedUrl =
          await SupabaseService
              .client
              .storage
              .from('foto-perawatan')
              .createSignedUrl(
                fotoPath,
                60 * 60,
              );

      debugPrint(
        'SIGNED URL BERHASIL DIBUAT',
      );

      final imageUri =
          Uri.tryParse(signedUrl);

      if (imageUri == null) {
        return null;
      }

      final client =
          HttpClient();

      try {
        final request =
            await client.getUrl(
          imageUri,
        );

        request.headers.set(
          HttpHeaders.acceptHeader,
          'image/*',
        );

        final response =
            await request.close();

        debugPrint(
          'LOAD FOTO HTTP: '
          '${response.statusCode}',
        );

        if (response.statusCode !=
            200) {
          return null;
        }

        final bytes =
            await response
                .fold<List<int>>(
          <int>[],
          (previous, chunk) =>
              previous
                ..addAll(chunk),
        );

        final imageBytes =
            Uint8List.fromList(
          bytes,
        );

        if (imageBytes.isEmpty) {
          return null;
        }

        return pw.MemoryImage(
          imageBytes,
        );
      } finally {
        client.close(
          force: true,
        );
      }
    } catch (e) {
      debugPrint(
        'ERROR LOAD FOTO PDF: $e',
      );

      return null;
    }
  }

  // =========================================================
  // PDF PERIODE
  // =========================================================

  Future<void> _buatPdfPeriode(
    pw.Document document,
    pw.MemoryImage? logoMahad,
    pw.MemoryImage? logoUnhasy,
    DateTime generatedAt,
    Map<int, pw.MemoryImage>
        fotoPerawatanPdf,
  ) async {
    document.addPage(
      pw.MultiPage(
        pageFormat:
            pw_pdf.PdfPageFormat.a4,

        margin:
            const pw.EdgeInsets.all(32),

        header: (context) =>
            _pdfHeader(
          logoMahad,
          logoUnhasy,
        ),

        footer: (context) =>
            _pdfFooter(context),

        build: (context) => [
          pw.SizedBox(
            height: 20,
          ),

          _pdfTitle(
            "LAPORAN KESEHATAN MA'HAD",
            'Periode $_teksPeriode',
          ),

          pw.SizedBox(
            height: 18,
          ),

          _pdfInfoBox([
            [
              'Jenis Laporan',
              'Periode',
            ],

            [
              'Periode',
              _teksPeriode,
            ],

            [
              'Tanggal Cetak',
              _pdfDateTime(
                generatedAt,
              ),
            ],
          ]),

          pw.SizedBox(
            height: 18,
          ),

          _pdfSummaryGabungan(
            pengambilan:
                _jumlahPengambilan,

            mahasantri:
                _jumlahMahasantri,

            obat:
                _jumlahJenisObat,

            perawatan:
                _jumlahPerawatan,

            dirawat:
                _jumlahDirawat,

            selesai:
                _jumlahSelesaiDirawat,
          ),

          pw.SizedBox(
            height: 24,
          ),

          pw.Text(
            'A. Detail Pengambilan Obat',

            style:
                pw.TextStyle(
              fontSize: 15,

              fontWeight:
                  pw.FontWeight.bold,

              color:
                  const pw_pdf
                      .PdfColor
                      .fromInt(
                0xFF174A3A,
              ),
            ),
          ),

          pw.SizedBox(
            height: 10,
          ),

          _pdfDetailTable(
            _data,
          ),

          pw.SizedBox(
            height: 24,
          ),

          pw.Text(
            'B. Mahasantri yang Dirawat',

            style:
                pw.TextStyle(
              fontSize: 15,

              fontWeight:
                  pw.FontWeight.bold,

              color:
                  const pw_pdf
                      .PdfColor
                      .fromInt(
                0xFFB44A43,
              ),
            ),
          ),

          pw.SizedBox(
            height: 10,
          ),

          _pdfPerawatanTable(
            _dataPerawatan,
            fotoPerawatanPdf,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PDF HEADER
  // =========================================================

  pw.Widget _pdfHeader(
    pw.MemoryImage? logoMahad,
    pw.MemoryImage? logoUnhasy,
  ) {
    return pw.Container(
      padding:
          const pw.EdgeInsets.only(
        bottom: 10,
      ),

      decoration:
          const pw.BoxDecoration(
        border:
            pw.Border(
          bottom:
              pw.BorderSide(
            color:
                pw_pdf.PdfColor.fromInt(
              0xFF174A3A,
            ),

            width: 1.2,
          ),
        ),
      ),

      child: pw.Row(
        crossAxisAlignment:
            pw.CrossAxisAlignment
                .center,

        children: [
          if (logoMahad != null)
            pw.Image(
              logoMahad,

              width: 42,
              height: 42,
            ),

          pw.SizedBox(
            width: 10,
          ),

          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment
                      .start,

              children: [
                pw.Text(
                  "MA'HAD AL-JAMI'AH",

                  style:
                      pw.TextStyle(
                    fontSize: 11,

                    fontWeight:
                        pw.FontWeight
                            .bold,

                    color:
                        const pw_pdf
                            .PdfColor
                            .fromInt(
                      0xFF174A3A,
                    ),
                  ),
                ),

                pw.SizedBox(
                  height: 2,
                ),

                pw.Text(
                  "Universitas Hasyim Asy'ari",

                  style:
                      const pw.TextStyle(
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),

          if (logoUnhasy != null)
            pw.Image(
              logoUnhasy,

              width: 42,
              height: 42,
            ),
        ],
      ),
    );
  }

  // =========================================================
  // PDF FOOTER
  // =========================================================

  pw.Widget _pdfFooter(
    pw.Context context,
  ) {
    return pw.Container(
      padding:
          const pw.EdgeInsets.only(
        top: 8,
      ),

      decoration:
          const pw.BoxDecoration(
        border:
            pw.Border(
          top:
              pw.BorderSide(
            color:
                pw_pdf.PdfColor.fromInt(
              0xFFE0E0D8,
            ),
          ),
        ),
      ),

      child: pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment
                .spaceBetween,

        children: [
          pw.Text(
            "Laporan Kesehatan Ma'Had",

            style:
                const pw.TextStyle(
              fontSize: 7,

              color:
                  pw_pdf.PdfColor
                      .fromInt(
                0xFF788078,
              ),
            ),
          ),

          pw.Text(
            'Halaman '
            '${context.pageNumber} '
            'dari '
            '${context.pagesCount}',

            style:
                const pw.TextStyle(
              fontSize: 7,

              color:
                  pw_pdf.PdfColor
                      .fromInt(
                0xFF788078,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PDF TITLE
  // =========================================================

  pw.Widget _pdfTitle(
    String title,
    String subtitle,
  ) {
    return pw.Column(
      crossAxisAlignment:
          pw.CrossAxisAlignment
              .center,

      children: [
        pw.Text(
          title,

          textAlign:
              pw.TextAlign.center,

          style:
              pw.TextStyle(
            fontSize: 18,

            fontWeight:
                pw.FontWeight.bold,

            color:
                const pw_pdf
                    .PdfColor
                    .fromInt(
              0xFF174A3A,
            ),
          ),
        ),

        pw.SizedBox(
          height: 5,
        ),

        pw.Text(
          subtitle,

          textAlign:
              pw.TextAlign.center,

          style:
              const pw.TextStyle(
            fontSize: 10,

            color:
                pw_pdf.PdfColor
                    .fromInt(
              0xFF788078,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PDF INFO BOX
  // =========================================================

  pw.Widget _pdfInfoBox(
    List<List<String>> rows,
  ) {
    return pw.Container(
      width: double.infinity,

      padding:
          const pw.EdgeInsets.all(12),

      decoration:
          pw.BoxDecoration(
        color:
            const pw_pdf
                .PdfColor
                .fromInt(
          0xFFF5F7F3,
        ),

        borderRadius:
            pw.BorderRadius.circular(
          8,
        ),
      ),

      child: pw.Column(
        children:
            rows.map((row) {
          return pw.Padding(
            padding:
                const pw.EdgeInsets
                    .symmetric(
              vertical: 3,
            ),

            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 90,

                  child: pw.Text(
                    row[0],

                    style:
                        pw.TextStyle(
                      fontSize: 8,

                      fontWeight:
                          pw.FontWeight
                              .bold,
                    ),
                  ),
                ),

                pw.Text(
                  ': ',

                  style:
                      const pw.TextStyle(
                    fontSize: 8,
                  ),
                ),

                pw.Expanded(
                  child: pw.Text(
                    row[1],

                    style:
                        const pw.TextStyle(
                      fontSize: 8,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // =========================================================
  // PDF SUMMARY GABUNGAN
  // =========================================================

  pw.Widget _pdfSummaryGabungan({
    required int pengambilan,
    required int mahasantri,
    required int obat,
    required int perawatan,
    required int dirawat,
    required int selesai,
  }) {
    return pw.Column(
      children: [
        pw.Row(
          children: [
            _pdfSummaryBox(
              'Pengambilan',
              '$pengambilan',
              0xFFFFF4C9,
              0xFF9A7600,
            ),

            pw.SizedBox(
              width: 8,
            ),

            _pdfSummaryBox(
              'Mahasantri',
              '$mahasantri',
              0xFFEAF4EE,
              0xFF174A3A,
            ),

            pw.SizedBox(
              width: 8,
            ),

            _pdfSummaryBox(
              'Jenis Obat',
              '$obat',
              0xFFEAF0FA,
              0xFF426A9E,
            ),
          ],
        ),

        pw.SizedBox(
          height: 8,
        ),

        pw.Row(
          children: [
            _pdfSummaryBox(
              'Perawatan',
              '$perawatan',
              0xFFFCE9E7,
              0xFFB44A43,
            ),

            pw.SizedBox(
              width: 8,
            ),

            _pdfSummaryBox(
              'Status Dirawat',
              '$dirawat',
              0xFFFFF4C9,
              0xFF9A7600,
            ),

            pw.SizedBox(
              width: 8,
            ),

            _pdfSummaryBox(
              'Selesai',
              '$selesai',
              0xFFEAF4EE,
              0xFF174A3A,
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // PDF SUMMARY BOX
  // =========================================================

  pw.Widget _pdfSummaryBox(
    String label,
    String value,
    int background,
    int textColor,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding:
            const pw.EdgeInsets
                .symmetric(
          vertical: 10,
        ),

        decoration:
            pw.BoxDecoration(
          color:
              pw_pdf.PdfColor.fromInt(
            background,
          ),

          borderRadius:
              pw.BorderRadius.circular(
            8,
          ),
        ),

        child: pw.Column(
          children: [
            pw.Text(
              value,

              style:
                  pw.TextStyle(
                fontSize: 17,

                fontWeight:
                    pw.FontWeight.bold,

                color:
                    pw_pdf.PdfColor
                        .fromInt(
                  textColor,
                ),
              ),
            ),

            pw.SizedBox(
              height: 3,
            ),

            pw.Text(
              label,

              textAlign:
                  pw.TextAlign.center,

              style:
                  const pw.TextStyle(
                fontSize: 6.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PDF DETAIL PENGOBATAN
  // =========================================================

  pw.Widget _pdfDetailTable(
    List<Map<String, dynamic>> data,
  ) {
    if (data.isEmpty) {
      return pw.Container(
        padding:
            const pw.EdgeInsets.all(
          15,
        ),

        child: pw.Center(
          child: pw.Text(
            'Tidak ada data pengambilan obat.',

            style:
                const pw.TextStyle(
              fontSize: 9,
            ),
          ),
        ),
      );
    }

    final rows =
        data.map((item) {
      final mahasiswa =
          item['mahasantri'];

      final obat =
          item['obat'];

      final nama =
          mahasiswa is Map
              ? mahasiswa['nama']
                      ?.toString() ??
                  '-'
              : '-';

      final jenisKelamin =
          mahasiswa is Map
              ? mahasiswa[
                          'jenis_kelamin']
                      ?.toString() ??
                  '-'
              : '-';

      final namaObat =
          obat is Map
              ? obat['nama_obat']
                      ?.toString() ??
                  '-'
              : '-';

      final kegunaan =
          obat is Map
              ? obat['kegunaan']
                      ?.toString() ??
                  '-'
              : '-';

      final keluhan =
          item['catatan']
                  ?.toString()
                  .trim() ??
              '-';

      final tanggal =
          _formatTanggalPdf(
        item['tanggal']
            ?.toString(),
      );

      return [
        nama,
        jenisKelamin,
        namaObat,
        kegunaan,
        keluhan.isEmpty
            ? '-'
            : keluhan,
        tanggal,
      ];
    }).toList();

    return pw.TableHelper
        .fromTextArray(
      headers: const [
        'Mahasantri',
        'JK',
        'Obat',
        'Kegunaan',
        'Keluhan',
        'Tanggal / Jam',
      ],

      data: rows,

      headerStyle:
          pw.TextStyle(
        fontSize: 6.5,

        fontWeight:
            pw.FontWeight.bold,

        color:
            pw_pdf.PdfColors.white,
      ),

      headerDecoration:
          const pw.BoxDecoration(
        color:
            pw_pdf.PdfColor
                .fromInt(
          0xFF174A3A,
        ),
      ),

      cellStyle:
          const pw.TextStyle(
        fontSize: 6.5,
      ),

      border:
          pw.TableBorder.all(
        color:
            pw_pdf.PdfColor
                .fromInt(
          0xFFE0E0D8,
        ),

        width: 0.5,
      ),

      cellPadding:
          const pw.EdgeInsets
              .symmetric(
        horizontal: 4,
        vertical: 5,
      ),

      columnWidths: {
        0:
            const pw.FlexColumnWidth(
          1.7,
        ),

        1:
            const pw.FlexColumnWidth(
          0.7,
        ),

        2:
            const pw.FlexColumnWidth(
          1.4,
        ),

        3:
            const pw.FlexColumnWidth(
          1.8,
        ),

        4:
            const pw.FlexColumnWidth(
          1.8,
        ),

        5:
            const pw.FlexColumnWidth(
          1.5,
        ),
      },
    );
  }

  // =========================================================
  // PDF DETAIL PERAWATAN
  // =========================================================

  pw.Widget _pdfPerawatanTable(
    List<Map<String, dynamic>> data,
    Map<int, pw.MemoryImage>
        fotoPerawatanPdf,
  ) {
    if (data.isEmpty) {
      return pw.Container(
        padding:
            const pw.EdgeInsets.all(
          15,
        ),

        child: pw.Center(
          child: pw.Text(
            'Tidak ada data perawatan.',

            style:
                const pw.TextStyle(
              fontSize: 9,
            ),
          ),
        ),
      );
    }

    return pw.Column(
      children:
          data.map((item) {
        final mahasiswa =
            item['mahasantri'];

        final nama =
            mahasiswa is Map
                ? mahasiswa['nama']
                        ?.toString() ??
                    '-'
                : '-';

        final jenisKelamin =
            mahasiswa is Map
                ? mahasiswa[
                            'jenis_kelamin']
                        ?.toString() ??
                    '-'
                : '-';

        final keluhan =
            item['keluhan']
                    ?.toString() ??
                '-';

        final catatan =
            item['catatan']
                    ?.toString()
                    .trim() ??
                '';

        final status =
            item['status']
                    ?.toString() ??
                'dirawat';

        final tanggalMulai =
            _formatTanggalPdf(
          item['tanggal_mulai']
              ?.toString(),
        );

        final tanggalSelesai =
            item['tanggal_selesai'] !=
                    null
                ? _formatTanggalPdf(
                    item['tanggal_selesai']
                        ?.toString(),
                  )
                : '-';

        final id =
            (item['id'] as num?)
                ?.toInt();

        final foto =
            id != null
                ? fotoPerawatanPdf[id]
                : null;

        return pw.Container(
          width: double.infinity,

          margin:
              const pw.EdgeInsets.only(
            bottom: 12,
          ),

          padding:
              const pw.EdgeInsets.all(
            10,
          ),

          decoration:
              pw.BoxDecoration(
            border:
                pw.Border.all(
              color:
                  const pw_pdf
                      .PdfColor
                      .fromInt(
                0xFFE0E0D8,
              ),

              width: 0.7,
            ),

            borderRadius:
                pw.BorderRadius.circular(
              8,
            ),
          ),

          child: pw.Row(
            crossAxisAlignment:
                pw.CrossAxisAlignment
                    .start,

            children: [
              pw.Container(
                width: 75,
                height: 75,

                decoration:
                    pw.BoxDecoration(
                  color:
                      const pw_pdf
                          .PdfColor
                          .fromInt(
                    0xFFFCE9E7,
                  ),

                  borderRadius:
                      pw.BorderRadius
                          .circular(
                    6,
                  ),
                ),

                child:
                    foto != null
                        ? pw.ClipRRect(
                            horizontalRadius:
                                6,

                            verticalRadius:
                                6,

                            child:
                                pw.Image(
                              foto,

                              width:
                                  75,

                              height:
                                  75,

                              fit:
                                  pw.BoxFit
                                      .cover,
                            ),
                          )
                        : pw.Center(
                            child:
                                pw.Text(
                              'Tidak ada\nfoto',

                              textAlign:
                                  pw.TextAlign
                                      .center,

                              style:
                                  const pw
                                      .TextStyle(
                                fontSize:
                                    7,

                                color:
                                    pw_pdf
                                        .PdfColor
                                        .fromInt(
                                  0xFFB44A43,
                                ),
                              ),
                            ),
                          ),
              ),

              pw.SizedBox(
                width: 12,
              ),

              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment:
                      pw.CrossAxisAlignment
                          .start,

                  children: [
                    pw.Row(
                      children: [
                        pw.Expanded(
                          child:
                              pw.Text(
                            nama,

                            style:
                                pw.TextStyle(
                              fontSize:
                                  11,

                              fontWeight:
                                  pw.FontWeight
                                      .bold,

                              color:
                                  const pw_pdf
                                      .PdfColor
                                      .fromInt(
                                0xFF202820,
                              ),
                            ),
                          ),
                        ),

                        pw.Container(
                          padding:
                              const pw
                                  .EdgeInsets
                                  .symmetric(
                            horizontal:
                                7,

                            vertical:
                                3,
                          ),

                          decoration:
                              pw.BoxDecoration(
                            color:
                                status ==
                                        'selesai'
                                    ? const pw_pdf
                                        .PdfColor
                                        .fromInt(
                                        0xFFEAF4EE,
                                      )
                                    : const pw_pdf
                                        .PdfColor
                                        .fromInt(
                                        0xFFFFF4C9,
                                      ),

                            borderRadius:
                                pw.BorderRadius
                                    .circular(
                              5,
                            ),
                          ),

                          child:
                              pw.Text(
                            status ==
                                    'selesai'
                                ? 'SELESAI'
                                : 'DIRAWAT',

                            style:
                                pw.TextStyle(
                              fontSize:
                                  6.5,

                              fontWeight:
                                  pw.FontWeight
                                      .bold,

                              color:
                                  status ==
                                          'selesai'
                                      ? const pw_pdf
                                          .PdfColor
                                          .fromInt(
                                          0xFF174A3A,
                                        )
                                      : const pw_pdf
                                          .PdfColor
                                          .fromInt(
                                          0xFF9A7600,
                                        ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    pw.SizedBox(
                      height: 3,
                    ),

                    pw.Text(
                      jenisKelamin,

                      style:
                          const pw.TextStyle(
                        fontSize: 7.5,

                        color:
                            pw_pdf
                                .PdfColor
                                .fromInt(
                          0xFF788078,
                        ),
                      ),
                    ),

                    pw.SizedBox(
                      height: 6,
                    ),

                    pw.Text(
                      'Keluhan: $keluhan',

                      style:
                          pw.TextStyle(
                        fontSize: 8,

                        fontWeight:
                            pw.FontWeight
                                .bold,

                        color:
                            const pw_pdf
                                .PdfColor
                                .fromInt(
                          0xFF202820,
                        ),
                      ),
                    ),

                    if (catatan.isNotEmpty) ...[
                      pw.SizedBox(
                        height: 4,
                      ),

                      pw.Text(
                        'Catatan: $catatan',

                        style:
                            const pw.TextStyle(
                          fontSize: 7.5,

                          color:
                              pw_pdf
                                  .PdfColor
                                  .fromInt(
                            0xFF788078,
                          ),
                        ),
                      ),
                    ],

                    pw.SizedBox(
                      height: 5,
                    ),

                    pw.Text(
                      'Mulai: $tanggalMulai',

                      style:
                          const pw.TextStyle(
                        fontSize: 7.5,

                        color:
                            pw_pdf
                                .PdfColor
                                .fromInt(
                          0xFF788078,
                        ),
                      ),
                    ),

                    if (tanggalSelesai !=
                        '-') ...[
                      pw.SizedBox(
                        height: 2,
                      ),

                      pw.Text(
                        'Selesai: $tanggalSelesai',

                        style:
                            const pw.TextStyle(
                          fontSize: 7.5,

                          color:
                              pw_pdf
                                  .PdfColor
                                  .fromInt(
                            0xFF788078,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ===========================================================
// SUMMARY CARD
// ===========================================================

class _SummaryCard
    extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconBackground;
  final Color iconColor;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBackground,
    required this.iconColor,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),

      decoration:
          BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        border: Border.all(
          color:
              const Color(0xFFE8E8DF),
        ),
      ),

      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,

            decoration:
                BoxDecoration(
              color:
                  iconBackground,

              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),

            child: Icon(
              icon,

              color:
                  iconColor,

              size: 20,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            value,

            style:
                const TextStyle(
              color:
                  Color(0xFF174A3A),

              fontSize: 19,

              fontWeight:
                  FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 2,
          ),

          Text(
            label,

            textAlign:
                TextAlign.center,

            style:
                const TextStyle(
              color:
                  Color(0xFF788078),

              fontSize: 8.5,
            ),
          ),
        ],
      ),
    );
  }
}