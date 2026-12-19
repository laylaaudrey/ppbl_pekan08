import 'package:flutter/material.dart';
import '../models/sensor.dart';
import '../models/pembacaan_sensor.dart';
import 'status_badge.dart';

class SensorCard extends StatelessWidget {
  final JenisSensor jenis;
  final PembacaanSensor? pembacaan;
  const SensorCard({super.key, required this.jenis, this.pembacaan});
  @override
  Widget build(BuildContext context) {
    final data = pembacaan;
    final theme = Theme.of(context);
    final icon = switch (jenis) {
      JenisSensor.ketinggianAir => Icons.water,
      JenisSensor.pergeseranTanah => Icons.landscape,
      JenisSensor.curahHujan => Icons.water_drop,
    };
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [CircleAvatar(child: Icon(icon)), const SizedBox(width: 12),
          Expanded(child: Text(jenis.label, style: theme.textTheme.titleMedium)),
          StatusBadge(status: data?.status ?? StatusSiaga.belumAdaData)]),
        const SizedBox(height: 12),
        Text(data == null ? '— ${jenis.satuan}' : '${formatNilai(data.nilai)} ${jenis.satuan}',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(data == null ? 'Belum ada pembacaan' : 'Pos: ${data.lokasiPos}'),
        if (data != null) Text(formatWaktu(data.waktu), style: theme.textTheme.bodySmall),
      ],
    )));
  }
}