import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/cloudinary_service.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import '../widgets/app_widgets.dart';
import '../widgets/recipe_widgets.dart';

/// Form admin untuk menambah / mengubah rekomendasi makanan.
/// [awal] != null berarti mode ubah.
class AdminFoodFormScreen extends StatefulWidget {
  final FoodRecommendation? awal;
  const AdminFoodFormScreen({super.key, this.awal});

  @override
  State<AdminFoodFormScreen> createState() => _AdminFoodFormScreenState();
}

class _AdminFoodFormScreenState extends State<AdminFoodFormScreen> {
  static const _semuaKategori = [
    'Underweight',
    'Normal',
    'Overweight',
    'Obesitas',
  ];

  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _kalori;
  late final TextEditingController _porsi;
  late final TextEditingController _deskripsi;
  late final TextEditingController _bahan;
  late final TextEditingController _langkah;
  final Set<String> _kategori = {};
  bool _loading = false;

  String _fotoLama = ''; // URL foto yang sudah tersimpan (mode ubah)
  XFile? _fotoFile; // foto baru yang akan diunggah
  Uint8List? _foto; // pratinjau foto baru

  bool get _ubah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _nama = TextEditingController(text: a?.nama ?? '');
    _kalori = TextEditingController(text: a == null ? '' : '${a.kalori}');
    _porsi = TextEditingController(text: a?.porsi ?? '');
    _deskripsi = TextEditingController(text: a?.deskripsi ?? '');
    _bahan = TextEditingController(text: a?.bahan.join('\n') ?? '');
    _langkah = TextEditingController(text: a?.langkah.join('\n') ?? '');
    _fotoLama = a?.foto ?? '';
    if (a != null) _kategori.addAll(a.kategori);
  }

  @override
  void dispose() {
    _nama.dispose();
    _kalori.dispose();
    _porsi.dispose();
    _deskripsi.dispose();
    _bahan.dispose();
    _langkah.dispose();
    super.dispose();
  }

  List<String> _baris(String teks) => teks
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Future<void> _ambilFoto(ImageSource sumber) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(
        source: sumber,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _fotoFile = file;
        _foto = bytes;
      });
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text('Tidak bisa membuka foto: $e')));
    }
  }

  void _menuFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil dari kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _ambilFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _ambilFoto(ImageSource.gallery);
              },
            ),
            if (_foto != null || _fotoLama.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Hapus foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _fotoFile = null;
                    _foto = null;
                    _fotoLama = '';
                  });
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _label(String teks) => Text(teks.toUpperCase(),
      style: serif(
          size: AppText.small,
          weight: FontWeight.w400,
          color: AppColors.textHint,
          spacing: 2));

  Widget _kolomFoto() {
    Widget isi;
    if (_foto != null) {
      isi = Image.memory(_foto!, fit: BoxFit.cover, gaplessPlayback: true);
    } else if (_fotoLama.isNotEmpty) {
      isi = RecipePhoto(
          data: _fotoLama, width: double.infinity, height: 190, radius: 0);
    } else {
      isi = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined,
              size: 40, color: AppColors.sageDark),
          SizedBox(height: 8),
          Text('Ketuk untuk menambah foto makanan (opsional)',
              style: TextStyle(color: AppColors.textHint)),
        ],
      );
    }
    final adaFoto = _foto != null || _fotoLama.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Foto makanan'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _loading ? null : _menuFoto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 190,
                width: double.infinity,
                color: AppColors.fieldGrey,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    isi,
                    if (adaFoto)
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20)),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit, size: 16, color: Colors.white),
                              SizedBox(width: 6),
                              Text('Ganti',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kolomKategori() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Kategori BMI'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in _semuaKategori)
                FilterChip(
                  label: Text(k),
                  selected: _kategori.contains(k),
                  selectedColor: BmiUtils.warna(k),
                  backgroundColor: AppColors.fieldGrey,
                  checkmarkColor: AppColors.textDark,
                  side: BorderSide.none,
                  onSelected: _loading
                      ? null
                      : (v) => setState(() {
                            v ? _kategori.add(k) : _kategori.remove(k);
                          }),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Boleh lebih dari satu. Kosongkan semua jika makanan ini hanya untuk daftar pilihan saat mencatat makanan (tidak tampil di Rekomendasi Makanan).',
            style: TextStyle(
                fontSize: AppText.caption, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _isian(
    String label,
    TextEditingController c, {
    String? hint,
    int maxLines = 1,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          const SizedBox(height: 8),
          TextFormField(
            controller: c,
            enabled: !_loading,
            minLines: maxLines > 1 ? 3 : 1,
            maxLines: maxLines,
            keyboardType: keyboard,
            validator: validator,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _loading = true);
    try {
      var fotoUrl = _fotoLama;
      if (_fotoFile != null) {
        try {
          fotoUrl = await CloudinaryService.uploadImage(_fotoFile!,
              folder: 'nutricount/recommendations');
        } on TimeoutException {
          throw Exception(
              'Upload foto terlalu lama. Cek internet lalu coba lagi.');
        }
      }

      final r = FoodRecommendation(
        id: widget.awal?.id ?? '',
        nama: _nama.text.trim(),
        kalori: int.parse(_kalori.text.trim()),
        porsi: _porsi.text.trim().isEmpty ? '1 porsi' : _porsi.text.trim(),
        deskripsi: _deskripsi.text.trim(),
        bahan: _baris(_bahan.text),
        langkah: _baris(_langkah.text),
        foto: fotoUrl,
        kategori: _semuaKategori.where(_kategori.contains).toList(),
        dibuat: widget.awal?.dibuat ?? DateTime.now(),
      );

      final aksi = _ubah
          ? DataService.instance.updateRecommendation(r)
          : DataService.instance.addRecommendation(r);
      await aksi.timeout(const Duration(seconds: 30));
      messenger.showSnackBar(SnackBar(
          content: Text(_ubah
              ? 'Rekomendasi diperbarui.'
              : 'Rekomendasi ditambahkan.')));
      nav.pop();
    } on TimeoutException {
      messenger.showSnackBar(const SnackBar(
          content: Text('Koneksi lambat. Data akan tersimpan saat online.')));
      nav.pop();
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(
          content: Text(
              'Gagal menyimpan: ${e.toString().replaceFirst('Exception: ', '')}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text(_ubah ? 'Ubah Rekomendasi' : 'Tambah Rekomendasi',
            style: serif(size: AppText.section)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    'Makanan atau minuman langsung tampil ke pengguna sesuai kategori BMI yang dipilih, dan muncul di daftar pilihan saat mencatat makanan.',
                    style: TextStyle(color: AppColors.textHint)),
                const SizedBox(height: 20),
                _kolomFoto(),
                _isian('Nama makanan', _nama,
                    hint: 'Contoh: Bubur Kacang Hijau',
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Nama minimal 2 karakter'
                        : null),
                _kolomKategori(),
                _isian('Kalori per porsi (kkal)', _kalori,
                    hint: 'Contoh: 250',
                    keyboard: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return (n == null || n <= 0)
                          ? 'Isi angka kalori yang valid'
                          : null;
                    }),
                _isian('Takaran porsi', _porsi,
                    hint: 'Contoh: 1 mangkuk (kosongkan = 1 porsi)'),
                _isian('Deskripsi singkat', _deskripsi,
                    hint: 'Opsional', maxLines: 3),
                _isian('Bahan', _bahan,
                    hint: 'Opsional, satu bahan per baris', maxLines: 8),
                _isian('Cara membuat', _langkah,
                    hint: 'Opsional, satu langkah per baris', maxLines: 8),
                const SizedBox(height: 6),
                PrimaryButton(
                    label: _ubah ? 'Simpan Perubahan' : 'Tambah Rekomendasi',
                    onPressed: _simpan,
                    loading: _loading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
