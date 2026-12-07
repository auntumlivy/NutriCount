import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/recipe_form_screen.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import 'app_widgets.dart';
import 'food_thumb.dart';

/// Gabungkan hari yang dipilih dengan jam sekarang (untuk waktu pencatatan).
DateTime _waktuCatat(DateTime hari) {
  final n = DateTime.now();
  return DateTime(hari.year, hari.month, hari.day, n.hour, n.minute);
}

/// [simpanKeDaftar] = true -> makanan juga disimpan ke daftar pilihan pribadi.
/// Mengembalikan true jika tersimpan.
Future<bool> showFoodDialog(
    BuildContext context, {
      required String waktu,
      FoodLog? existing,
      String? namaAwal,
      bool simpanKeDaftar = false,
      DateTime? tanggal,
    }) async {
  final nama = TextEditingController(text: existing?.nama ?? namaAwal ?? '');
  final kal = TextEditingController(text: existing?.kalori.toString() ?? '');
  final fs = DataService.instance;
  final hari = tanggal ?? DateTime.now();

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(existing == null ? 'Tambah makanan ($waktu)' : 'Ubah $waktu'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
              controller: nama,
              decoration: const InputDecoration(hintText: 'Nama makanan')),
          const SizedBox(height: 12),
          TextField(
              controller: kal,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(hintText: 'Kalori per porsi (kkal)')),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textHint))),
        TextButton(
          onPressed: () {
            final k = int.tryParse(kal.text.trim());
            if (nama.text.trim().isEmpty || k == null || k < 0) {
              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                  content: Text('Isi nama makanan dan kalori dengan benar.')));
              return;
            }
            if (existing == null) {
              if (simpanKeDaftar) {
                unawaited(
                    fs.addCustomFood(nama.text.trim(), k).catchError((_) {}));
              }
              unawaited(fs
                  .addFood(FoodLog(
                nama: nama.text.trim(),
                kalori: k,
                waktu: waktu,
                hari: BmiUtils.dayKey(hari),
                tanggal: _waktuCatat(hari),
              ))
                  .catchError((_) {}));
            } else {
              unawaited(fs
                  .updateFood(existing.id, nama.text.trim(), k)
                  .catchError((_) {}));
            }
            Navigator.pop(ctx, true);
          },
          child: const Text('Simpan',
              style: TextStyle(
                  color: AppColors.sageDark, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Bottom sheet "Pilih makanan": cari dan filter (Semua / Rekomendasi /
/// Resep Saya / Resep Komunitas).
Future<void> showPilihMakananSheet(
    BuildContext context, {
      required String waktu,
      String? bmiKategori,
      DateTime? tanggal,
      List<FoodLog> sudahAda = const [],
    }) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (_) => _PilihMakananSheet(
      waktu: waktu,
      bmiKategori: bmiKategori,
      tanggal: tanggal ?? DateTime.now(),
      sudahAda: sudahAda,
    ),
  );
}

enum _Filter { semua, rekomendasi, resepSaya, resep }

const _namaFilter = {
  _Filter.semua: 'Semua',
  _Filter.rekomendasi: 'Rekomendasi',
  _Filter.resepSaya: 'Resep Saya',
  _Filter.resep: 'Resep Komunitas',
};

class _Pilihan {
  final String nama;
  final String emoji;
  final int kalori;
  final String foto;
  final String? idCustom;
  final bool resep;
  final bool pribadi;

  bool get dariAdmin => idCustom == null && !pribadi;

  const _Pilihan({
    required this.nama,
    required this.emoji,
    required this.kalori,
    this.foto = '',
    this.idCustom,
    this.resep = false,
    this.pribadi = false,
  });
}

class _PilihMakananSheet extends StatefulWidget {
  final String waktu;
  final String? bmiKategori;
  final DateTime tanggal;
  final List<FoodLog> sudahAda;

  const _PilihMakananSheet({
    required this.waktu,
    required this.bmiKategori,
    required this.tanggal,
    required this.sudahAda,
  });

  @override
  State<_PilihMakananSheet> createState() => _PilihMakananSheetState();
}

class _PilihMakananSheetState extends State<_PilihMakananSheet> {
  final _fs = DataService.instance;
  final _cari = TextEditingController();
  late final Stream<List<FoodItem>> _customS = _fs.customFoodsStream();
  late final Stream<List<Recipe>> _resepPribadiS =
  _fs.myPrivateRecipesStream();
  late final Stream<List<Recipe>> _resepS = _fs.approvedRecipesStream();
  late final Stream<List<FoodRecommendation>> _recS =
  _fs.recommendationsStream();
  String _q = '';
  _Filter _filter = _Filter.semua;

  _Pilihan _dariRekom(FoodRecommendation r) =>
      _Pilihan(nama: r.nama, emoji: '🍽️', kalori: r.kalori, foto: r.foto);

  List<_Pilihan> _susun(
      List<FoodItem> custom,
      List<Recipe> resepPribadi,
      List<Recipe> resep,
      List<FoodRecommendation> rekomSemua,
      ) {
    final q = _q.toLowerCase();

    final milikku = custom
        .map((f) => _Pilihan(
        nama: f.nama, emoji: f.emoji, kalori: f.kalori, idCustom: f.id))
        .toList();

    final pribadiList = resepPribadi
        .map((r) => _Pilihan(
      nama: r.judul,
      emoji: '🍽️',
      kalori: r.kalori,
      foto: r.foto,
      pribadi: true,
    ))
        .toList();

    final unik = <String, FoodRecommendation>{};
    for (final r in rekomSemua) {
      unik.putIfAbsent(r.nama, () => r);
    }
    final katalog = (unik.values.toList()
      ..sort((a, b) => a.nama.compareTo(b.nama)))
        .map(_dariRekom)
        .toList();
    final kategoriku = widget.bmiKategori ?? 'Normal';
    final rekom = rekomSemua
        .where((r) => r.kategori.contains(kategoriku))
        .map(_dariRekom)
        .toList();
    final komunitas = resep
        .map((r) => _Pilihan(
        nama: r.judul,
        emoji: '🍽️',
        kalori: r.kalori,
        foto: r.foto,
        resep: true))
        .toList();

    late final List<_Pilihan> dasar;
    switch (_filter) {
      case _Filter.rekomendasi:
        dasar = rekom;
        break;
      case _Filter.resepSaya:
        dasar = [...pribadiList, ...milikku];
        break;
      case _Filter.resep:
        dasar = komunitas;
        break;
      case _Filter.semua:
        dasar = [...pribadiList, ...milikku, ...katalog, ...komunitas];
        break;
    }
    return dasar.where((p) => p.nama.toLowerCase().contains(q)).toList();
  }

  void _catat(_Pilihan p) {
    final messenger = ScaffoldMessenger.of(context);
    final ada = widget.sudahAda.where((f) => f.nama == p.nama).toList();
    if (ada.isNotEmpty) {
      final f = ada.first;
      unawaited(_fs.updateFoodJumlah(f.id, f.jumlah + 1).catchError((_) {}));
    } else {
      unawaited(_fs
          .addFood(FoodLog(
        nama: p.nama,
        kalori: p.kalori,
        foto: p.foto,
        waktu: widget.waktu,
        hari: BmiUtils.dayKey(widget.tanggal),
        tanggal: _waktuCatat(widget.tanggal),
        dariAdmin: p.dariAdmin,
      ))
          .catchError((_) {}));
    }
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(
        content: Text('${p.nama} ditambahkan ke ${widget.waktu}.'),
        duration: const Duration(seconds: 2)));
  }

  Future<void> _bukaFormResepPribadi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const RecipeFormScreen(defaultPrivate: true)),
    );
    if (mounted) {
      setState(() => _filter = _Filter.resepSaya);
    }
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Widget _baris(_Pilihan p) {
    final sub = StringBuffer('±${p.kalori} kkal');
    if (p.pribadi) sub.write(' • resep pribadi');
    if (p.resep) sub.write(' • resep komunitas');
    if (p.idCustom != null) sub.write(' • buatanmu');

    return InkWell(
      onTap: () => _catat(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            FoodThumb(nama: p.nama, foto: p.foto, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: AppText.body, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub.toString(),
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: AppText.small)),
                ],
              ),
            ),
            if (p.idCustom != null)
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.textHint),
                onPressed: () => _fs.deleteCustomFood(p.idCustom!),
              )
            else
              const Padding(
                padding: EdgeInsets.all(8),
                child:
                Icon(Icons.add_circle_outline, color: AppColors.sageDark),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final tinggi = math.min(
        mq.size.height * 0.88, mq.size.height - mq.viewInsets.bottom - 60);

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: SizedBox(
        height: tinggi,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: StreamBuilder<List<FoodItem>>(
            stream: _customS,
            builder: (context, customSnap) {
              return StreamBuilder<List<Recipe>>(
                stream: _resepPribadiS,
                builder: (context, pribadiSnap) {
                  return StreamBuilder<List<Recipe>>(
                    stream: _resepS,
                    builder: (context, resepSnap) {
                      return StreamBuilder<List<FoodRecommendation>>(
                        stream: _recS,
                        builder: (context, recSnap) {
                          final daftar = _susun(
                            customSnap.data ?? [],
                            pribadiSnap.data ?? [],
                            resepSnap.data ?? [],
                            recSnap.data ?? [],
                          );

                          return Column(
                            children: [
                              Text('Pilih makanan • ${widget.waktu}',
                                  style: serif(size: AppText.subtitle)),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _cari,
                                onChanged: (v) => setState(() => _q = v.trim()),
                                decoration: const InputDecoration(
                                    hintText: 'Cari makanan...',
                                    prefixIcon: Icon(Icons.search)),
                              ),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final f in _Filter.values)
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          label: Text(_namaFilter[f]!),
                                          selected: _filter == f,
                                          showCheckmark: true,
                                          selectedColor: AppColors.sage,
                                          backgroundColor: AppColors.fieldGrey,
                                          side: BorderSide.none,
                                          onSelected: (_) =>
                                              setState(() => _filter = f),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: _bukaFormResepPribadi,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Buat Resep Pribadi'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.sageDark,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 4),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: daftar.isEmpty
                                    ? Center(
                                  child: Text(
                                      _filter == _Filter.resepSaya
                                          ? 'Belum ada resep pribadi.\nTekan "+ Buat Resep Pribadi" di atas.'
                                          : 'Makanan tidak ditemukan.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: AppColors.textHint)),
                                )
                                    : ListView.separated(
                                  itemCount: daftar.length,
                                  separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      color: AppColors.sageLight
                                          .withValues(alpha: 0.7)),
                                  itemBuilder: (_, i) => _baris(daftar[i]),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}