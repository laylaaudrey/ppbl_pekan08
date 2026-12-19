
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/produk.dart';
import '../cubit/keranjang_cubit.dart';
import '../widgets/product_card.dart';

class HalamanProduk extends StatefulWidget {
  const HalamanProduk({super.key});

  @override
  State<HalamanProduk> createState() => _HalamanProdukState();
}

class _HalamanProdukState extends State<HalamanProduk> {
  String kategoriAktif = 'Semua';
  String kataKunci = '';

  final List<String> kategori = const [
    'Semua',
    'Makanan',
    'Minuman',
    'Camilan',
  ];

  final List<Produk> daftarProduk = const [
    Produk(
      id: 1,
      nama: 'Nasi Goreng',
      harga: 12000,
      kategori: 'Makanan',
      emoji: '🍛',
    ),
    Produk(
      id: 2,
      nama: 'Mie Ayam',
      harga: 10000,
      kategori: 'Makanan',
      emoji: '🍜',
    ),
    Produk(
      id: 3,
      nama: 'Nasi Ayam',
      harga: 15000,
      kategori: 'Makanan',
      emoji: '🍗',
    ),
    Produk(
      id: 4,
      nama: 'Bakso',
      harga: 12000,
      kategori: 'Makanan',
      emoji: '🥣',
    ),
    Produk(
      id: 5,
      nama: 'Es Teh',
      harga: 3000,
      kategori: 'Minuman',
      emoji: '🥤',
    ),
    Produk(
      id: 6,
      nama: 'Kopi Susu',
      harga: 8000,
      kategori: 'Minuman',
      emoji: '☕',
    ),
    Produk(
      id: 7,
      nama: 'Roti Bakar',
      harga: 7000,
      kategori: 'Camilan',
      emoji: '🍞',
    ),
    Produk(
      id: 8,
      nama: 'Kentang Goreng',
      harga: 8000,
      kategori: 'Camilan',
      emoji: '🍟',
    ),
    Produk(
      id: 9,
      nama: 'Es Jeruk',
      harga: 5000,
      kategori: 'Minuman',
      emoji: '🍊',
    ),
    Produk(
      id: 10,
      nama: 'Donat',
      harga: 4000,
      kategori: 'Camilan',
      emoji: '🍩',
    ),
  ];

  List<Produk> get produkTerfilter {
    return daftarProduk.where((produk) {
      final sesuaiKategori =
          kategoriAktif == 'Semua' ||
          produk.kategori == kategoriAktif;

      final sesuaiPencarian = produk.nama
          .toLowerCase()
          .contains(kataKunci.trim().toLowerCase());

      return sesuaiKategori && sesuaiPencarian;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final produk = produkTerfilter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            16, 20, 16, 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mau pesan apa hari ini?',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Pilih makanan dan minuman favoritmu.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                onChanged: (value) {
                  setState(() {
                    kataKunci = value;
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Cari produk...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          child: Row(
            children: kategori.map((item) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(item),
                  selected: kategoriAktif == item,
                  onSelected: (_) {
                    setState(() {
                      kategoriAktif = item;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            16, 16, 16, 12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Produk',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                '${produk.length} produk',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: produk.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 64,
                        color: colors.onSurfaceVariant,
                      ),

                      const SizedBox(height: 12),

                      const Text('Produk tidak ditemukan'),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final lebar = constraints.maxWidth;

                    final int jumlahKolom = lebar >= 1000
                        ? 5
                        : lebar >= 750
                            ? 4
                            : lebar >= 540
                                ? 3
                                : lebar >= 340
                                    ? 2
                                    : 1;

                    return GridView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior
                              .onDrag,

                      padding: const EdgeInsets.fromLTRB(
                        16, 0, 16, 16,
                      ),

                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: jumlahKolom,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 210,
                      ),

                      itemCount: produk.length,

                      itemBuilder: (context, index) {
                        final item = produk[index];

                        return ProductCard(
                          produk: item,
                          onTambah: () {
                            context
                                .read<KeranjangCubit>()
                                .tambah(item);

                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${item.nama} ditambahkan '
                                    'ke keranjang',
                                  ),
                                  duration: const Duration(
                                    seconds: 1,
                                  ),
                                  behavior:
                                      SnackBarBehavior.floating,
                                ),
                              );
                          },
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
