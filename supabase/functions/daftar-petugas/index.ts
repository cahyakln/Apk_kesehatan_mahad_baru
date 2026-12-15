import "@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "@supabase/server";

const MAX_FILE_SIZE = 2 * 1024 * 1024; // 2 MB

const ALLOWED_TYPES: Record<string, string> = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
};

export default {
  fetch: withSupabase(
    { auth: ["publishable", "secret"] },
    async (req, ctx) => {
      try {
        if (req.method !== "POST") {
          return Response.json(
            {
              message: "Method tidak diizinkan.",
            },
            { status: 405 },
          );
        }

        const body = await req.json();

        const namaLengkap =
          typeof body.namaLengkap === "string"
            ? body.namaLengkap.trim()
            : "";

        const email =
          typeof body.email === "string"
            ? body.email.trim().toLowerCase()
            : "";

        const password =
          typeof body.password === "string"
            ? body.password
            : "";

        const fotoBase64 =
          typeof body.fotoBase64 === "string"
            ? body.fotoBase64
            : "";

        const contentType =
          typeof body.contentType === "string"
            ? body.contentType
            : "";

        if (
          !namaLengkap ||
          !email ||
          !password ||
          !fotoBase64 ||
          !contentType
        ) {
          return Response.json(
            {
              message: "Data pendaftaran belum lengkap.",
            },
            { status: 400 },
          );
        }

        if (password.length < 6) {
          return Response.json(
            {
              message: "Password minimal 6 karakter.",
            },
            { status: 400 },
          );
        }

        const extension = ALLOWED_TYPES[contentType];

        if (!extension) {
          return Response.json(
            {
              message:
                "Format foto tidak didukung. Gunakan JPG, PNG, atau WEBP.",
            },
            { status: 400 },
          );
        }

        const cleanedBase64 = fotoBase64.includes(",")
          ? fotoBase64.split(",").pop()!
          : fotoBase64;

        const binaryString = atob(cleanedBase64);
        const fileSize = binaryString.length;

        if (fileSize > MAX_FILE_SIZE) {
          return Response.json(
            {
              message: "Ukuran foto maksimal 2 MB.",
            },
            { status: 400 },
          );
        }

        const fileBytes = new Uint8Array(fileSize);

        for (let i = 0; i < fileSize; i++) {
          fileBytes[i] = binaryString.charCodeAt(i);
        }

        // Membuat akun melalui Supabase Auth.
        // Trigger database otomatis membuat profil_pengguna.
        const {
          data: authData,
          error: signUpError,
        } = await ctx.supabase.auth.signUp({
          email,
          password,
          options: {
            data: {
              nama_lengkap: namaLengkap,
            },
            emailRedirectTo:
              "io.kesehatanmahad.app://login-callback/",
          },
        });

        if (signUpError) {
          return Response.json(
            {
              message: signUpError.message,
            },
            { status: 400 },
          );
        }

        const user = authData.user;

        if (!user) {
          return Response.json(
            {
              message: "Pendaftaran akun gagal.",
            },
            { status: 400 },
          );
        }

        const filePath = `${user.id}/profil.${extension}`;

        // Upload foto menggunakan client Admin di server.
        const { error: uploadError } =
          await ctx.supabaseAdmin.storage
            .from("foto-profil")
            .upload(filePath, fileBytes, {
              contentType,
              cacheControl: "3600",
              upsert: false,
            });

        if (uploadError) {
          await ctx.supabaseAdmin.auth.admin.deleteUser(
            user.id,
          );

          return Response.json(
            {
              message:
                "Foto profil gagal diupload: " +
                uploadError.message,
            },
            { status: 500 },
          );
        }

        // Simpan PATH file, bukan signed URL.
        const { error: profileError } =
          await ctx.supabaseAdmin
            .from("profil_pengguna")
            .update({
              foto_profil_url: filePath,
            })
            .eq("id", user.id);

        if (profileError) {
          await ctx.supabaseAdmin.storage
            .from("foto-profil")
            .remove([filePath]);

          await ctx.supabaseAdmin.auth.admin.deleteUser(
            user.id,
          );

          return Response.json(
            {
              message:
                "Profil berhasil dibuat, tetapi foto gagal "
                + "ditautkan ke profil.",
            },
            { status: 500 },
          );
        }

        return Response.json({
          success: true,
          message:
            "Pendaftaran petugas berhasil. Silakan "
            + "konfirmasi email dan tunggu persetujuan Admin.",
        });
      } catch (error) {
        console.error("Error daftar-petugas:", error);

        return Response.json(
          {
            message:
              error instanceof Error
                ? error.message
                : "Terjadi kesalahan pada server.",
          },
          { status: 500 },
        );
      }
    },
  ),
};