import 'package:flutter/material.dart';
import 'catat_pengambilan_obat_page.dart';
import 'daftar_obat_page.dart';
import 'riwayat_pengambilan_obat_page.dart';
import '../services/supabase_service.dart';
import 'perawatan_page.dart';
import 'laporan_page.dart';
import 'kelola_petugas_page.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? _fotoProfilUrl;

  static const Color primary = Color(0xFF174A3A);
  static const Color primaryLight = Color(0xFF236B54);
  static const Color gold = Color(0xFFF2C230);
  static const Color ivory = Color(0xFFF8F7F1);
  static const Color textDark = Color(0xFF202820);
  static const Color textSoft = Color(0xFF788078);

  late Future<int> _jumlahPengambilanHariIni;
  late Future<int> _jumlahMahasantri;
  late Future<int> _jumlahJenisObat;
  late Future<int> _jumlahDirawat;
  late Future<List<Map<String, dynamic>>> _aktivitasTerbaru;

  @override
  void initState() {
    super.initState();

    SupabaseService.getFotoProfilUrl().then((url) {
      if (!mounted) return;

      setState(() {
        _fotoProfilUrl = url;
      });
    });

    _refreshDashboard();
  }

  void _refreshDashboard() {
    setState(() {
      _jumlahPengambilanHariIni =
          SupabaseService.getJumlahPengambilanObatHariIni();

      _jumlahMahasantri =
          SupabaseService.getJumlahMahasantri();

      _jumlahJenisObat =
          SupabaseService.getJumlahJenisObat();

      _jumlahDirawat =
          SupabaseService.getJumlahDirawat();

      _aktivitasTerbaru =
          SupabaseService.getAktivitasTerbaru(limit: 10);
    });
  }

  Future<void> _logout() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Logout',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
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
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (keluar != true) return;

    try {
      await SupabaseService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logout gagal: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "Kesehatan Ma'had",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(),
              _buildContent(context),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    final nama =
        SupabaseService.currentNama ?? 'Pengguna';

    final role =
        (SupabaseService.currentRole ?? 'petugas').toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
      decoration: const BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildLogo('assets/images/logo_mahad.png'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      "KESEHATAN MA'HAD",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Ma'Had Al-Jami'iyah",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 11.5,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Universitas Hasyim Asy’ari',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _buildLogo('assets/images/logo_unhasy.png'),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: _fotoProfilUrl != null
                    ? ClipOval(
                        child: Image.network(
                          _fotoProfilUrl!,
                          width: 43,
                          height: 43,
                          fit: BoxFit.cover,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Icon(
                              Icons.person_outline_rounded,
                              color: Colors.white,
                              size: 23,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        Icons.person_outline_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assalamu’alaikum 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Selamat datang, $nama',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  role,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(String path) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          path,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // =========================================================
  // CONTENT
  // =========================================================

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDate(),
          const SizedBox(height: 18),
          _buildMainAction(context),
          const SizedBox(height: 26),
          const Text(
            'Ringkasan Hari Ini',
            style: TextStyle(
              color: textDark,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummary(),
          const SizedBox(height: 27),
          const Text(
            'Menu Kesehatan',
            style: TextStyle(
              color: textDark,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _buildMenuGrid(context),
          const SizedBox(height: 27),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  // =========================================================
  // DATE
  // =========================================================

  Widget _buildDate() {
    String formatTanggalSekarang() {
      final sekarang = DateTime.now();

      const namaHari = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];

      const namaBulan = [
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

      final hari = namaHari[sekarang.weekday - 1];
      final bulan = namaBulan[sekarang.month - 1];

      return '$hari, ${sekarang.day} $bulan ${sekarang.year}';
    }

    return Row(
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 17,
          color: primaryLight,
        ),
        const SizedBox(width: 8),
        Text(
          formatTanggalSekarang(),
          style: const TextStyle(
            color: textSoft,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // MAIN ACTION
  // =========================================================

  Widget _buildMainAction(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(25),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const CatatPengambilanObatPage(),
            ),
          );

          if (!mounted) return;

          _refreshDashboard();
        },
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 57,
                height: 57,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.medication_liquid_rounded,
                  color: primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catat Pengambilan Obat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Catat siapa yang mengambil obat hari ini',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // SUMMARY
  // =========================================================

  Widget _buildSummary() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4C9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.medication_rounded,
                    color: Color(0xFFB68A00),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengambilan Obat',
                        style: TextStyle(
                          color: textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Jumlah pencatatan hari ini',
                        style: TextStyle(
                          color: textSoft,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                FutureBuilder<int>(
                  future: _jumlahPengambilanHariIni,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                        ),
                      );
                    }

                    final jumlah = snapshot.data ?? 0;

                    return Text(
                      '$jumlah',
                      style: const TextStyle(
                        color: primary,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            color: const Color(0xFFF0F0E9),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: FutureBuilder<int>(
                    future: _jumlahMahasantri,
                    builder: (context, snapshot) {
                      final jumlah = snapshot.data ?? 0;

                      return _SummaryItem(
                        icon: Icons.people_outline_rounded,
                        value: '$jumlah',
                        label: 'Mahasantri',
                      );
                    },
                  ),
                ),
                Container(
                  width: 1,
                  height: 38,
                  color: const Color(0xFFE8E8DF),
                ),
                Expanded(
                  child: FutureBuilder<int>(
                    future: _jumlahJenisObat,
                    builder: (context, snapshot) {
                      final jumlah = snapshot.data ?? 0;

                      return _SummaryItem(
                        icon: Icons.medication_outlined,
                        value: '$jumlah',
                        label: 'Jenis Obat',
                      );
                    },
                  ),
                ),
                Container(
                  width: 1,
                  height: 38,
                  color: const Color(0xFFE8E8DF),
                ),
                Expanded(
                  child: FutureBuilder<int>(
                    future: _jumlahDirawat,
                    builder: (context, snapshot) {
                      final jumlah = snapshot.data ?? 0;

                      return _SummaryItem(
                        icon: Icons.healing_outlined,
                        value: '$jumlah',
                        label: 'Dirawat',
                      );
                    },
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
  // MENU
  // =========================================================

  Widget _buildMenuGrid(BuildContext context) {
    return SizedBox(
      height: 150,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            SizedBox(
              width: 145,
              child: _MenuItem(
                icon: Icons.medication_outlined,
                title: 'Data Obat',
                subtitle: 'Kelola obat',
                background: const Color(0xFFEAF4EE),
                iconColor: primaryLight,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const DaftarObatPage(),
                    ),
                  );

                  if (!mounted) return;

                  _refreshDashboard();
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 145,
              child: _MenuItem(
                icon: Icons.history_rounded,
                title: 'Riwayat',
                subtitle: 'Pengambilan obat',
                background: const Color(0xFFFFF5D8),
                iconColor: const Color(0xFFAD8100),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const RiwayatPengambilanObatPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 145,
              child: _MenuItem(
                icon: Icons.healing_outlined,
                title: 'Perawatan',
                subtitle: 'Mahasantri dirawat',
                background: const Color(0xFFFDECEC),
                iconColor: Colors.redAccent,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const PerawatanPage(),
                    ),
                  );

                  if (!mounted) return;

                  _refreshDashboard();
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 145,
              child: _MenuItem(
                icon: Icons.assessment_outlined,
                title: 'Laporan',
                subtitle: 'Rekap bulanan',
                background: const Color(0xFFEAF0FA),
                iconColor: const Color(0xFF426A9E),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const LaporanPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            if (SupabaseService.currentRole == 'admin')
              SizedBox(
                width: 145,
                child: _MenuItem(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Kelola Petugas',
                  subtitle: 'Akun petugas',
                  background: const Color(0xFFF3EAFB),
                  iconColor: const Color(0xFF7B4FA3),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const KelolaPetugasPage(),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // RECENT ACTIVITY
  // =========================================================

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aktivitas Terbaru',
              style: TextStyle(
                color: textDark,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const RiwayatPengambilanObatPage(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: primaryLight,
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _aktivitasTerbaru,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return _buildActivityLoading();
            }

            if (snapshot.hasError) {
              return _buildActivityError(
                snapshot.error.toString(),
              );
            }

            final aktivitas = snapshot.data ?? [];

            if (aktivitas.isEmpty) {
              return _buildEmptyActivity();
            }

            return Column(
              children: aktivitas
                  .map(
                    (data) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: 10),
                      child: _buildActivityCard(data),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  // =========================================================
  // ACTIVITY LOADING
  // =========================================================

  Widget _buildActivityLoading() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),
      child: const Column(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primaryLight,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Memuat aktivitas terbaru...',
            style: TextStyle(
              color: textSoft,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTIVITY ERROR
  // =========================================================

  Widget _buildActivityError(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFDECEC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 25,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aktivitas belum dapat dimuat',
            style: TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Silakan coba muat ulang Dashboard.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSoft,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _refreshDashboard,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 17,
            ),
            label: const Text(
              'Muat ulang',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EMPTY ACTIVITY
  // =========================================================

  Widget _buildEmptyActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: primaryLight,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada pencatatan',
            style: TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Data pengambilan obat atau perawatan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSoft,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTIVITY CARD
  // =========================================================

  Widget _buildActivityCard(
    Map<String, dynamic> data,
  ) {
    final jenis =
        data['jenis']?.toString() ?? '';

    final namaMahasantri =
        data['nama_mahasantri']?.toString() ?? '-';

    final tanggal =
        data['tanggal'] as DateTime?;

    final isPengobatan =
        jenis == 'pengobatan';

    final namaObat =
        data['nama_obat']?.toString() ?? '-';

    final kegunaan =
        data['kegunaan']?.toString() ?? '';

    final keluhan =
        data['keluhan']?.toString() ?? '-';

    final status =
        data['status']?.toString() ?? '';

    final catatan =
        data['catatan']?.toString() ?? '';

    final fotoUrl =
        data['foto_url']?.toString();

    final waktu =
        tanggal == null
            ? '-'
            : _formatWaktu(tanggal);

    final tanggalLengkap =
        tanggal == null
            ? '-'
            : _formatTanggalSingkat(tanggal);

    final Color background =
        isPengobatan
            ? const Color(0xFFEAF4EE)
            : const Color(0xFFFDECEC);

    final Color iconColor =
        isPengobatan
            ? primaryLight
            : Colors.redAccent;

    final IconData icon =
        isPengobatan
            ? Icons.medication_liquid_rounded
            : Icons.healing_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8E8DF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FOTO AKTIVITAS
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: fotoUrl != null && fotoUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      fotoUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return Icon(
                          icon,
                          color: iconColor,
                          size: 25,
                        );
                      },
                    ),
                  )
                : Icon(
                    icon,
                    color: iconColor,
                    size: 25,
                  ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        namaMahasantri,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                      child: Text(
                        isPengobatan
                            ? 'OBAT'
                            : 'PERAWATAN',
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 8,
                          fontWeight:
                              FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                if (isPengobatan) ...[
                  Text(
                    namaObat,
                    style: const TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (kegunaan.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      kegunaan,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textSoft,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    'Keluhan: $keluhan',
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (status.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    _buildStatusBadge(status),
                  ],
                ],

                if (catatan.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    'Catatan: $catatan',
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textSoft,
                      fontSize: 10,
                    ),
                  ),
                ],

                const SizedBox(height: 7),

                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 13,
                      color: textSoft,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$tanggalLengkap • $waktu',
                      style: const TextStyle(
                        color: textSoft,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STATUS BADGE
  // =========================================================

  Widget _buildStatusBadge(String status) {
    final bool sedangDirawat =
        status.toLowerCase() == 'dirawat';

    final Color background =
        sedangDirawat
            ? const Color(0xFFFFF4C9)
            : const Color(0xFFEAF4EE);

    final Color color =
        sedangDirawat
            ? const Color(0xFF9A7500)
            : primaryLight;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          status.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // FORMAT WAKTU
  // =========================================================

  String _formatWaktu(DateTime tanggal) {
    final jam =
        tanggal.hour.toString().padLeft(2, '0');

    final menit =
        tanggal.minute.toString().padLeft(2, '0');

    return '$jam:$menit';
  }

  // =========================================================
  // FORMAT TANGGAL
  // =========================================================

  String _formatTanggalSingkat(DateTime tanggal) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }
}

// ===========================================================
// SUMMARY ITEM
// ===========================================================

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 19,
          color: _DashboardPageState.primaryLight,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: _DashboardPageState.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: _DashboardPageState.textSoft,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

// ===========================================================
// MENU ITEM
// ===========================================================

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color background;
  final Color iconColor;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(
              color: const Color(0xFFE8E8DF),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 23,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: _DashboardPageState.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _DashboardPageState.textSoft,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}