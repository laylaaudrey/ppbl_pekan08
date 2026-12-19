import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'cubit/sensor_cubit.dart';
import 'cubit/theme_cubit.dart';
import 'pages/halaman_monitoring.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Android/iOS memakai sqflite bawaan; Chrome memakai WebAssembly.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(providers: [
    BlocProvider(create: (_) => SensorCubit()..muatUlang()),
    BlocProvider(create: (_) => ThemeCubit()),
  ], child: BlocBuilder<ThemeCubit, ThemeMode>(builder: (context, mode) => MaterialApp(
    title: 'AIoT Peringatan Dini', debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme, darkTheme: AppTheme.darkTheme, themeMode: mode,
    home: const HalamanMonitoring(),
  )));
}

