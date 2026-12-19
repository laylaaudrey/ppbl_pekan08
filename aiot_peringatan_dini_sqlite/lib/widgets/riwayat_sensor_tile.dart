import 'package:flutter/material.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor.dart';
import 'status_badge.dart';

class RiwayatSensorTile extends StatelessWidget {
  final PembacaanSensor data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const RiwayatSensorTile({super.key, required this.data, required this.onEdit, required this.onDelete});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: const CircleAvatar(child: Icon(Icons.sensors)),
      title: Text('#${data.id} • ${data.jenisSensor.label}', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        Text('${formatNilai(data.nilai)} ${data.jenisSensor.satuan}'),
        Text(data.lokasiPos), Text(formatWaktu(data.waktu)),
        const SizedBox(height: 6), StatusBadge(status: data.status),
      ]),
      onTap: onEdit,
      trailing: PopupMenuButton<String>(tooltip: 'Tindakan pembacaan',
        onSelected: (value) { if (value == 'edit') { onEdit(); } else { onDelete(); } },
        itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Koreksi nilai')),
          PopupMenuItem(value: 'hapus', child: Text('Hapus pembacaan'))]),
    ),
  );
}