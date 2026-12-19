import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/produk.dart';

class KeranjangCubit extends Cubit<List<ItemKeranjang>> {
  KeranjangCubit() : super(const []);

  void tambah(Produk produk) {
    final items = List<ItemKeranjang>.of(state);
    final index = items.indexWhere((item) => item.produk.id == produk.id);
    if (index == -1) {
      items.add(ItemKeranjang(produk: produk));
    } else {
      items[index] = items[index].copyWith(jumlah: items[index].jumlah + 1);
    }
    emit(List<ItemKeranjang>.unmodifiable(items));
  }

  void kurangi(Produk produk) {
    final items = List<ItemKeranjang>.of(state);
    final index = items.indexWhere((item) => item.produk.id == produk.id);
    if (index == -1) return;
    if (items[index].jumlah == 1) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(jumlah: items[index].jumlah - 1);
    }
    emit(List<ItemKeranjang>.unmodifiable(items));
  }

  void kosongkan() => emit(const []);

  // Hapus hanya jumlah yang sudah berhasil disimpan saat checkout.
  void selesaikanPesanan(List<ItemKeranjang> dibeli) {
    if (identical(state, dibeli)) {
      kosongkan();
      return;
    }
    final jumlahDibeli = {
      for (final item in dibeli) item.produk.id: item.jumlah,
    };
    final sisa = <ItemKeranjang>[];
    for (final item in state) {
      final jumlah = item.jumlah - (jumlahDibeli[item.produk.id] ?? 0);
      if (jumlah > 0) sisa.add(item.copyWith(jumlah: jumlah));
    }
    emit(List<ItemKeranjang>.unmodifiable(sisa));
  }

  int get totalJumlah => state.fold<int>(0, (total, item) => total + item.jumlah);
  int get totalHarga => state.fold<int>(0, (total, item) => total + item.subtotal);
}
