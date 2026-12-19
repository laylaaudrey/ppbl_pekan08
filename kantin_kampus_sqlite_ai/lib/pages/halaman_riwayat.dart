import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/pesanan.dart';
import '../models/produk.dart';
import '../widgets/theme_toggle_button.dart';

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  late Future<List<Pesanan>> _futurePesanan;
  final Set<int> _idDihapus = {};
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _futurePesanan = DatabaseHelper.instance.ambilSemuaPesanan();
  }

  Future<void> _muatUlang() async {
    if (!mounted) return;
    final future = DatabaseHelper.instance.ambilSemuaPesanan();
    setState(() => _futurePesanan = future);
    try {
      await future;
    } catch (_) {
      // FutureBuilder akan menampilkan kesalahan.
    }
  }

  void _pesan(String pesan, {bool gagal = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(pesan), backgroundColor: gagal ? Colors.red : Colors.green,
    ));
  }

  String _formatTanggal(String tanggal) {
    final waktu = DateTime.tryParse(tanggal)?.toLocal();
    if (waktu == null) return tanggal;
    String dua(int angka) => angka.toString().padLeft(2, '0');
    return '${dua(waktu.day)}/${dua(waktu.month)}/${waktu.year}, ${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  Future<void> _ubahPesanan(Pesanan pesanan) async {
    final id = pesanan.id;
    if (id == null || _sibuk) return;
    setState(() => _sibuk = true);
    try {
      final jumlahBaru = await showDialog<int>(
        context: context,
        builder: (_) => _DialogUbahPesanan(jumlahAwal: pesanan.totalItem),
      );
      if (!mounted || jumlahBaru == null) return;
      final jumlahBaris = await DatabaseHelper.instance.ubahPesanan(id, jumlahBaru);
      if (!mounted) return;
      _pesan(jumlahBaris > 0 ? 'Pesanan berhasil diperbarui!' : 'Pesanan tidak ditemukan.', gagal: jumlahBaris == 0);
      await _muatUlang();
    } catch (e) {
      _pesan('Gagal mengubah pesanan: $e', gagal: true);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<bool> _konfirmasiHapus(Pesanan pesanan) async {
    final id = pesanan.id;
    if (id == null || _sibuk) return false;
    setState(() => _sibuk = true);
    bool berhasil = false;
    try {
      final konfirmasi = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Hapus Pesanan'),
          content: Text('Apakah Anda yakin ingin menghapus pesanan #$id?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Hapus')),
          ],
        ),
      );
      if (!mounted || konfirmasi != true) return false;
      final jumlahBaris = await DatabaseHelper.instance.hapusPesanan(id);
      if (!mounted) return false;
      if (jumlahBaris == 0) {
        _pesan('Pesanan sudah tidak ditemukan.', gagal: true);
      }
      // Jika baris sudah tidak ada, daftar juga perlu menghilangkannya.
      berhasil = true;
      return true;
    } catch (e) {
      _pesan('Gagal menghapus pesanan: $e', gagal: true);
      return false;
    } finally {
      // Jika berhasil, onDismissed akan menyelesaikan perubahan daftar.
      if (mounted && !berhasil) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan'), actions: [
        IconButton(tooltip: 'Muat ulang', onPressed: _sibuk ? null : _muatUlang, icon: const Icon(Icons.refresh)),
        const ThemeToggleButton(),
      ]),
      body: FutureBuilder<List<Pesanan>>(
        future: _futurePesanan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.error_outline, size: 64, color: colors.error),
                const SizedBox(height: 16),
                const Text('Gagal memuat riwayat pesanan'),
                const SizedBox(height: 8),
                Text('${snapshot.error}', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _muatUlang, child: const Text('Coba Lagi')),
              ]),
            ));
          }
          final daftarPesanan = (snapshot.data ?? const <Pesanan>[])
              .where((item) => !_idDihapus.contains(item.id)).toList();
          if (daftarPesanan.isEmpty) {
            return Center(child: Padding(padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.receipt_long_outlined, size: 80, color: colors.onSurfaceVariant),
                const SizedBox(height: 16),
                Text('Belum ada riwayat pesanan', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text('Pesanan yang berhasil checkout akan muncul di sini.', textAlign: TextAlign.center),
              ]),
            ));
          }
          return RefreshIndicator(
            onRefresh: () async { if (!_sibuk) await _muatUlang(); },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16), itemCount: daftarPesanan.length,
              itemBuilder: (context, index) {
                final pesanan = daftarPesanan[index];
                final id = pesanan.id!; // ID dari SQLite selalu terisi.
                return Dismissible(
                  key: ValueKey<int>(id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.only(right: 20), alignment: Alignment.centerRight,
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                  ),
                  confirmDismiss: (_) => _konfirmasiHapus(pesanan),
                  onDismissed: (_) {
                    if (!mounted) return;
                    setState(() {
                      _idDihapus.add(id);
                      _sibuk = false;
                    });
                    _pesan('Pesanan dihapus dari daftar.');
                    _muatUlang();
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(backgroundColor: colors.primaryContainer,
                        child: Icon(Icons.receipt_long, color: colors.onPrimaryContainer)),
                      title: Text('Pesanan #$id', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_formatTanggal(pesanan.tanggal), style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
                          const SizedBox(height: 10),
                          Text(pesanan.ringkasanItem),
                          const SizedBox(height: 8),
                          Text('Total Item: ${pesanan.totalItem}'),
                          Text('Total Harga: ${formatRupiah(pesanan.totalHarga.round())}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary)),
                        ],
                      )),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: _sibuk ? null : () => _ubahPesanan(pesanan),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _DialogUbahPesanan extends StatefulWidget {
  final int jumlahAwal;
  const _DialogUbahPesanan({required this.jumlahAwal});

  @override
  State<_DialogUbahPesanan> createState() => _DialogUbahPesananState();
}

class _DialogUbahPesananState extends State<_DialogUbahPesanan> {
  late final TextEditingController _controller;
  int? _jumlah;

  @override
  void initState() {
    super.initState();
    _jumlah = widget.jumlahAwal;
    _controller = TextEditingController(text: '${widget.jumlahAwal}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _jumlah != null && _jumlah! > 0;
    return AlertDialog(
      title: const Text('Ubah Pesanan'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Perubahan hanya berlaku untuk total item, bukan rincian atau harga pesanan.'),
        const SizedBox(height: 12),
        TextField(
          controller: _controller, keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: 'Jumlah Baru', errorText: valid ? null : 'Masukkan jumlah lebih dari 0'),
          onChanged: (value) => setState(() => _jumlah = int.tryParse(value)),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(onPressed: valid ? () => Navigator.pop(context, _jumlah) : null, child: const Text('Simpan')),
      ],
    );
  }
}
