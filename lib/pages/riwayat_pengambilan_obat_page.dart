import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class RiwayatPengambilanObatPage extends StatefulWidget {
  const RiwayatPengambilanObatPage({super.key});

  @override
  State<RiwayatPengambilanObatPage> createState() =>
      _RiwayatPengambilanObatPageState();
}

class _RiwayatPengambilanObatPageState
    extends State<RiwayatPengambilanObatPage> {
  late Future<List<Map<String, dynamic>>> _dataRiwayat;

  final TextEditingController _searchController =
      TextEditingController();

  String _kataPencarian = '';

  @override
  void initState() {
    super.initState();
    _dataRiwayat = _ambilSemuaAktivitas();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // AMBIL SEMUA AKTIVITAS
  // ============================================================

  Future<List<Map<String, dynamic>>> _ambilSemuaAktivitas() async {
    final hasilPengobatan =
        await SupabaseService.getRiwayatPengobatan();

    final hasilPerawatan =
        await SupabaseService.getPerawatan();

    final aktivitas = <Map<String, dynamic>>[];

    // ==========================================================
    // PENGAMBILAN OBAT
    // ==========================================================

    for (final item in hasilPengobatan) {
      final tanggal = DateTime.tryParse(
        item['tanggal']?.toString() ?? '',
      );

      if (tanggal == null) {
        continue;
      }

      aktivitas.add({
        'jenis': 'pengobatan',
        'id': item['id'],
        'tanggal': tanggal,
        'mahasantri': item['mahasantri'],
        'obat': item['obat'],
        'catatan': item['catatan']?.toString() ?? '',
      });
    }

    // ==========================================================
    // PERAWATAN
    // ==========================================================

    for (final item in hasilPerawatan) {
      final tanggal = DateTime.tryParse(
        item['tanggal_mulai']?.toString() ?? '',
      );

      if (tanggal == null) {
        continue;
      }

      aktivitas.add({
        'jenis': 'perawatan',
        'id': item['id'],
        'tanggal': tanggal,
        'mahasantri': item['mahasantri'],
        'keluhan': item['keluhan']?.toString() ?? '-',
        'status': item['status']?.toString() ?? 'dirawat',
        'catatan': item['catatan']?.toString() ?? '',
        'tanggal_selesai': item['tanggal_selesai'],
        'foto_url': item['foto_url']?.toString(),
      });
    }

    // ==========================================================
    // URUTKAN DARI YANG TERBARU
    // ==========================================================

    aktivitas.sort((a, b) {
      final tanggalA = a['tanggal'] as DateTime;
      final tanggalB = b['tanggal'] as DateTime;

      return tanggalB.compareTo(tanggalA);
    });

    return aktivitas;
  }

  // ============================================================
  // FILTER PENCARIAN
  // ============================================================

  List<Map<String, dynamic>> _filterData(
    List<Map<String, dynamic>> data,
  ) {
    if (_kataPencarian.trim().isEmpty) {
      return data;
    }

    final kata =
        _kataPencarian.trim().toLowerCase();

    return data.where((aktivitas) {
      final mahasantri =
          aktivitas['mahasantri']
              as Map<String, dynamic>?;

      final namaMahasantri =
          mahasantri?['nama']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final jenis =
          aktivitas['jenis']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final obat =
          aktivitas['obat']
              as Map<String, dynamic>?;

      final namaObat =
          obat?['nama_obat']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final keluhan =
          aktivitas['keluhan']
                  ?.toString()
                  .toLowerCase() ??
              '';

      return namaMahasantri.contains(kata) ||
          namaObat.contains(kata) ||
          keluhan.contains(kata) ||
          jenis.contains(kata);
    }).toList();
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshData() async {
    setState(() {
      _dataRiwayat =
          _ambilSemuaAktivitas();
    });

    await _dataRiwayat;
  }

  // ============================================================
  // FORMAT TANGGAL
  // ============================================================

  String _formatTanggal(dynamic value) {
    if (value == null) {
      return '-';
    }

    final tanggal =
        DateTime.tryParse(value.toString());

    if (tanggal == null) {
      return value.toString();
    }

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

  // ============================================================
  // BADGE
  // ============================================================

  Widget _buildBadge({
    required String text,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }

  // ============================================================
  // FOTO FALLBACK
  // ============================================================

  Widget _buildFotoFallback({
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 70,
      height: 70,
      color: Colors.grey.shade200,
      child: Icon(
        icon,
        size: 35,
        color: color,
      ),
    );
  }

  // ============================================================
  // CARD PENGAMBILAN OBAT
  // ============================================================

  Widget _buildPengobatanCard(
    Map<String, dynamic> aktivitas,
  ) {
    const primary = Color(0xFF174A3A);
    const textDark = Color(0xFF202820);
    const textSoft = Color(0xFF788078);

    final mahasantri =
        aktivitas['mahasantri']
            as Map<String, dynamic>?;

    final obat =
        aktivitas['obat']
            as Map<String, dynamic>?;

    final namaMahasantri =
        mahasantri?['nama']?.toString() ?? '-';

    final jenisKelamin =
        mahasantri?['jenis_kelamin']
                ?.toString() ??
            '-';

    final namaObat =
        obat?['nama_obat']?.toString() ?? '-';

    final fotoUrl =
        obat?['foto_url']?.toString();

    final kegunaan =
        obat?['kegunaan']?.toString() ?? '-';

    final catatan =
        aktivitas['catatan']?.toString() ?? '';

    final tanggal =
        _formatTanggal(
      aktivitas['tanggal'],
    );

    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildBadge(
                  text: 'PENGAMBILAN OBAT',
                  background:
                      primary.withValues(
                    alpha: 0.10,
                  ),
                  foreground: primary,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(12),
                  child:
                      fotoUrl != null &&
                              fotoUrl.isNotEmpty
                          ? Image.network(
                              fotoUrl,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (
                                context,
                                error,
                                stackTrace,
                              ) {
                                return _buildFotoFallback(
                                  icon: Icons
                                      .medication_outlined,
                                  color: primary,
                                );
                              },
                            )
                          : _buildFotoFallback(
                              icon: Icons
                                  .medication_outlined,
                              color: primary,
                            ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaMahasantri,
                        style:
                            const TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                          color: textDark,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        jenisKelamin,
                        style:
                            const TextStyle(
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
                              tanggal,
                              style:
                                  const TextStyle(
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
              ],
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    primary.withValues(
                  alpha: 0.06,
                ),
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.medication_outlined,
                    color: primary,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaObat,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            color: textDark,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          kegunaan,
                          style:
                              const TextStyle(
                            fontSize: 13,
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

              const Text(
                'Keluhan / Catatan',
                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  color: textDark,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                catatan,
                style:
                    const TextStyle(
                  color: textSoft,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CARD PERAWATAN
  // ============================================================

  Widget _buildPerawatanCard(
    Map<String, dynamic> aktivitas,
  ) {
    const primary = Color(0xFF174A3A);
    const textDark = Color(0xFF202820);
    const textSoft = Color(0xFF788078);

    final mahasantri =
        aktivitas['mahasantri']
            as Map<String, dynamic>?;

    final namaMahasantri =
        mahasantri?['nama']?.toString() ?? '-';

    final jenisKelamin =
        mahasantri?['jenis_kelamin']
                ?.toString() ??
            '-';

    final keluhan =
        aktivitas['keluhan']?.toString() ?? '-';

    final catatan =
        aktivitas['catatan']?.toString() ?? '';

    final status =
        aktivitas['status']
                ?.toString()
                .toLowerCase() ??
            'dirawat';

    final fotoUrl =
        aktivitas['foto_url']?.toString();

    final tanggal =
        _formatTanggal(
      aktivitas['tanggal'],
    );

    final selesai =
        aktivitas['tanggal_selesai'];

    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ==================================================
            // BADGE PERAWATAN
            // ==================================================

            Row(
              children: [
                _buildBadge(
                  text: 'PERAWATAN',
                  background:
                      Colors.orange.withValues(
                    alpha: 0.12,
                  ),
                  foreground:
                      Colors.orange.shade800,
                ),

                const Spacer(),

                _buildBadge(
                  text: status == 'selesai'
                      ? 'SELESAI'
                      : 'DIRAWAT',
                  background:
                      status == 'selesai'
                          ? Colors.green
                              .withValues(
                              alpha: 0.12,
                            )
                          : Colors.amber
                              .withValues(
                              alpha: 0.16,
                            ),
                  foreground:
                      status == 'selesai'
                          ? Colors.green
                              .shade700
                          : Colors.orange
                              .shade800,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // FOTO + IDENTITAS MAHASANTRI
            // ==================================================

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(12),
                  child:
                      fotoUrl != null &&
                              fotoUrl.isNotEmpty
                          ? FutureBuilder<String?>(
                              future: SupabaseService
                                  .getFotoPerawatanUrl(
                                fotoUrl,
                              ),
                              builder:
                                  (
                                context,
                                snapshot,
                              ) {
                                // ----------------------------
                                // LOADING
                                // ----------------------------

                                if (snapshot
                                        .connectionState ==
                                    ConnectionState
                                        .waiting) {
                                  return Container(
                                    width: 70,
                                    height: 70,
                                    color: Colors
                                        .grey
                                        .shade200,
                                    child:
                                        const Center(
                                      child:
                                          SizedBox(
                                        width: 22,
                                        height: 22,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth:
                                              2,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                // ----------------------------
                                // URL SIGNED
                                // ----------------------------

                                final signedUrl =
                                    snapshot.data;

                                // ----------------------------
                                // GAGAL
                                // ----------------------------

                                if (signedUrl ==
                                        null ||
                                    signedUrl.isEmpty) {
                                  return _buildFotoFallback(
                                    icon: Icons
                                        .medical_services_outlined,
                                    color: Colors
                                        .orange
                                        .shade800,
                                  );
                                }

                                // ----------------------------
                                // TAMPILKAN FOTO
                                // ----------------------------

                                return Image.network(
                                  signedUrl,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (
                                    context,
                                    error,
                                    stackTrace,
                                  ) {
                                    return _buildFotoFallback(
                                      icon: Icons
                                          .medical_services_outlined,
                                      color: Colors
                                          .orange
                                          .shade800,
                                    );
                                  },
                                );
                              },
                            )
                          : _buildFotoFallback(
                              icon: Icons
                                  .medical_services_outlined,
                              color:
                                  Colors.orange.shade800,
                            ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaMahasantri,
                        style:
                            const TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                          color: textDark,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        jenisKelamin,
                        style:
                            const TextStyle(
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
                              tanggal,
                              style:
                                  const TextStyle(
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
              ],
            ),

            const SizedBox(height: 14),

            // ==================================================
            // KELUHAN
            // ==================================================

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    Colors.orange.withValues(
                  alpha: 0.06,
                ),
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keluhan',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      color: textDark,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    keluhan,
                    style:
                        const TextStyle(
                      color: textSoft,
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // CATATAN
            // ==================================================

            if (catatan.isNotEmpty) ...[
              const SizedBox(height: 10),

              const Text(
                'Catatan',
                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  color: textDark,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                catatan,
                style:
                    const TextStyle(
                  color: textSoft,
                ),
              ),
            ],

            // ==================================================
            // TANGGAL SELESAI
            // ==================================================

            if (selesai != null) ...[
              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: Colors.green,
                  ),

                  const SizedBox(width: 5),

                  Text(
                    'Selesai: ${_formatTanggal(selesai)}',
                    style:
                        const TextStyle(
                      fontSize: 12,
                      color: textSoft,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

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
          'Riwayat Aktivitas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          // ====================================================
          // SEARCH
          // ====================================================

          Padding(
            padding:
                const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              8,
            ),
            child: TextField(
              controller:
                  _searchController,

              onChanged: (value) {
                setState(() {
                  _kataPencarian = value;
                });
              },

              decoration:
                  InputDecoration(
                hintText:
                    'Cari nama, obat, atau keluhan...',

                prefixIcon:
                    const Icon(
                  Icons.search,
                ),

                suffixIcon:
                    _kataPencarian
                            .isNotEmpty
                        ? IconButton(
                            icon:
                                const Icon(
                              Icons.clear,
                            ),
                            onPressed: () {
                              _searchController
                                  .clear();

                              setState(() {
                                _kataPencarian =
                                    '';
                              });
                            },
                          )
                        : null,

                filled: true,

                fillColor:
                    Colors.white,

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                  borderSide:
                      BorderSide.none,
                ),
              ),
            ),
          ),

          // ====================================================
          // DATA
          // ====================================================

          Expanded(
            child:
                FutureBuilder<
                    List<
                        Map<String,
                            dynamic>>>(
              future:
                  _dataRiwayat,

              builder:
                  (context, snapshot) {
                // ==============================================
                // LOADING
                // ==============================================

                if (snapshot
                        .connectionState ==
                    ConnectionState
                        .waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                // ==============================================
                // ERROR
                // ==============================================

                if (snapshot.hasError) {
                  return RefreshIndicator(
                    onRefresh:
                        _refreshData,

                    child:
                        ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),

                      children: [
                        const SizedBox(
                          height: 160,
                        ),

                        const Icon(
                          Icons
                              .error_outline,
                          size: 60,
                          color:
                              Colors.redAccent,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        const Center(
                          child: Text(
                            'Gagal mengambil riwayat aktivitas',
                            style:
                                TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        Padding(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 24,
                          ),

                          child: Text(
                            '${snapshot.error}',
                            textAlign:
                                TextAlign
                                    .center,
                            style:
                                const TextStyle(
                              color:
                                  textSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final semuaData =
                    snapshot.data ?? [];

                final data =
                    _filterData(
                  semuaData,
                );

                // ==============================================
                // BELUM ADA DATA
                // ==============================================

                if (semuaData.isEmpty) {
                  return RefreshIndicator(
                    onRefresh:
                        _refreshData,

                    child:
                        ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),

                      children: const [
                        SizedBox(
                          height: 150,
                        ),

                        Icon(
                          Icons
                              .history_outlined,
                          size: 70,
                          color:
                              primary,
                        ),

                        SizedBox(
                          height: 16,
                        ),

                        Center(
                          child: Text(
                            'Belum ada aktivitas',
                            style:
                                TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              color:
                                  textDark,
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 8,
                        ),

                        Center(
                          child:
                              Padding(
                            padding:
                                EdgeInsets
                                    .symmetric(
                              horizontal:
                                  30,
                            ),

                            child: Text(
                              'Pengambilan obat dan perawatan akan muncul di sini.',
                              textAlign:
                                  TextAlign
                                      .center,
                              style:
                                  TextStyle(
                                color:
                                    textSoft,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // ==============================================
                // PENCARIAN TIDAK DITEMUKAN
                // ==============================================

                if (data.isEmpty) {
                  return ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    children: const [
                      SizedBox(
                        height: 120,
                      ),

                      Icon(
                        Icons
                            .search_off_rounded,
                        size: 60,
                        color:
                            primary,
                      ),

                      SizedBox(
                        height: 16,
                      ),

                      Center(
                        child: Text(
                          'Data tidak ditemukan',
                          style:
                              TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight
                                    .bold,
                            color:
                                textDark,
                          ),
                        ),
                      ),

                      SizedBox(
                        height: 8,
                      ),

                      Center(
                        child:
                            Padding(
                          padding:
                              EdgeInsets
                                  .symmetric(
                            horizontal:
                                30,
                          ),

                          child: Text(
                            'Coba gunakan nama mahasantri, obat, atau keluhan yang lain.',
                            textAlign:
                                TextAlign
                                    .center,
                            style:
                                TextStyle(
                              color:
                                  textSoft,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // ==============================================
                // LIST AKTIVITAS
                // ==============================================

                return RefreshIndicator(
                  onRefresh:
                      _refreshData,

                  child:
                      ListView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    itemCount:
                        data.length,

                    itemBuilder:
                        (context, index) {
                      final aktivitas =
                          data[index];

                      final jenis =
                          aktivitas['jenis']
                              ?.toString();

                      if (jenis ==
                          'perawatan') {
                        return _buildPerawatanCard(
                          aktivitas,
                        );
                      }

                      return _buildPengobatanCard(
                        aktivitas,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}