import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/cloudinary_service.dart';
import '../services/data_service.dart';

class AdminRecommendationScreen extends StatefulWidget {
  const AdminRecommendationScreen({super.key});

  @override
  State<AdminRecommendationScreen> createState() =>
      _AdminRecommendationScreenState();
}

class _AdminRecommendationScreenState extends State<AdminRecommendationScreen> {
  final _fs = DataService.instance;

  static const _semuaKategori = [
    'Underweight',
    'Normal',
    'Overweight',
    'Obesitas',
  ];

  Future<void> _formRekomendasi({FoodRecommendation? data}) async {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController(text: data?.nama ?? '');
    final kaloriController = TextEditingController(
      text: data?.kalori.toString() ?? '',
    );

    // kategori sekarang List<String> (boleh lebih dari satu)
    final Set<String> kategoriDipilih =
    data != null ? data.kategori.toSet() : {'Normal'};
    String foto = data?.foto ?? '';
    XFile? gambar;
    bool loading = false;
    bool kategoriKosong = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pilihGambar() async {
              final picker = ImagePicker();
              final hasil = await picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 80,
              );

              if (hasil != null) {
                setDialogState(() => gambar = hasil);
              }
            }

            Future<void> simpan() async {
              final formValid = formKey.currentState!.validate();
              if (kategoriDipilih.isEmpty) {
                setDialogState(() => kategoriKosong = true);
                return;
              }
              if (!formValid) return;

              setDialogState(() {
                kategoriKosong = false;
                loading = true;
              });

              try {
                if (gambar != null) {
                  foto = await CloudinaryService.uploadImage(gambar!);
                }

                final rekomendasi = FoodRecommendation(
                  id: data?.id ?? '',
                  nama: namaController.text.trim(),
                  kalori: int.parse(kaloriController.text.trim()),
                  porsi: data?.porsi ?? '1 porsi',
                  deskripsi: data?.deskripsi ?? '',
                  bahan: data?.bahan ?? const [],
                  langkah: data?.langkah ?? const [],
                  foto: foto,
                  kategori: _semuaKategori
                      .where(kategoriDipilih.contains)
                      .toList(),
                  dibuat: data?.dibuat ?? DateTime.now(),
                );

                if (data == null) {
                  await _fs.addRecommendation(rekomendasi);
                } else {
                  await _fs.updateRecommendation(rekomendasi);
                }

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      data == null
                          ? 'Rekomendasi berhasil ditambahkan'
                          : 'Rekomendasi berhasil diperbarui',
                    ),
                  ),
                );
              } catch (e) {
                setDialogState(() => loading = false);

                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan: $e')),
                );
              }
            }

            return AlertDialog(
              title: Text(
                data == null ? 'Tambah Rekomendasi' : 'Edit Rekomendasi',
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama makanan',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Nama makanan wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: kaloriController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Kalori (kkal)',
                          ),
                          validator: (v) {
                            final angka = int.tryParse(v ?? '');
                            if (angka == null || angka <= 0) {
                              return 'Masukkan kalori yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text('Kategori BMI (boleh lebih dari satu)'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _semuaKategori.map((k) {
                            return FilterChip(
                              label: Text(k),
                              selected: kategoriDipilih.contains(k),
                              onSelected: loading
                                  ? null
                                  : (dipilih) {
                                setDialogState(() {
                                  if (dipilih) {
                                    kategoriDipilih.add(k);
                                    kategoriKosong = false;
                                  } else {
                                    kategoriDipilih.remove(k);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        if (kategoriKosong)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Pilih minimal satu kategori',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        if (gambar != null)
                          Text('Foto dipilih: ${gambar!.name}')
                        else if (foto.isNotEmpty)
                          Image.network(
                            foto,
                            height: 100,
                            errorBuilder: (_, error, stack) =>
                            const Icon(Icons.broken_image),
                          ),
                        OutlinedButton.icon(
                          onPressed: loading ? null : pilihGambar,
                          icon: const Icon(Icons.image),
                          label: const Text('Pilih Foto Makanan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                  loading ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: loading ? null : simpan,
                  child: loading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    kaloriController.dispose();
  }

  Future<void> _hapusRekomendasi(FoodRecommendation r) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Rekomendasi'),
        content: Text('Yakin ingin menghapus ${r.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await _fs.deleteRecommendation(r.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Rekomendasi Makanan'),
        actions: [
          IconButton(
            onPressed: () => _formRekomendasi(),
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Rekomendasi',
          ),
        ],
      ),
      body: StreamBuilder<List<FoodRecommendation>>(
        stream: _fs.recommendationsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Terjadi kesalahan: ${snapshot.error}'),
            );
          }

          final rekomendasi = snapshot.data ?? [];

          if (rekomendasi.isEmpty) {
            return const Center(
              child: Text('Belum ada rekomendasi makanan.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rekomendasi.length,
            itemBuilder: (context, index) {
              final r = rekomendasi[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: r.foto.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      r.foto,
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.restaurant, size: 30),
                    ),
                  )
                      : const Icon(Icons.restaurant, size: 30),
                  title: Text(r.nama),
                  subtitle: Text(
                    '${r.kalori} kkal • ${r.kategori.join(', ')}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (aksi) {
                      if (aksi == 'edit') {
                        _formRekomendasi(data: r);
                      } else if (aksi == 'hapus') {
                        _hapusRekomendasi(r);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}