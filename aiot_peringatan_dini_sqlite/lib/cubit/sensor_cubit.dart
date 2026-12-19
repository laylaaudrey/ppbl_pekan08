import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/database_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor.dart';

class SensorState {
  final Map<JenisSensor, PembacaanSensor> terbaru;
  final bool simulasiAktif;
  final bool menyimpan;
  final String? error;

  const SensorState({this.terbaru = const {}, this.simulasiAktif = false,
    this.menyimpan = false, this.error});
}

class SensorCubit extends Cubit<SensorState> {
  SensorCubit() : super(const SensorState());
  final _db = DatabaseHelper.instance;
  final _random = Random();
  Timer? _timer;
  bool _menyimpan = false;
  int _versiBaca = 0;

  void _emit({Map<JenisSensor, PembacaanSensor>? terbaru, String? error}) {
    if (isClosed) return;
    emit(SensorState(terbaru: terbaru ?? state.terbaru,
      simulasiAktif: _timer?.isActive ?? false, menyimpan: _menyimpan,
      error: error));
  }

  // Memulihkan tampilan monitoring dari database, termasuk saat startup.
  Future<void> muatUlang() async {
    final versi = ++_versiBaca;
    try {
      final data = await _db.ambilSemuaPembacaan();
      if (!isClosed && versi == _versiBaca) {
        _emit(terbaru: Map.unmodifiable(terbaruPerJenis(data)));
      }
    } catch (e) {
      if (!isClosed && versi == _versiBaca) _emit(error: 'Gagal membaca data: $e');
    }
  }

  // Jalur yang sama untuk input manual dan pembacaan simulasi.
  Future<bool> tambah(JenisSensor jenis, double nilai, String lokasi) async {
    if (_menyimpan || isClosed) return false;
    _menyimpan = true;
    _emit();
    String? error;
    try {
      final sensor = PembacaanSensor(jenisSensor: jenis, nilai: nilai,
        lokasiPos: lokasi.trim(), waktu: DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true).toIso8601String());
      await _db.tambahPembacaan(sensor);
      await muatUlang();
      error = state.error;
      return true;
    } catch (e) {
      error = 'Gagal menyimpan pembacaan: $e';
      return false;
    } finally {
      _menyimpan = false;
      _emit(error: error);
    }
  }

  void mulaiSimulasi() {
    if (_timer?.isActive == true || isClosed) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_menyimpan || isClosed) return;
      final jenis = JenisSensor.values[_random.nextInt(JenisSensor.values.length)];
      final batas = jenis.batasSiaga * 1.3;
      final nilai = (_random.nextDouble() * batas * 10).round() / 10;
      final lokasi = switch (jenis) {
        JenisSensor.ketinggianAir => 'Pos Sungai Palu',
        JenisSensor.pergeseranTanah => 'Pos Lereng',
        JenisSensor.curahHujan => 'Pos Cuaca',
      };
      unawaited(tambah(jenis, nilai, lokasi));
    });
    _emit();
  }

  void hentikanSimulasi() {
    _timer?.cancel();
    _timer = null;
    _emit();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}