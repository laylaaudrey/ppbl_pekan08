
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models/produk.dart';

import 'cubit/keranjang_cubit.dart';
import 'cubit/theme_cubit.dart';

import 'theme/app_theme.dart';

import 'pages/halaman_produk.dart';
import 'pages/halaman_keranjang.dart';
import 'pages/halaman_riwayat.dart';

import 'widgets/theme_toggle_button.dart';

// INISIALISASI APLIKASI
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi SQLite khusus Flutter Web
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MyApp());
}

// APLIKASI UTAMA
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<KeranjangCubit>(
          create: (_) => KeranjangCubit(),
        ),

        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
        ),
      ],

      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Kantin Kampus',

            debugShowCheckedModeBanner: false,

            // Konfigurasi tema
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,

            home: const HomePage(),
          );
        },
      ),
    );
  }
}

// HALAMAN UTAMA
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Daftar halaman
  final List<Widget> _pages = const [
    HalamanProduk(),
    HalamanKeranjang(),
  ];

  // Judul halaman
  final List<String> _titles = const [
    'Kantin Kampus',
    'Keranjang',
  ];

  // Navigasi halaman
  void _onItemTapped(int index) {
    FocusScope.of(context).unfocus();

    setState(() {
      _selectedIndex = index;
    });
  }

  // Membuka halaman riwayat pesanan
  void _bukaRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HalamanRiwayat(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // APP BAR
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              _selectedIndex == 0
                  ? Icons.restaurant_menu_rounded
                  : Icons.shopping_cart_outlined,
            ),

            const SizedBox(width: 10),

            Flexible(
              child: Text(
                _titles[_selectedIndex],
              ),
            ),
          ],
        ),

        actions: [
          // Tombol riwayat pesanan
          IconButton(
            tooltip: 'Riwayat Pesanan',
            icon: const Icon(
              Icons.history_rounded,
            ),
            onPressed: _bukaRiwayat,
          ),

          // Tombol light mode dan dark mode
          const ThemeToggleButton(),

          const SizedBox(width: 8),
        ],
      ),

      // ISI HALAMAN
      body: SafeArea(
        bottom: false,

        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar:
          BlocBuilder<KeranjangCubit, List<ItemKeranjang>>(
        builder: (context, items) {
          final totalJumlah = context
              .read<KeranjangCubit>()
              .totalJumlah;

          return NavigationBar(
            selectedIndex: _selectedIndex,

            onDestinationSelected: _onItemTapped,

            destinations: [
              // Navigasi produk
              const NavigationDestination(
                icon: Icon(
                  Icons.storefront_outlined,
                ),

                selectedIcon: Icon(
                  Icons.storefront_rounded,
                ),

                label: 'Produk',
              ),

              // Navigasi keranjang
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: totalJumlah > 0,

                  label: Text('$totalJumlah'),

                  child: const Icon(
                    Icons.shopping_cart_outlined,
                  ),
                ),

                selectedIcon: Badge(
                  isLabelVisible: totalJumlah > 0,

                  label: Text('$totalJumlah'),

                  child: const Icon(
                    Icons.shopping_cart_rounded,
                  ),
                ),

                label: 'Keranjang',
              ),
            ],
          );
        },
      ),
    );
  }
}
