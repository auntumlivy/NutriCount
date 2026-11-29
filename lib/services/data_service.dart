import '../models/models.dart';
import 'local_service.dart';

/// Antarmuka penyimpanan data. Layar hanya memakai [DataService.instance].
///  - Mode lokal (default, tanpa Firebase): [LocalService]
///  - Mode Firebase: lihat lib/main_firebase.dart
abstract class DataService {
  static DataService instance = LocalService();

  bool get adaAkun;

  /// Tombol Keluar/Logout tersedia (Firebase: sign out, demo lokal: kembali ke pilihan peran).
  bool get bisaKeluar;
  Future<void> keluar();

  Future<Map<String, dynamic>?> getUser();
  Stream<Map<String, dynamic>?> userStream();
  Future<void> updateUser(Map<String, dynamic> data);

  Future<void> addBmi(BmiRecord r);
  Stream<List<BmiRecord>> bmiStream();
  Future<void> updateBmi(String id, Map<String, dynamic> data);
  Future<void> deleteBmi(String id);

  Future<void> addFood(FoodLog f);
  Future<void> updateFood(String id, String nama, int kalori);
  Future<void> updateFoodJumlah(String id, int jumlah);
  Future<void> deleteFood(String id);
  Stream<List<FoodLog>> foodsByDay(String hari);
  Stream<List<FoodLog>> foodsSince(DateTime since);

  Future<void> addCustomFood(String nama, int kalori);
  Stream<List<FoodItem>> customFoodsStream();
  Future<void> deleteCustomFood(String id);

  // ---------- RESEP KOMUNITAS ----------
  /// User kirim resep -> status otomatis "pending".
  Future<void> submitRecipe(Recipe r);

  /// Resep yang sudah disetujui (dilihat semua user).
  Stream<List<Recipe>> approvedRecipesStream();

  /// Resep kiriman user yang sedang login (semua status).
  Stream<List<Recipe>> myRecipesStream();

  /// Antrean resep menunggu persetujuan (khusus admin).
  Stream<List<Recipe>> pendingRecipesStream();

  /// Admin: setujui / tolak resep.
  Future<void> setRecipeStatus(String id, String status, {String alasan = ''});

  Future<void> deleteRecipe(String id);

  /// Simpan hasil edit resep (berdasarkan r.id).
  /// [ulangTinjau] true (edit oleh pembuat) = status kembali "pending" dan
  /// alasan tolak dikosongkan, jadi resep yang sudah disetujui keluar dari
  /// Resep Komunitas sampai admin menyetujui lagi.
  /// false (edit oleh admin) = status tidak berubah.
  Future<void> updateRecipe(Recipe r, {required bool ulangTinjau});

  // ---------- KHUSUS ADMIN ----------
  /// Semua resep, semua status (untuk dashboard dan kelola resep admin).
  Stream<List<Recipe>> allRecipesStream();

  /// Admin menerbitkan resep langsung (status langsung "approved").
  Future<void> adminAddRecipe(Recipe r);

  // ---------- REKOMENDASI MAKANAN (ADMIN) ----------
  /// Semua rekomendasi makanan buatan admin. Halaman Rekomendasi Makanan
  /// menyaringnya sesuai kategori BMI pengguna; halaman admin menampilkan semua.
  Stream<List<FoodRecommendation>> recommendationsStream();

  /// Admin: tambah rekomendasi makanan untuk satu atau lebih kategori BMI.
  Future<void> addRecommendation(FoodRecommendation r);

  /// Admin: ubah rekomendasi yang sudah ada (berdasarkan r.id).
  Future<void> updateRecommendation(FoodRecommendation r);

  /// Admin: hapus rekomendasi.
  Future<void> deleteRecommendation(String id);
}
