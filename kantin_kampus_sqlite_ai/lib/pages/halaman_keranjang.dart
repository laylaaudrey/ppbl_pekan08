
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/produk.dart';
import '../models/pesanan.dart';
import '../cubit/keranjang_cubit.dart';
import '../database/database_helper.dart';
import '../widgets/cart_summary_bar.dart';

class HalamanKeranjang extends StatelessWidget {
  const HalamanKeranjang({super.key});

  Future<void> _konfirmasiKosongkan(
    BuildContext context,
  ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kosongkan Keranjang'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus '
            'semua produk dari keranjang?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Kosongkan'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (konfirmasi == true) {
      context.read<KeranjangCubit>().kosongkan();
    }
  }

  Future<void> _checkout(BuildContext context) async {
    final cubit = context.read<KeranjangCubit>();

    if (cubit.state.isEmpty) return;

    final totalJumlah = cubit.totalJumlah;
    final totalHarga = cubit.totalHarga;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Pesanan'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total item: $totalJumlah'),

              const SizedBox(height: 8),

              Text(
                'Total pembayaran: '
                '${formatRupiah(totalHarga)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Apakah Anda ingin menyelesaikan pesanan?',
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Konfirmasi'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (konfirmasi != true) return;

    // Checkout sementara.
    // Penyimpanan pesanan ke SQLite ditambahkan
    // pada tahap pengembangan berikutnya.
    cubit.kosongkan();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.check_circle_rounded,
            size: 64,
            color: Theme.of(dialogContext)
                .colorScheme
                .primary,
          ),

          title: const Text('Pesanan Berhasil'),

          content: const Text(
            'Simulasi pesanan berhasil diselesaikan. '
            'Terima kasih telah berbelanja '
            'di Kantin Kampus!',
            textAlign: TextAlign.center,
          ),

          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Selesai'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<KeranjangCubit, List<ItemKeranjang>>(
      builder: (context, items) {
        final cubit = context.read<KeranjangCubit>();

        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      size: 60,
                      color: colors.onPrimaryContainer,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Keranjang masih kosong',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Tambahkan makanan atau minuman '
                    'favoritmu dari halaman produk.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesanan Anda',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          '${cubit.totalJumlah} item '
                          'dalam keranjang',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  TextButton.icon(
                    onPressed: () {
                      _konfirmasiKosongkan(context);
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                    ),
                    label: const Text('Hapus Semua'),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),

                itemCount: items.length,

                separatorBuilder: (context, index) {
                  return const SizedBox(height: 12);
                },

                itemBuilder: (context, index) {
                  final item = items[index];

                  return Card(
                    margin: EdgeInsets.zero,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 72,
                            height: 80,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                item.produk.emoji,
                                style: const TextStyle(
                                  fontSize: 36,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.produk.nama,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  '${formatRupiah(
                                    item.produk.harga,
                                  )} / item',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        colors.onSurfaceVariant,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Wrap(
                                  alignment:
                                      WrapAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    Row(
                                      mainAxisSize:
                                          MainAxisSize.min,
                                      children: [
                                        IconButton.outlined(
                                          tooltip:
                                              'Kurangi jumlah',
                                          onPressed: () {
                                            cubit.kurangi(
                                              item.produk,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.remove,
                                            size: 18,
                                          ),
                                          style:
                                              IconButton.styleFrom(
                                            minimumSize:
                                                const Size(34, 34),
                                            padding:
                                                EdgeInsets.zero,
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        ),

                                        Padding(
                                          padding:
                                              const EdgeInsets
                                                  .symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Text(
                                            '${item.jumlah}',
                                            style:
                                                const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ),

                                        IconButton.filled(
                                          tooltip:
                                              'Tambah jumlah',
                                          onPressed: () {
                                            cubit.tambah(
                                              item.produk,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.add,
                                            size: 18,
                                          ),
                                          style:
                                              IconButton.styleFrom(
                                            minimumSize:
                                                const Size(34, 34),
                                            padding:
                                                EdgeInsets.zero,
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        ),
                                      ],
                                    ),

                                    Text(
                                      formatRupiah(
                                        item.subtotal,
                                      ),
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            CartSummaryBar(
              totalJumlah: cubit.totalJumlah,
              totalHarga: cubit.totalHarga,
              onCheckout: () {
                _checkout(context);
              },
            ),
          ],
        );
      },
    );
  }
}
