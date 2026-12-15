import "@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "@supabase/server";

export default {
  fetch: withSupabase({ auth: "user" }, async (req, ctx) => {
    try {
      // Hanya menerima POST
      if (req.method !== "POST") {
        return Response.json(
          {
            error: "Method tidak diizinkan.",
          },
          { status: 405 },
        );
      }

      // ID Admin yang sedang login
      const adminId = ctx.userClaims?.id;

      if (!adminId) {
        return Response.json(
          {
            error: "User tidak terautentikasi.",
          },
          { status: 401 },
        );
      }

      // Cek profil Admin
      const { data: adminProfile, error: adminProfileError } =
        await ctx.supabaseAdmin
          .from("profil_pengguna")
          .select("id, nama_lengkap, role, status")
          .eq("id", adminId)
          .maybeSingle();

      if (adminProfileError) {
        console.error("Gagal mengecek profil Admin:", adminProfileError);

        return Response.json(
          {
            error: "Gagal memeriksa profil Admin.",
          },
          { status: 500 },
        );
      }

      // Pastikan yang memanggil adalah Admin aktif
      if (
        !adminProfile ||
        adminProfile.role !== "admin" ||
        adminProfile.status !== "aktif"
      ) {
        return Response.json(
          {
            error: "Hanya Admin aktif yang dapat menghapus akun petugas.",
          },
          { status: 403 },
        );
      }

      // Ambil user_id dari request
      const body = await req.json();
      const userId = body.user_id;

      if (!userId || typeof userId !== "string") {
        return Response.json(
          {
            error: "user_id wajib diisi.",
          },
          { status: 400 },
        );
      }

      // Admin tidak boleh menghapus akun sendiri
      if (userId === adminId) {
        return Response.json(
          {
            error: "Admin tidak dapat menghapus akun sendiri.",
          },
          { status: 400 },
        );
      }

      // Pastikan target adalah petugas
      const { data: targetProfile, error: targetProfileError } =
        await ctx.supabaseAdmin
          .from("profil_pengguna")
          .select("id, nama_lengkap, email, role")
          .eq("id", userId)
          .maybeSingle();

      if (targetProfileError) {
        console.error(
          "Gagal mencari profil petugas:",
          targetProfileError,
        );

        return Response.json(
          {
            error: "Gagal mencari profil petugas.",
          },
          { status: 500 },
        );
      }

      if (!targetProfile) {
        return Response.json(
          {
            error: "Profil petugas tidak ditemukan.",
          },
          { status: 404 },
        );
      }

      if (targetProfile.role !== "petugas") {
        return Response.json(
          {
            error: "Akun tersebut bukan akun petugas.",
          },
          { status: 400 },
        );
      }

      // Hapus user dari Supabase Auth.
      // ctx.supabaseAdmin memiliki hak privileged di server.
      const { error: deleteAuthError } =
        await ctx.supabaseAdmin.auth.admin.deleteUser(userId);

      if (deleteAuthError) {
        console.error(
          "Gagal menghapus user Auth:",
          deleteAuthError,
        );

        return Response.json(
          {
            error: `Gagal menghapus akun Auth: ${deleteAuthError.message}`,
          },
          { status: 500 },
        );
      }

      // Bersihkan profil jika masih tersisa.
      // Jika FK profil sudah CASCADE, tidak masalah karena
      // delete akan menghasilkan 0 row.
      const { error: deleteProfileError } =
        await ctx.supabaseAdmin
          .from("profil_pengguna")
          .delete()
          .eq("id", userId);

      if (deleteProfileError) {
        console.error(
          "Akun Auth sudah terhapus tetapi profil gagal dibersihkan:",
          deleteProfileError,
        );

        return Response.json(
          {
            success: true,
            warning:
              "Akun Auth berhasil dihapus, tetapi profil pengguna perlu diperiksa.",
          },
          { status: 200 },
        );
      }

      return Response.json(
        {
          success: true,
          message: `Akun petugas ${targetProfile.nama_lengkap} berhasil dihapus.`,
        },
        { status: 200 },
      );
    } catch (error) {
      console.error("Unexpected error:", error);

      return Response.json(
        {
          error: "Terjadi kesalahan pada server.",
        },
        { status: 500 },
      );
    }
  }),
};