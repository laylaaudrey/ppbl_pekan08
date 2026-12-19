import 'package:flutter_test/flutter_test.dart';
import 'package:aiot_peringatan_dini_sqlite/models/sensor.dart';
import 'package:aiot_peringatan_dini_sqlite/models/pembacaan_sensor.dart';

PembacaanSensor contoh(int id, JenisSensor jenis, double nilai) => PembacaanSensor(
  id: id, jenisSensor: jenis, nilai: nilai, lokasiPos: 'Pos Uji', waktu: '2026-01-01T00:00:00.000Z');

void main() {
  test('Model dapat dikonversi ke dan dari Map', () {
    final data = contoh(1, JenisSensor.ketinggianAir, 125.5);
    final hasil = PembacaanSensor.fromMap(data.toMap());
    expect(hasil.id, 1);
    expect(hasil.nilai, 125.5);
    expect(hasil.jenisSensor, JenisSensor.ketinggianAir);
    expect(hasil.lokasiPos, 'Pos Uji');
    expect(hasil.waktu, data.waktu);
  });
  test('Ambang dan validasi', () {
    expect(JenisSensor.ketinggianAir.status(100), StatusSiaga.waspada);
    expect(JenisSensor.ketinggianAir.status(200), StatusSiaga.siaga);
    expect(bacaNilai('12,5'), 12.5);
    expect(bacaNilai('-1'), isNull);
    expect(bacaNilai('NaN'), isNull);
  });
  test('Status gabungan memakai pembacaan terbaru per jenis', () {
    final data = [contoh(4, JenisSensor.ketinggianAir, 80),
      contoh(3, JenisSensor.curahHujan, 12), contoh(2, JenisSensor.ketinggianAir, 240)];
    expect(statusGabungan(data), StatusSiaga.waspada);
    expect(statusGabungan([]), StatusSiaga.belumAdaData);
    expect(statusGabungan(data.skip(1)), StatusSiaga.siaga);
  });
}
