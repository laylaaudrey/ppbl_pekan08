// Aturan ambang DEMO untuk praktikum, bukan standar resmi BPBD.
enum StatusSiaga { belumAdaData, aman, waspada, siaga }

extension StatusLabel on StatusSiaga {
  String get label => switch (this) {
    StatusSiaga.belumAdaData => 'Belum ada data',
    StatusSiaga.aman => 'Aman',
    StatusSiaga.waspada => 'Waspada',
    StatusSiaga.siaga => 'Siaga',
  };
}

enum JenisSensor {
  ketinggianAir('ketinggian_air', 'Ketinggian Air', 'cm', 100, 200),
  pergeseranTanah('pergeseran_tanah', 'Pergeseran Tanah', 'mm', 5, 10),
  curahHujan('curah_hujan', 'Curah Hujan', 'mm/jam', 10, 20);

  final String kode;
  final String label;
  final String satuan;
  final double batasWaspada;
  final double batasSiaga;

  const JenisSensor(this.kode, this.label, this.satuan,
      this.batasWaspada, this.batasSiaga);

  static JenisSensor dariKode(String kode) =>
      values.firstWhere((jenis) => jenis.kode == kode);

  StatusSiaga status(double nilai) {
    if (nilai >= batasSiaga) return StatusSiaga.siaga;
    if (nilai >= batasWaspada) return StatusSiaga.waspada;
    return StatusSiaga.aman;
  }
}

String formatNilai(double nilai) {
  final teks = nilai.toString();
  return teks.replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',');
}

double? bacaNilai(String input) {
  final nilai = double.tryParse(input.trim().replaceAll(',', '.'));
  return nilai != null && nilai.isFinite && nilai >= 0 ? nilai : null;
}

String formatWaktu(String waktu) {
  final t = DateTime.tryParse(waktu)?.toLocal();
  if (t == null) return waktu;
  String dua(int x) => x.toString().padLeft(2, '0');
  return '${dua(t.day)}/${dua(t.month)}/${t.year} '
      '${dua(t.hour)}:${dua(t.minute)}:${dua(t.second)}';
}
