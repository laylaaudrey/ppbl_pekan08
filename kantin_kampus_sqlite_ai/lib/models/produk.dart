
class Produk {
  final int id;
  final String nama;
  final int harga;
  final String kategori;
  final String emoji;

  const Produk({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    required this.emoji,
  });
}

class ItemKeranjang {
  final Produk produk;
  final int jumlah;

  const ItemKeranjang({
    required this.produk,
    this.jumlah = 1,
  }) : assert(jumlah > 0);

  int get subtotal => produk.harga * jumlah;

  ItemKeranjang copyWith({
    Produk? produk,
    int? jumlah,
  }) {
    return ItemKeranjang(
      produk: produk ?? this.produk,
      jumlah: jumlah ?? this.jumlah,
    );
  }
}

String formatRupiah(int nominal) {
  final hasil = nominal.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$hasil';
}
