import 'package:flutter/material.dart';
import '../data/resep_bawaan.dart';
import '../models/models.dart';
import '../screens/recipe_detail_screen.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import 'app_widgets.dart';
import 'recipe_widgets.dart';

/// Popup detail makanan: kalori, kategori yang cocok, resep, dan
/// resep komunitas yang terkait.
Future<void> showFoodDetail(
    BuildContext context, {
      required String nama,
      required String emoji,
      int? kalori,
    }) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => _FoodDetail(
        nama: nama,
        emoji: emoji,
        kalori: kalori,
        scroll: scroll,
      ),
    ),
  );
}

class _FoodDetail extends StatefulWidget {
  final String nama;
  final String emoji; // hanya dipakai sebagai placeholder bila tidak ada foto
  final int? kalori;
  final ScrollController scroll;
  const _FoodDetail(
      {required this.nama,
        required this.emoji,
        required this.kalori,
        required this.scroll});

  @override
  State<_FoodDetail> createState() => _FoodDetailState();
}

class _FoodDetailState extends State<_FoodDetail> {
  late final Stream<List<Recipe>> _komunitas =
  DataService.instance.approvedRecipesStream();
  late final Stream<List<FoodRecommendation>> _rekomendasi =
  DataService.instance.recommendationsStream();

  static const _semuaKategori = [
    'Underweight',
    'Normal',
    'Overweight',
    'Obesitas',
  ];

  static const _abaikan = {
    'nasi', 'goreng', 'rebus', 'kukus', 'panggang', 'sayur', 'plain',
    'full', 'cream', 'instan', 'lembar', 'dengan', 'bening',
  };

  List<Recipe> _terkait(List<Recipe> semua) {
    final kunci = widget.nama
        .toLowerCase()
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.length >= 4 && !_abaikan.contains(w))
        .toList();
    return semua.where((r) {
      final j = r.judul.toLowerCase();
      return j.contains(widget.nama.toLowerCase()) ||
          kunci.any((k) => j.contains(k));
    }).toList();
  }

  Widget _bagian(String judul) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(judul, style: serif(size: AppText.subtitle)),
  );

  Widget _emojiBox() => Container(
    width: 140,
    height: 140,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.sageLight.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Text(widget.emoji, style: const TextStyle(fontSize: 56)),
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FoodRecommendation>>(
      stream: _rekomendasi,
      builder: (context, snapRek) {
        // Cari rekomendasi admin dengan nama yang sama
        FoodRecommendation? rek;
        for (final r in snapRek.data ?? const <FoodRecommendation>[]) {
          if (r.nama.toLowerCase() == widget.nama.toLowerCase()) {
            rek = r;
            break;
          }
        }

        final resep = cariResepBawaan(widget.nama);
        final fotoUrl = kFotoMakanan[widget.nama] ??
            ((rek != null && rek.foto.isNotEmpty) ? rek.foto : null);
        final kalori = widget.kalori ?? rek?.kalori;
        final porsi = resep?.porsi ?? rek?.porsi;
        final bahan = resep?.bahan ?? rek?.bahan ?? const <String>[];
        final langkah = resep?.langkah ?? rek?.langkah ?? const <String>[];
        final adaResep = bahan.isNotEmpty || langkah.isNotEmpty;
        final cocok = [
          for (final k in _semuaKategori)
            if (rek?.kategori.contains(k) ?? false) k
        ];

        return ListView(
          controller: widget.scroll,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.fieldGrey,
                    borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: fotoUrl != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  fotoUrl,
                  width: double.infinity,
                  height: 210,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      width: double.infinity,
                      height: 210,
                      color: AppColors.sageLight.withValues(alpha: 0.35),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.sageDark,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => _emojiBox(),
                ),
              )
                  : _emojiBox(),
            ),
            const SizedBox(height: 16),
            Text(widget.nama,
                textAlign: TextAlign.center,
                style: serif(size: AppText.title)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                  color: AppColors.circleBlue.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Text(kalori == null ? '-' : '±$kalori kkal',
                      style: serif(size: AppText.display)),
                  const SizedBox(height: 4),
                  Text(porsi == null ? 'estimasi per porsi' : 'per $porsi',
                      style: const TextStyle(color: AppColors.textHint)),
                ],
              ),
            ),
            if (cocok.isNotEmpty) ...[
              _bagian('Cocok untuk'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in cocok)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: BmiUtils.warna(k),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(k,
                          style: const TextStyle(
                              fontSize: AppText.small,
                              fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ],
            if (adaResep) ...[
              if (bahan.isNotEmpty) ...[
                _bagian('Bahan'),
                for (final b in bahan)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(b)),
                      ],
                    ),
                  ),
              ],
              if (langkah.isNotEmpty) ...[
                _bagian('Cara membuat'),
                for (var i = 0; i < langkah.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            width: 28,
                            child: Text('${i + 1}.',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700))),
                        Expanded(child: Text(langkah[i])),
                      ],
                    ),
                  ),
              ],
            ] else ...[
              _bagian('Resep'),
              const Text(
                  'Resep untuk makanan ini belum tersedia. Lihat resep komunitas di bawah atau kirim resepmu sendiri lewat tombol Resep Komunitas.',
                  style: TextStyle(color: AppColors.textHint)),
            ],
            const SizedBox(height: 12),
            const Text(
                'Kalori adalah perkiraan dan bisa berbeda tergantung porsi dan cara memasak.',
                style: TextStyle(
                    color: AppColors.textHint, fontSize: AppText.caption)),
            StreamBuilder<List<Recipe>>(
              stream: _komunitas,
              builder: (context, snap) {
                final list = _terkait(snap.data ?? const []);
                if (list.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bagian('Resep dari komunitas'),
                    for (final r in list)
                      RecipeCard(
                        resep: r,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => RecipeDetailScreen(resep: r))),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}