import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';

enum TingkatAktivitas {
  sedentari,
  ringan,
  sedang,
  berat,
}

enum TujuanKalori {
  menurunkan,
  mempertahankan,
  menaikkan,
}

class BmiUtils {
  static double hitungBmi(double kg, double cm) => kg / pow(cm / 100, 2);

  static String kategori(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obesitas';
  }

  static Color warna(String kategori) {
    switch (kategori) {
      case 'Underweight':
        return AppColors.underweight;
      case 'Overweight':
        return AppColors.overweight;
      case 'Obesitas':
        return AppColors.obesitas;
      default:
        return AppColors.normal;
    }
  }

  /// Faktor aktivitas harian.
static double faktorAktivitas(TingkatAktivitas aktivitas) {
  switch (aktivitas) {
    case TingkatAktivitas.sedentari:
      return 1.2;
    case TingkatAktivitas.ringan:
      return 1.375;
    case TingkatAktivitas.sedang:
      return 1.55;
    case TingkatAktivitas.berat:
      return 1.725;
  }
}

/// Menghitung kebutuhan kalori harian.
static double kaloriHarian({
  required double berat,
  required double tinggi,
  required int usia,
  required bool pria,
  required String kategori,
  TingkatAktivitas aktivitas = TingkatAktivitas.ringan,
  TujuanKalori tujuan = TujuanKalori.mempertahankan,
}) 
{
  final bmr =
      10 * berat + 6.25 * tinggi - 5 * usia + (pria ? 5 : -161);

  final tdee = bmr * faktorAktivitas(aktivitas);

  switch (tujuan) {
    case TujuanKalori.menaikkan:
      return tdee + 250;
    case TujuanKalori.menurunkan:
      return tdee - 250;
    case TujuanKalori.mempertahankan:
      return tdee;
  }
}

  /// Rentang berat ideal (BMI 18,5 - 24,9).
  static (double, double) beratIdeal(double cm) {
    final m2 = pow(cm / 100, 2).toDouble();
    return (18.5 * m2, 24.9 * m2);
  }

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String fmtTanggal(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String fmt1(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  static String fmtKg(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  /// Hitung usia dari string dd/MM/yyyy.
  static int? usiaDariTanggal(String dob) {
    final p = dob.split('/');
    if (p.length != 3) return null;
    final d = int.tryParse(p[0]), m = int.tryParse(p[1]), y = int.tryParse(p[2]);
    if (d == null || m == null || y == null) return null;
    final now = DateTime.now();
    var age = now.year - y;
    if (now.month < m || (now.month == m && now.day < d)) age--;
    return age;
  }
}
