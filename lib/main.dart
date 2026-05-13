import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'dependency_injection/injection.dart';
import 'presentation/bloc/scanner_bloc.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  setupLocator();
  runApp(const ScanVaultApp());
}

class ScanVaultApp extends StatelessWidget {
  const ScanVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => locator<ScannerBloc>(),
      child: MaterialApp(
        title: 'ScanVault',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
