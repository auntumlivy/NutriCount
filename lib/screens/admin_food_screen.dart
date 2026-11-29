import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import '../widgets/app_widgets.dart';
import '../widgets/recipe_widgets.dart';
import 'admin_food_form_screen.dart';

/// Daftar rekomendasi makanan buatan admin per kategori BMI
/// (Underweight, Normal, Overweight, Obesitas). Dipakai sebagai tab
/// "Rekomendasi" di halaman Kelola Resep admin. Rekomendasi ini tampil di
/// halaman Rekomendasi Makanan pengguna, bukan di Resep Komunitas.
class AdminFoodList extends StatefulWidget {
  const AdminFoodList({super.key});

  @override
  State<AdminFoodList> createState() => _AdminFoodListState();
}

class _AdminFoodListState extends State<AdminFoodList> {
  static const _kategori = ['Underweight', 'Normal', 'Overweight', 'Obesitas'];

  late final Stream<List<FoodRecommendation>> _stream =
      DataService.instance.recommendationsStream();
  String? _filter; // null = semua kategori

  void _ubah(FoodRecommendation r) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => AdminFoodFormScreen(awal: r)));

  Future<void> _hapus(FoodRecommendation r) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus rekomendasi ini?'),
        content: Text('"${r.nama}" tidak akan tampil lagi ke pengguna.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await DataService.instance.deleteRecommendation(r.id);
      messenger
          .showSnackBar(const SnackBar(content: Text('Rekomendasi dihapus.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  Widget _foto(FoodRecommendation r) {
    if (r.foto.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.sageLight.withOpacity(0.55),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.restaurant, color: AppColors.sageDark),
      );
    }
    return RecipePhoto(data: r.foto, width: 72, height: 72);
  }

  Widget _kartu(FoodRecommendation r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.sageLight.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _ubah(r),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _foto(r),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: serif(size: AppText.body)),
                      const SizedBox(height: 4),
                      Text('±${r.kalori} kkal  ·  ${r.porsi}',
                          style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: AppText.small)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (r.kategori.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                  color: AppColors.fieldGrey,
                                  borderRadius: BorderRadius.circular(20)),
                              child: const Text('Hanya untuk pencatatan',
                                  style: TextStyle(
                                      fontSize: AppText.caption,
                                      fontWeight: FontWeight.w700)),
                            ),
                          for (final k in r.kategori)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                  color: BmiUtils.warna(k),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(k,
                                  style: const TextStyle(
                                      fontSize: AppText.caption,
                                      fontWeight: FontWeight.w700)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (v) => v == 'ubah' ? _ubah(r) : _hapus(r),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<FoodRecommendation>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(
                  icon: Icons.error_outline,
                  text: 'Gagal memuat rekomendasi.\n${snap.error}');
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final semua = snap.data!;
            final daftar = _filter == null
                ? semua
                : semua.where((r) => r.kategori.contains(_filter)).toList();

            return Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('Semua (${semua.length})'),
                          selected: _filter == null,
                          selectedColor: AppColors.sageLight,
                          backgroundColor: AppColors.fieldGrey,
                          side: BorderSide.none,
                          onSelected: (_) => setState(() => _filter = null),
                        ),
                      ),
                      for (final k in _kategori)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                                '$k (${semua.where((r) => r.kategori.contains(k)).length})'),
                            selected: _filter == k,
                            selectedColor: BmiUtils.warna(k),
                            backgroundColor: AppColors.fieldGrey,
                            side: BorderSide.none,
                            onSelected: (_) => setState(() => _filter = k),
                          ),
                        ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
                  child: Text(
                    'Makanan yang kamu tambahkan tampil di halaman Rekomendasi Makanan pengguna sesuai kategori BMI-nya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textHint, fontSize: AppText.small),
                  ),
                ),
                Expanded(
                  child: daftar.isEmpty
                      ? EmptyState(
                          icon: Icons.restaurant_menu_outlined,
                          text: _filter == null
                              ? 'Belum ada rekomendasi dari admin.\nTekan "Tambah" untuk membuat yang pertama.'
                              : 'Belum ada rekomendasi untuk kategori $_filter.')
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 96),
                          itemCount: daftar.length,
                          itemBuilder: (_, i) => _kartu(daftar[i]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
