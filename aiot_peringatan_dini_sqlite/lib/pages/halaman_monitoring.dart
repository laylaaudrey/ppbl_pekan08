import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/sensor_cubit.dart';
import '../models/sensor.dart';
import '../widgets/primary_button.dart';
import '../widgets/sensor_card.dart';
import '../widgets/theme_toggle_button.dart';
import 'halaman_riwayat.dart';

class HalamanMonitoring extends StatefulWidget {
  const HalamanMonitoring({super.key});
  @override
  State<HalamanMonitoring> createState() => _HalamanMonitoringState();
}

class _HalamanMonitoringState extends State<HalamanMonitoring> {
  final _form = GlobalKey<FormState>();
  final _nilai = TextEditingController();
  final _lokasi = TextEditingController();
  JenisSensor _jenis = JenisSensor.ketinggianAir;

  @override
  void dispose() {
    _nilai.dispose();
    _lokasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<SensorCubit>();
    if (cubit.state.menyimpan) return;
    FocusScope.of(context).unfocus();
    final sukses = await cubit.tambah(_jenis, bacaNilai(_nilai.text)!, _lokasi.text);
    if (!mounted) return;
    if (sukses) {
      _nilai.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembacaan tersimpan di SQLite.')));
    }
  }

  Future<void> _bukaRiwayat() async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HalamanRiwayat()));
    if (mounted) await context.read<SensorCubit>().muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AIoT Peringatan Dini'), actions: [
        IconButton(tooltip: 'Riwayat Sensor', icon: const Icon(Icons.history), onPressed: _bukaRiwayat),
        const ThemeToggleButton(),
      ]),
      body: BlocBuilder<SensorCubit, SensorState>(builder: (context, state) {
        final cubit = context.read<SensorCubit>();
        return SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('Pos Pemantauan Bencana', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Purwarupa praktikum BPBD • data lokal SQLite'),
            const SizedBox(height: 16),
            Card(child: SwitchListTile(secondary: const Icon(Icons.sensors),
              title: const Text('Simulasi sensor otomatis'),
              subtitle: Text(state.simulasiAktif ? 'Aktif • setiap 5 detik' : 'Nonaktif • input manual tersedia'),
              value: state.simulasiAktif,
              onChanged: (aktif) { if (aktif) { cubit.mulaiSimulasi(); } else { cubit.hentikanSimulasi(); } })),
            if (state.menyimpan) const LinearProgressIndicator(),
            if (state.error != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(state.error!, style: TextStyle(color: theme.colorScheme.error))),
            const SizedBox(height: 16),
            Text('Pembacaan terbaru per jenis', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final jenis in JenisSensor.values) SensorCard(jenis: jenis, pembacaan: state.terbaru[jenis]),
            const SizedBox(height: 20),
            Text('Input Pembacaan Manual', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Form(key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                DropdownButtonFormField<JenisSensor>(initialValue: _jenis, isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Jenis sensor', prefixIcon: Icon(Icons.sensors)),
                  items: JenisSensor.values.map((j) => DropdownMenuItem(value: j, child: Text(j.label))).toList(),
                  onChanged: state.menyimpan ? null : (j) { if (j != null) setState(() => _jenis = j); }),
                const SizedBox(height: 12),
                TextFormField(controller: _nilai, enabled: !state.menyimpan,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Nilai sensor', suffixText: _jenis.satuan, prefixIcon: const Icon(Icons.speed)),
                  validator: (value) => bacaNilai(value ?? '') == null ? 'Masukkan angka valid >= 0.' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _lokasi, enabled: !state.menyimpan,
                  decoration: const InputDecoration(labelText: 'Lokasi pos', hintText: 'Contoh: Pos Sungai Palu', prefixIcon: Icon(Icons.location_on_outlined)),
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Lokasi wajib diisi.' : null),
                const SizedBox(height: 16),
                PrimaryButton(label: state.menyimpan ? 'Menyimpan...' : 'Simpan Pembacaan', icon: Icons.save_outlined,
                  onPressed: state.menyimpan ? null : _simpan),
              ])))),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: _bukaRiwayat, icon: const Icon(Icons.history), label: const Text('Buka Riwayat Sensor')),
            const SizedBox(height: 12),
            Text('Ambang status hanya contoh praktikum, bukan dasar keputusan evakuasi nyata.', style: theme.textTheme.bodySmall),
          ]),
        )));
      }),
    );
  }
}