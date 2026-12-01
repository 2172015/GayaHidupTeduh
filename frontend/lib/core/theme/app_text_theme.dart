import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Konfigurasi tipografi terpusat menggunakan font **Poppins**.
///
/// Hierarki warna default:
/// - **Judul layar, judul section, & judul kartu:** [AppColors.forestGreen]
/// - **Isi bacaan & subjudul kartu:** [AppColors.bodyText]
class AppTextTheme {
  AppTextTheme._();

  /// Nama keluarga font utama yang terdaftar di `pubspec.yaml`.
  static const String fontFamily = 'Poppins';

  /// Skema [TextTheme] standar untuk [ThemeData.textTheme] pada mode terang.
  static TextTheme get lightTextTheme {
    return const TextTheme(
      /// Judul besar pada halaman tab utama (*Home, Diary, Counseling, Profile*).
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.forestGreen,
      ),

      /// Heading utama layar atau penanda urutan seperti `"Day #1"`.
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 25,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.forestGreen,
      ),

      /// Judul pada header bar dan judul bagian (*Section Header*).
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.forestGreen,
      ),

      /// Judul item daftar, aspek refleksi, dan judul di dalam kartu.
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.forestGreen,
      ),

      /// Subjudul pengantar di bawah judul utama layar.
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.forestGreen,
      ),

      /// Teks bacaan utama berdurasi panjang (isi diary, catatan konselor, surat).
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.5,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: AppColors.bodyText,
      ),

      /// Teks paragraf standar, pertanyaan pemandu saat menulis, dan ringkasan konten.
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.bodyText,
      ),

      /// Teks metadata, waktu pembaruan, dan keterangan ringkas.
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.bodyText,
      ),

      /// Gaya teks default untuk tombol aksi utama.
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.forestGreen,
      ),

      /// Teks pertanyaan pemandu ringkas pada mode baca (detail diary / profil).
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.bodyText,
      ),

      /// Teks penghitung karakter (*counter*) dan label pill mikro.
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: AppColors.mutedText,
      ),
    );
  }

  /// Mengembalikan gaya judul kartu dengan default [AppColors.forestGreen]
  /// yang dapat di-override melalui parameter [color] atau [fontSize].
  static TextStyle cardTitle({Color? color, double fontSize = 18}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color ?? AppColors.forestGreen,
    );
  }

  /// Mengembalikan gaya subjudul kartu dengan default [AppColors.bodyText]
  /// yang dapat di-override melalui parameter [color] atau [fontSize].
  static TextStyle cardSubtitle({Color? color, double fontSize = 14}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: color ?? AppColors.bodyText,
    );
  }
}
