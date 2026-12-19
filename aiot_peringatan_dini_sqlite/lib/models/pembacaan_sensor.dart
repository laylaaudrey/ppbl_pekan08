import 'sensor.dart';

class PembacaanSensor {
  final int? id;
  final JenisSensor jenisSensor;
  final double nilai;
  final String lokasiPos;
  final String waktu;

  const PembacaanSensor({this.id, required this.jenisSensor,
    required this.nilai, required this.lokasiPos, required this.waktu});

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'jenis_sensor': jenisSensor.kode,
    'nilai': nilai,
    'lokasi_pos': lokasiPos,
    'waktu': waktu,
  };

  factory PembacaanSensor.fromMap(Map<String, dynamic> map) => PembacaanSensor(
    id: map['id'] as int?,
    jenisSensor: JenisSensor.dariKode(map['jenis_sensor'] as String),
    nilai: (map['nilai'] as num).toDouble(),
    lokasiPos: map['lokasi_pos'] as String,
    waktu: map['waktu'] as String,
  );

  StatusSiaga get status => jenisSensor.status(nilai);
}

// Input berasal dari query SQLite yang diurutkan terbaru dahulu.
Map<JenisSensor, PembacaanSensor> terbaruPerJenis(
    Iterable<PembacaanSensor> data) {
  final hasil = <JenisSensor, PembacaanSensor>{};
  for (final item in data) {
    hasil.putIfAbsent(item.jenisSensor, () => item);
  }
  return hasil;
}

StatusSiaga statusGabungan(Iterable<PembacaanSensor> data) {
  var status = StatusSiaga.belumAdaData;
  for (final item in terbaruPerJenis(data).values) {
    if (item.status.index > status.index) status = item.status;
  }
  return status;
}