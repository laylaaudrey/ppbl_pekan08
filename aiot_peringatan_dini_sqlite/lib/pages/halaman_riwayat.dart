import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../database/database_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor.dart';
import '../widgets/riwayat_sensor_tile.dart';
import '../widgets/status_badge.dart';
import '../widgets/theme_toggle_button.dart';

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});
  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  final _db = DatabaseHelper.instance;
  late Future<List<PembacaanSensor>> _future;
  final Set<int> _dihapus = {};
  bool _memproses = false;

  @override
  void initState() {
    super.initState();
    _future = _db.ambilSemuaPembacaan();
  }

  Future<void> _muatUlang() async {
    if (!mounted) return;
    final future = _db.ambilSemuaPembacaan();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      /* Ditangani FutureBuilder. */
    }
  }

  void _pesan(String pesan) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(pesan)));
  }

  // Setelah perubahan, perbarui daftar SQLite dan monitoring.
  Future<void> _sinkronkan() async {
    if (!mounted) return;
    final cubit = context.read<SensorCubit>();
    await Future.wait([_muatUlang(), cubit.muatUlang()]);
  }

  Future<void> _ubah(PembacaanSensor data) async {
    if (_memproses || data.id == null) return;
    setState(() => _memproses = true);
    try {
      final nilai = await showDialog<double>(
        context: context,
        builder: (_) => _DialogKoreksi(data: data),
      );
      if (!mounted || nilai == null) return;
      final jumlah = await _db.ubahPembacaan(data.id!, nilai);
      if (!mounted) return;
      _pesan(
        jumlah == 1
            ? 'Nilai pembacaan berhasil dikoreksi.'
            : 'Pembacaan tidak ditemukan.',
      );
      await _sinkronkan();
    } catch (e) {
      _pesan('Gagal mengoreksi: $e');
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  // Return true hanya jika penghapusan database berhasil.
  // Saat swipe, kunci operasi sampai onDismissed selesai.
  Future<bool> _konfirmasiHapus(PembacaanSensor data) async {
    if (_memproses || data.id == null) return false;
    setState(() => _memproses = true);
    var berhasil = false;
    try {
      final setuju = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Hapus Pembacaan'),
          content: Text(
            'Hapus pembacaan #${data.id} (${data.jenisSensor.label})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      );
      if (!mounted || setuju != true) return false;
      final jumlah = await _db.hapusPembacaan(data.id!);
      if (!mounted) return false;
      if (jumlah != 1) {
        _pesan('Pembacaan tidak ditemukan.');
        return false;
      }
      berhasil = true;
      return true;
    } catch (e) {
      _pesan('Gagal menghapus: $e');
      return false;
    } finally {
      if (mounted && !berhasil) setState(() => _memproses = false);
    }
  }

  void _setelahHapus(int id) {
    if (!mounted) return;
    // Hilangkan item secara sinkron agar Dismissible tidak tersisa di tree.
    setState(() {
      _dihapus.add(id);
      _memproses = false;
    });
    _pesan('Pembacaan berhasil dihapus.');
    unawaited(_sinkronkan());
  }

  Future<void> _hapusDariMenu(PembacaanSensor data) async {
    if (await _konfirmasiHapus(data)) _setelahHapus(data.id!);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PembacaanSensor>>(
      future: _future,
      builder: (context, snapshot) {
        final data = (snapshot.data ?? const <PembacaanSensor>[])
            .where((item) => !_dihapus.contains(item.id))
            .toList();
        final memuat = snapshot.connectionState == ConnectionState.waiting;
        // Status dihitung dari hasil query SQLite, bukan SensorCubit.
        final status = statusGabungan(data);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Sensor'),
            actions: [
              if (!memuat && !snapshot.hasError)
                Center(child: StatusBadge(status: status)),
              if (memuat)
                const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Muat ulang riwayat',
                onPressed: _memproses || memuat ? null : _muatUlang,
                icon: const Icon(Icons.refresh),
              ),
              const ThemeToggleButton(),
            ],
          ),
          body: SafeArea(child: _isi(snapshot, data, memuat)),
        );
      },
    );
  }

  Widget _isi(
    AsyncSnapshot<List<PembacaanSensor>> snapshot,
    List<PembacaanSensor> data,
    bool memuat,
  ) {
    if (memuat) return const Center(child: CircularProgressIndicator());
    if (snapshot.hasError)
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const Text('Gagal memuat riwayat sensor'),
              Text('${snapshot.error}', textAlign: TextAlign.center),
              ElevatedButton(
                onPressed: _muatUlang,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    if (data.isEmpty)
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 64),
            SizedBox(height: 12),
            Text('Belum ada pembacaan sensor'),
            Text('Tambahkan data dari halaman monitoring.'),
          ],
        ),
      );
    final terbaru = terbaruPerJenis(data);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data.length} pembacaan tersimpan • terbaru dahulu',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final jenis in JenisSensor.values)
                        Chip(
                          label: Text(
                            '${jenis.label}: ${terbaru[jenis]?.status.label ?? '—'}',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ketuk untuk koreksi • geser ke kiri untuk hapus.',
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (!_memproses) await _muatUlang();
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return Dismissible(
                      key: ValueKey<int>(item.id!),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade700,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (_) => _konfirmasiHapus(item),
                      onDismissed: (_) => _setelahHapus(item.id!),
                      child: RiwayatSensorTile(
                        data: item,
                        onEdit: () => _ubah(item),
                        onDelete: () => _hapusDariMenu(item),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogKoreksi extends StatefulWidget {
  final PembacaanSensor data;
  const _DialogKoreksi({required this.data});
  @override
  State<_DialogKoreksi> createState() => _DialogKoreksiState();
}

class _DialogKoreksiState extends State<_DialogKoreksi> {
  late final TextEditingController _controller;
  final _form = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.data.nilai.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Koreksi Nilai Sensor'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Nilai baru',
          suffixText: widget.data.jenisSensor.satuan,
        ),
        validator: (value) => bacaNilai(value ?? '') == null
            ? 'Masukkan angka valid >= 0.'
            : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      ElevatedButton(
        onPressed: () {
          if (_form.currentState!.validate())
            Navigator.pop(context, bacaNilai(_controller.text)!);
        },
        child: const Text('Simpan'),
      ),
    ],
  );
}
