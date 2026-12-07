import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/cloudinary_service.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/recipe_widgets.dart';

class RecipeFormScreen extends StatefulWidget {
  final bool adminMode;
  final bool defaultPrivate;
  final Recipe? awal;

  const RecipeFormScreen({
    super.key,
    this.adminMode = false,
    this.defaultPrivate = false,
    this.awal,
  });

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _form = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  final _bahan = TextEditingController();
  final _langkah = TextEditingController();
  final _kalori = TextEditingController();
  final _sumber = TextEditingController();
  bool _loading = false;
  bool _isPrivate = false;
  String _kategoriBMI = 'Semua Kategori';
  XFile? _fotoFile;
  Uint8List? _foto;
  String _fotoLama = '';

  bool get _ubah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a == null) {
      _isPrivate = widget.defaultPrivate;
      return;
    }
    _isPrivate = a.status == RecipeStatus.private;
    _judul.text = a.judul;
    _deskripsi.text = a.deskripsi;
    _bahan.text = a.bahan.join('\n');
    _langkah.text = a.langkah.join('\n');
    _kalori.text = '${a.kalori}';
    _sumber.text = a.sumberUrl;
    _kategoriBMI = a.kategoriBMI;
    _fotoLama = a.foto;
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

  Widget _kolomFoto() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FOTO MAKANAN',
              style: serif(
                  size: AppText.small,
                  weight: FontWeight.w400,
                  color: AppColors.textHint,
                  spacing: 2)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _menuFoto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 190,
                width: double.infinity,
                color: AppColors.fieldGrey,
                child: (_foto == null && _fotoLama.isEmpty)
                    ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined,
                        size: 40, color: AppColors.sageDark),
                    SizedBox(height: 8),
                    Text('Ketuk untuk menambah foto makanan (opsional)',
                        style: TextStyle(color: AppColors.textHint)),
                  ],
                )
                    : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_foto != null)
                      Image.memory(_foto!,
                          fit: BoxFit.cover, gaplessPlayback: true)
                    else
                      RecipePhoto(
                          data: _fotoLama,
                          width: double.infinity,
                          height: 190,
                          radius: 0),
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
                            Icon(Icons.edit,
                                size: 16, color: Colors.white),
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

  Widget _pemilihTujuan() {
    if (widget.adminMode || _ubah) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SIMPAN SEBAGAI',
              style: serif(
                  size: AppText.small,
                  weight: FontWeight.w400,
                  color: AppColors.textHint,
                  spacing: 2)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const SizedBox(
                    width: double.infinity,
                    child: Text('Resep Pribadi', textAlign: TextAlign.center),
                  ),
                  selected: _isPrivate,
                  selectedColor: AppColors.sage,
                  labelStyle: TextStyle(
                    color: _isPrivate ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: AppColors.fieldGrey,
                  side: BorderSide.none,
                  onSelected: _loading
                      ? null
                      : (_) => setState(() => _isPrivate = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const SizedBox(
                    width: double.infinity,
                    child: Text('Resep Komunitas', textAlign: TextAlign.center),
                  ),
                  selected: !_isPrivate,
                  selectedColor: AppColors.sage,
                  labelStyle: TextStyle(
                    color: !_isPrivate ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: AppColors.fieldGrey,
                  side: BorderSide.none,
                  onSelected: _loading
                      ? null
                      : (_) => setState(() => _isPrivate = false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _loading = true);
    try {
      var fotoUrl = _fotoLama;
      if (_fotoFile != null) {
        try {
          fotoUrl = await CloudinaryService.uploadImage(_fotoFile!,
              folder: 'nutricount/recipes');
        } on TimeoutException {
          throw Exception(
              'Upload foto terlalu lama. Cek internet lalu coba lagi.');
        }
      }

      final u = await DataService.instance.getUser();
      final nama = ((u?['nama'] ?? '') as String).trim();
      final resep = Recipe(
        id: widget.awal?.id ?? '',
        uid: widget.awal?.uid ?? '',
        status: _isPrivate
            ? RecipeStatus.private
            : (widget.awal?.status ?? RecipeStatus.pending),
        alasanTolak: widget.awal?.alasanTolak ?? '',
        judul: _judul.text.trim(),
        deskripsi: _deskripsi.text.trim(),
        bahan: _baris(_bahan.text),
        langkah: _baris(_langkah.text),
        kalori: int.parse(_kalori.text.trim()),
        kategoriBMI: _kategoriBMI,
        sumberUrl: _sumber.text.trim(),
        foto: fotoUrl,
        namaPembuat: _ubah
            ? widget.awal!.namaPembuat
            : (widget.adminMode
            ? 'Admin'
            : (nama.isEmpty ? 'Anonim' : nama)),
        dibuat: widget.awal?.dibuat ?? DateTime.now(),
      );

      final Future<void> aksi;
      if (_ubah) {
        final perluTinjau = !widget.adminMode && !_isPrivate;
        aksi =
            DataService.instance.updateRecipe(resep, ulangTinjau: perluTinjau);
      } else if (widget.adminMode) {
        aksi = DataService.instance.adminAddRecipe(resep);
      } else if (_isPrivate) {
        aksi = DataService.instance.addPrivateRecipe(resep);
      } else {
        aksi = DataService.instance.submitRecipe(resep);
      }

      await aksi.timeout(const Duration(seconds: 30));
      messenger.showSnackBar(SnackBar(
          content: Text(_ubah
              ? (widget.adminMode || _isPrivate
              ? 'Perubahan resep disimpan.'
              : 'Perubahan disimpan. Resep menunggu persetujuan admin.')
              : (widget.adminMode
              ? 'Resep diterbitkan.'
              : (_isPrivate
              ? 'Resep pribadi berhasil ditambahkan ke akunmu!'
              : 'Resep terkirim. Menunggu persetujuan admin.')))));
      nav.pop(true);
    } on TimeoutException {
      messenger.showSnackBar(const SnackBar(
          content: Text('Koneksi lambat. Resep akan tersimpan saat online.')));
      nav.pop(true);
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(
          content: Text(
              'Gagal mengirim: ${e.toString().replaceFirst('Exception: ', '')}')));
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    _bahan.dispose();
    _langkah.dispose();
    _kalori.dispose();
    _sumber.dispose();
    super.dispose();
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
          Text(label.toUpperCase(),
              style: serif(
                  size: AppText.small,
                  weight: FontWeight.w400,
                  color: AppColors.textHint,
                  spacing: 2)),
          const SizedBox(height: 8),
          TextFormField(
            controller: c,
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

  @override
  Widget build(BuildContext context) {
    final keterangan = _ubah
        ? (widget.adminMode || _isPrivate
        ? 'Perubahan langsung tersimpan.'
        : 'Setelah disimpan, resep masuk ke daftar Menunggu dan dicek admin lagi sebelum tampil di Resep Komunitas.')
        : (widget.adminMode
        ? 'Resep dari admin langsung tampil ke semua pengguna.'
        : (_isPrivate
        ? 'Resep langsung tersimpan di akunmu tanpa perlu persetujuan admin dan hanya muncul di akunmu.'
        : 'Resep akan dicek admin dulu sebelum tampil ke pengguna lain.'));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text(
            _ubah
                ? 'Edit Resep'
                : (widget.adminMode
                ? 'Tambah Resep (Admin)'
                : (_isPrivate ? 'Buat Resep Pribadi' : 'Kirim Resep')),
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
                _pemilihTujuan(),
                Text(keterangan,
                    style: const TextStyle(color: AppColors.textHint)),
                const SizedBox(height: 20),
                _kolomFoto(),
                _isian('Judul resep', _judul,
                    hint: 'Contoh: Sup Ayam Sayur',
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Judul minimal 3 karakter'
                        : null),
                _isian('Deskripsi singkat', _deskripsi,
                    hint: 'Opsional', maxLines: 3),
                DropdownButtonFormField<String>(
                  value: _kategoriBMI,
                  decoration: const InputDecoration(labelText: 'Kategori BMI'),
                  items: const [
                    'Semua Kategori',
                    'Underweight',
                    'Normal',
                    'Overweight',
                    'Obesitas',
                  ]
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: _loading
                      ? null
                      : (v) {
                    if (v != null) setState(() => _kategoriBMI = v);
                  },
                ),
                const SizedBox(height: 18),
                _isian('Bahan', _bahan,
                    hint: 'Satu bahan per baris',
                    maxLines: 8,
                    validator: (v) => _baris(v ?? '').isEmpty
                        ? 'Isi minimal satu bahan'
                        : null),
                _isian('Langkah', _langkah,
                    hint: 'Satu langkah per baris',
                    maxLines: 8,
                    validator: (v) => _baris(v ?? '').isEmpty
                        ? 'Isi minimal satu langkah'
                        : null),
                _isian('Kalori per porsi (kkal)', _kalori,
                    hint: 'Contoh: 250',
                    keyboard: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return (n == null || n <= 0)
                          ? 'Isi angka kalori yang valid'
                          : null;
                    }),
                _isian('Link sumber', _sumber,
                    hint: 'Opsional, kalau resep dari internet',
                    keyboard: TextInputType.url,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return null;
                      return t.startsWith('http')
                          ? null
                          : 'Link harus diawali http atau https';
                    }),
                const SizedBox(height: 6),
                PrimaryButton(
                    label: _ubah
                        ? 'Simpan Perubahan'
                        : (widget.adminMode
                        ? 'Terbitkan Resep'
                        : (_isPrivate
                        ? 'Simpan Resep Pribadi'
                        : 'Kirim untuk Ditinjau')),
                    onPressed: _kirim,
                    loading: _loading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}