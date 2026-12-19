import 'package:flutter/material.dart';
import '../models/sensor.dart';

class StatusBadge extends StatelessWidget {
  final StatusSiaga status;
  const StatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      StatusSiaga.belumAdaData => (const Color(0xFFE2E8F0), const Color(0xFF334155)),
      StatusSiaga.aman => (const Color(0xFFDCFCE7), const Color(0xFF166534)),
      StatusSiaga.waspada => (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
      StatusSiaga.siaga => (const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
    };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status.label, style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 12)));
  }
}
