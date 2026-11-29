import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import 'app_widgets.dart';
import 'recipe_widgets.dart';

/// Kartu rekomendasi makanan buatan admin (tampil di halaman Rekomendasi
/// Makanan). Semua datanya (foto, kalori, bahan, langkah) berasal dari
/// Firebase yang diinput admin.
class RecommendationCard extends StatelessWidget {
  final FoodRecommendation data;
  const RecommendationCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => showRecommendationDetail(context, data),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.sageLight.withOpacity(0.8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: data.foto.isEmpty
                  ? _kosong()
                  : LayoutBuilder(
                      builder: (context, c) => SizedBox.expand(
                        child: RecipePhoto(
                          data: data.foto,
                          width: c.maxWidth,
                          height: c.maxHeight,
                          radius: 0,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(data.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: serif(size: AppText.body)),
                  const SizedBox(height: 4),
                  Text('±${data.kalori} kkal',
                      style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: AppText.small)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosong() => Container(
        color: AppColors.sageLight.withOpacity(0.55),
        alignment: Alignment.center,
        child: const Icon(Icons.restaurant,
            color: AppColors.sageDark, size: 40),
      );
}

/// Popup detail rekomendasi makanan dari admin.
Future<void> showRecommendationDetail(
    BuildContext context, FoodRecommendation r) {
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
      builder: (ctx, scroll) => _RecommendationDetail(data: r, scroll: scroll),
    ),
  );
}

class _RecommendationDetail extends StatelessWidget {
  final FoodRecommendation data;
  final ScrollController scroll;
  const _RecommendationDetail({required this.data, required this.scroll});

  Widget _bagian(String judul) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Text(judul, style: serif(size: AppText.subtitle)),
      );

  Widget _kosong() => Container(
        width: 140,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.sageLight.withOpacity(0.55),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.restaurant,
            color: AppColors.sageDark, size: 56),
      );

  @override
  Widget build(BuildContext context) {
    final r = data;
    return ListView(
      controller: scroll,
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
          child: r.foto.isEmpty
              ? _kosong()
              : RecipePhoto(
                  data: r.foto,
                  width: double.infinity,
                  height: 210,
                  radius: 24),
        ),
        const SizedBox(height: 16),
        Text(r.nama,
            textAlign: TextAlign.center, style: serif(size: AppText.title)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              color: AppColors.circleBlue.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Text('±${r.kalori} kkal', style: serif(size: AppText.display)),
              const SizedBox(height: 4),
              Text('per ${r.porsi}',
                  style: const TextStyle(color: AppColors.textHint)),
            ],
          ),
        ),
        if (r.kategori.isNotEmpty) ...[
          _bagian('Cocok untuk'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in r.kategori)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
        if (r.deskripsi.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(r.deskripsi, style: const TextStyle(fontSize: AppText.body)),
        ],
        if (r.bahan.isNotEmpty) ...[
          _bagian('Bahan'),
          for (final b in r.bahan)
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
        if (r.langkah.isNotEmpty) ...[
          _bagian('Cara membuat'),
          for (var i = 0; i < r.langkah.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                      width: 28,
                      child: Text('${i + 1}.',
                          style:
                              const TextStyle(fontWeight: FontWeight.w700))),
                  Expanded(child: Text(r.langkah[i])),
                ],
              ),
            ),
        ],
        const SizedBox(height: 12),
        const Text(
            'Kalori adalah perkiraan dan bisa berbeda tergantung porsi dan cara memasak.',
            style: TextStyle(
                color: AppColors.textHint, fontSize: AppText.caption)),
      ],
    );
  }
}
