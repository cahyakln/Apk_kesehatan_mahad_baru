import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/supabase_service.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rcdgzqhkctxvpyuupwzs.supabase.co',
    publishableKey: 'sb_publishable_mSk7qC_VCiaLuVrEMkP-QQ_rMp-Bh-X',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kesehatan Ma\'had',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const AuthCheckPage(),
    );
  }
}

class AuthCheckPage extends StatefulWidget {
  const AuthCheckPage({super.key});

  @override
  State<AuthCheckPage> createState() => _AuthCheckPageState();
}

class _AuthCheckPageState extends State<AuthCheckPage> {
  @override
  void initState() {
    super.initState();
    _cekSession();
  }

  Future<void> _cekSession() async {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      try {
        await SupabaseService.restoreSession();

        if (!mounted) return;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const DashboardPage(),
            ),
          );
        });
      } catch (_) {
        await Supabase.instance.client.auth.signOut();

        if (!mounted) return;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginPage(),
            ),
          );
        });
      }
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class TestConnectionPage extends StatefulWidget {
  const TestConnectionPage({super.key});

  @override
  State<TestConnectionPage> createState() => _TestConnectionPageState();
}

class _TestConnectionPageState extends State<TestConnectionPage> {
  String hasil = 'Belum melakukan pengecekan.';
  bool loading = false;

  Future<void> cekKoneksi() async {
    setState(() {
      loading = true;
      hasil = 'Sedang menghubungkan ke Supabase...';
    });

    try {
      final data = await SupabaseService.getMahasantri();

      setState(() {
        hasil = 'Koneksi berhasil!\n\n'
            'Jumlah data mahasantri: ${data.length}';
      });
    } catch (e) {
      setState(() {
        hasil = 'Koneksi gagal.\n\nError:\n$e';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tes Supabase'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_outlined,
                size: 70,
              ),
              const SizedBox(height: 20),
              const Text(
                'Koneksi Database',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hasil,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: loading ? null : cekKoneksi,
                icon: const Icon(Icons.wifi),
                label: Text(
                  loading ? 'Mengecek...' : 'Cek Koneksi',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}