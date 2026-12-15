import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class SupabaseService {
  static final SupabaseClient client = Supabase.instance.client;
  
  static String? currentRole;
  static String? currentNama;
  static String? currentEmail;
  static Future<String?> getFotoProfilUrl() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      final profile = await client
          .from('profil_pengguna')
          .select('foto_profil_url')
          .eq('id', user.id)
          .maybeSingle();

      final fotoPath =
          profile?['foto_profil_url']?.toString();

      if (fotoPath == null || fotoPath.isEmpty) {
        return null;
      }

      return await client.storage
          .from('foto-profil')
          .createSignedUrl(
            fotoPath,
            60 * 60,
          );
    } catch (_) {
      return null;
    }
  }

  static Future<void> logout() async {
    await client.auth.signOut();

    currentRole = null;
    currentNama = null;
    currentEmail = null;
  }

  static Future<Map<String, dynamic>?> restoreSession() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      final profile = await client
          .from('profil_pengguna')
          .select(
            'id, nama_lengkap, email, role, status',
          )
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        await logout();
        return null;
      }

      if (profile['status'] != 'aktif') {
        await logout();
        return null;
      }

      currentRole = profile['role']?.toString();
      currentNama = profile['nama_lengkap']?.toString();
      currentEmail = profile['email']?.toString();

      return Map<String, dynamic>.from(profile);
    } catch (e) {
      await logout();
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getMahasantri() async {
    final response = await client
        .from('mahasantri')
        .select()
        .order('id');

    return List<Map<String, dynamic>>.from(response);
  }

  static Future<int> tambahMahasantri({
    required String nama,
    required String jenisKelamin,
  }) async {
    final response = await client
        .from('mahasantri')
        .insert({
          'nama': nama,
          'jenis_kelamin': jenisKelamin,
        })
        .select('id')
        .single();

    return (response['id'] as num).toInt();
  }

    static Future<void> editMahasantri({
    required int mahasantriId,
    required String nama,
    required String jenisKelamin,
  }) async {
    await client
        .from('mahasantri')
        .update({
          'nama': nama,
          'jenis_kelamin': jenisKelamin,
        })
        .eq('id', mahasantriId);
  }

  static Future<void> hapusMahasantri({
  required int mahasantriId,
  }) async {
    final pengobatan = await client
        .from('pengobatan')
        .select('id')
        .eq('mahasantri_id', mahasantriId);

    if (pengobatan.isNotEmpty) {
      throw Exception(
        'Mahasantri sudah memiliki riwayat pengambilan obat.',
      );
    }

    final perawatan = await client
        .from('perawatan')
        .select('id')
        .eq('mahasantri_id', mahasantriId);

    if (perawatan.isNotEmpty) {
      throw Exception(
        'Mahasantri sudah memiliki riwayat perawatan.',
      );
    }

    await client
        .from('mahasantri')
        .delete()
        .eq('id', mahasantriId);
  }

  static Future<List<Map<String, dynamic>>> getObat() async {
    final response = await client
        .from('obat')
        .select()
        .order('id');

    return List<Map<String, dynamic>>.from(response);
    }

    static Future<void> tambahObat({
    required String namaObat,
    required String kegunaan,
    String? fotoUrl,
    }) async {
    await client.from('obat').insert({
        'nama_obat': namaObat,
        'kegunaan': kegunaan,
        'foto_url': fotoUrl,
    });
    }

    static Future<void> editObat({
    required int obatId,
    required String namaObat,
    required String kegunaan,
    String? fotoUrl,
  }) async {
    await client
        .from('obat')
        .update({
          'nama_obat': namaObat,
          'kegunaan': kegunaan,
          'foto_url': fotoUrl,
        })
        .eq('id', obatId);
  }

  static Future<void> hapusObat({
    required int obatId,
  }) async {
    await client
        .from('obat')
        .delete()
        .eq('id', obatId);
  }

    static Future<void> tambahPengobatan({
    required int mahasantriId,
    required int obatId,
    required String catatan,
    }) async {
      await client.from('pengobatan').insert({
        'mahasantri_id': mahasantriId,
        'obat_id': obatId,
        'catatan': catatan,
      });
    }

  static Future<String> uploadFotoObat({
    required String filePath,
    required String fileName,
  }) async {
    final file = File(filePath);

    await client.storage
        .from('foto-obat')
        .upload(
          fileName,
          file,
          fileOptions: const FileOptions(
            upsert: true,
          ),
        );

    final signedUrl = await client.storage
        .from('foto-obat')
        .createSignedUrl(
          fileName,
          60 * 60 * 24 * 30,
        );

    debugPrint('URL FOTO OBAT: $signedUrl');

    return signedUrl;
  }

  static Future<List<Map<String, dynamic>>> getRiwayatPengobatan() async {
  final response = await client
      .from('pengobatan')
      .select('''
        id,
        catatan,
        tanggal,
        created_at,
        mahasantri:mahasantri_id (
          id,
          nama,
          jenis_kelamin
        ),
        obat:obat_id (
          id,
          nama_obat,
          foto_url,
          kegunaan
        )
      ''')
      .order('tanggal', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
  
  static Future<int> getJumlahPengambilanObatHariIni() async {
    final response = await client
        .from('pengobatan')
        .select('id, tanggal')
        .order('tanggal', ascending: false);

    final sekarang = DateTime.now();

    final jumlah = response.where((data) {
      final tanggal = DateTime.tryParse(
        data['tanggal']?.toString() ?? '',
      );

      if (tanggal == null) {
        return false;
      }

      final local = tanggal.toLocal();

      return local.year == sekarang.year &&
          local.month == sekarang.month &&
          local.day == sekarang.day;
    }).length;

    return jumlah;
  } 

  static Future<int> getJumlahMahasantri() async {
    final response = await client
        .from('mahasantri')
        .select('id');

    return response.length;
  }

  static Future<int> getJumlahJenisObat() async {
  final response = await client
      .from('obat')
      .select('id');

    return response.length;
  }

  static Future<int> getJumlahDirawat() async {
  final response = await client
      .from('perawatan')
      .select('id')
      .eq('status', 'dirawat');

    return response.length;
  }

  static Future<List<Map<String, dynamic>>> getPerawatan() async {
    final response = await client
        .from('perawatan')
        .select('''
          id,
          keluhan,
          tanggal_mulai,
          tanggal_selesai,
          status,
          catatan,
          foto_url,
          mahasantri:mahasantri_id (
            id,
            nama,
            jenis_kelamin
          )
        ''')
        .order('tanggal_mulai', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  static Future<String?> getFotoPerawatanUrl(
    String? fotoUrl,
  ) async {
    if (fotoUrl == null || fotoUrl.isEmpty) {
      return null;
    }

    try {
      final uri = Uri.tryParse(fotoUrl);

      if (uri == null) {
        return null;
      }

      const publicMarker =
          '/storage/v1/object/public/foto-perawatan/';

      const signedMarker =
          '/storage/v1/object/sign/foto-perawatan/';

      String? fotoPath;

      if (uri.path.contains(publicMarker)) {
        fotoPath = Uri.decodeComponent(
          uri.path.substring(
            uri.path.indexOf(publicMarker) +
                publicMarker.length,
          ),
        );
      } else if (uri.path.contains(signedMarker)) {
        fotoPath = Uri.decodeComponent(
          uri.path.substring(
            uri.path.indexOf(signedMarker) +
                signedMarker.length,
          ),
        );
      } else {
        fotoPath = fotoUrl;
      }

      if (fotoPath.isEmpty) {
        return null;
      }

      return await client.storage
          .from('foto-perawatan')
          .createSignedUrl(
            fotoPath,
            60 * 60,
          );
    } catch (_) {
      return null;
    }
  }

  static Future<void> tambahPerawatan({
    required int mahasantriId,
    required String keluhan,
    String? catatan,
    File? fotoFile,
  }) async {
    String? fotoUrl;

    if (fotoFile != null) {
      final namaFile =
          '${DateTime.now().millisecondsSinceEpoch}_$mahasantriId.jpg';

      await client.storage
          .from('foto-perawatan')
          .upload(
            namaFile,
            fotoFile,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );

      fotoUrl = await client.storage
          .from('foto-perawatan')
          .createSignedUrl(
            namaFile,
            60 * 60,
          );
    }

    await client.from('perawatan').insert({
      'mahasantri_id': mahasantriId,
      'keluhan': keluhan,
      'catatan': catatan,
      'status': 'dirawat',
      'foto_url': fotoUrl,
    });
  }

  static Future<void> selesaikanPerawatan({
    required int perawatanId,
    }) async {
      await client
          .from('perawatan')
          .update({
            'status': 'selesai',
            'tanggal_selesai': DateTime.now().toIso8601String(),
          })
          .eq('id', perawatanId);
    }

  static Future<List<Map<String, dynamic>>> getAktivitasTerbaru({
    int limit = 10,
  }) async {
    final pengobatanResponse = await client
        .from('pengobatan')
        .select('''
          id,
          catatan,
          tanggal,
          created_at,
          mahasantri:mahasantri_id (
            id,
            nama,
            jenis_kelamin
          ),
          obat:obat_id (
            id,
            nama_obat,
            kegunaan,
            foto_url
          )
        ''')
        .order('tanggal', ascending: false)
        .limit(limit);

    final perawatanResponse = await client
        .from('perawatan')
        .select('''
          id,
          keluhan,
          tanggal_mulai,
          tanggal_selesai,
          status,
          catatan,
          foto_url,
          mahasantri:mahasantri_id (
            id,
            nama,
            jenis_kelamin
          )
        ''')
        .order('tanggal_mulai', ascending: false)
        .limit(limit);

    final aktivitas = <Map<String, dynamic>>[];

    for (final data in pengobatanResponse) {
      final mahasantri = data['mahasantri'];
      final obat = data['obat'];

      final tanggalString =
          data['tanggal']?.toString() ??
          data['created_at']?.toString();

      final tanggal = DateTime.tryParse(tanggalString ?? '');

      if (tanggal == null) {
        continue;
      }

      aktivitas.add({
        'jenis': 'pengobatan',
        'id': data['id'],
        'tanggal': tanggal.toLocal(),
        'nama_mahasantri':
            mahasantri?['nama']?.toString() ?? '-',
        'jenis_kelamin':
            mahasantri?['jenis_kelamin']?.toString() ?? '-',
        'nama_obat':
            obat?['nama_obat']?.toString() ?? '-',
        'kegunaan':
            obat?['kegunaan']?.toString() ?? '-',
        'catatan':
            data['catatan']?.toString() ?? '',
        'status': null,
        'keluhan': null,
        'foto_url':
            obat?['foto_url']?.toString(),
      });
    }

    for (final data in perawatanResponse) {
      final mahasantri = data['mahasantri'];

      final tanggal = DateTime.tryParse(
        data['tanggal_mulai']?.toString() ?? '',
      );

      if (tanggal == null) {
        continue;
      }

      aktivitas.add({
        'jenis': 'perawatan',
        'id': data['id'],
        'tanggal': tanggal.toLocal(),
        'nama_mahasantri':
            mahasantri?['nama']?.toString() ?? '-',
        'jenis_kelamin':
            mahasantri?['jenis_kelamin']?.toString() ?? '-',
        'nama_obat': null,
        'kegunaan': null,
        'catatan':
            data['catatan']?.toString() ?? '',
        'status':
            data['status']?.toString() ?? 'dirawat',
        'keluhan':
            data['keluhan']?.toString() ?? '-',
        'foto_url':
            data['foto_url']?.toString(),
      });
    }

    aktivitas.sort((a, b) {
      final tanggalA = a['tanggal'] as DateTime;
      final tanggalB = b['tanggal'] as DateTime;

      return tanggalB.compareTo(tanggalA);
    });

    return aktivitas.take(limit).toList();
  }

  static Future<void> daftarPetugas({
    required String namaLengkap,
    required String email,
    required String password,
    required File fotoFile,
  }) async {
    try {
      final bytes = await fotoFile.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Foto profil tidak valid.');
      }

      final contentType = switch (fotoFile.path.toLowerCase()) {
        String path when path.endsWith('.png') => 'image/png',
        String path when path.endsWith('.webp') => 'image/webp',
        _ => 'image/jpeg',
      };

      final fotoBase64 = base64Encode(bytes);

      final response = await client.functions.invoke(
        'daftar-petugas',
        body: {
          'namaLengkap': namaLengkap,
          'email': email,
          'password': password,
          'fotoBase64': fotoBase64,
          'contentType': contentType,
        },
      );

      final data = response.data;

      if (data is Map && data['success'] == true) {
        return;
      }

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      throw Exception('Pendaftaran petugas gagal.');
    } on FunctionException catch (e) {
      final details = e.details;

      if (details is Map && details['message'] != null) {
        throw Exception(details['message'].toString());
      }

      throw Exception(
        e.reasonPhrase ?? 'Pendaftaran petugas gagal.',
      );
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Pendaftaran petugas gagal: $e');
    }
  }

  static Future<Map<String, dynamic>> loginPetugas({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Login ke Supabase Auth terlebih dahulu
      await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // 2. Setelah berhasil login, ambil profil pengguna
      final profile = await client
          .from('profil_pengguna')
          .select(
            'id, nama_lengkap, email, role, status',
          )
          .eq('id', client.auth.currentUser!.id)
          .maybeSingle();

      // 3. Profil tidak ditemukan
      if (profile == null) {
        await client.auth.signOut();

        throw Exception(
          'Profil pengguna tidak ditemukan.',
        );
      }

      // 4. Cek status akun
      if (profile['status'] != 'aktif') {
        await client.auth.signOut();

        throw Exception(
          'Akun belum disetujui oleh Admin.',
        );
      }

      // 5. Simpan informasi pengguna yang sedang login
      currentRole = profile['role']?.toString();
      currentNama = profile['nama_lengkap']?.toString();
      currentEmail = profile['email']?.toString();

      return Map<String, dynamic>.from(profile);
    } catch (e) {
      // Jangan mengubah pesan error kita sendiri
      if (e is Exception) {
        final message = e.toString();

        if (message.contains('Profil pengguna tidak ditemukan.') ||
            message.contains('Akun belum disetujui oleh Admin.')) {
          rethrow;
        }
      }

      throw Exception('Login gagal: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getDaftarPetugas() async {
    final response = await client
        .from('profil_pengguna')
        .select('id, nama_lengkap, email, role, status, created_at')
        .eq('role', 'petugas')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> setujuiPetugas({
    required String userId,
  }) async {
    await client
        .from('profil_pengguna')
        .update({
          'status': 'aktif',
        })
        .eq('id', userId);
  }

  static Future<void> hapusProfilPetugas({
    required String userId,
  }) async {
    final session = client.auth.currentSession;

    if (session == null) {
      throw Exception('Sesi login Admin tidak ditemukan.');
    }

    final response = await client.functions.invoke(
      'delete-user',
      headers: {
        'Authorization': 'Bearer ${session.accessToken}',
      },
      body: {
        'user_id': userId,
      },
    );

    if (response.data is Map &&
        response.data['success'] == true) {
      return;
    }

    if (response.data is Map &&
        response.data['error'] != null) {
      throw Exception(
        response.data['error'].toString(),
      );
    }

    throw Exception(
      'Gagal menghapus akun petugas.',
    );
  }

}