// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/price_repository.dart';
import 'domain/models.dart';
import 'ui/pages/pdp_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const FlashDropApp());
}

class FlashDropApp extends StatelessWidget {
  const FlashDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => PriceRepository(),
      child: MaterialApp(
        title: 'Meridian — Flash Drop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0A0A08),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFC9A84C),
            surface: Color(0xFF1C1C12),
          ),
          // Override default divider color
          dividerColor: const Color(0x2EC9A84C),
        ),
        home: PdpPage(product: ProductRepository.submarinerNocturne),
      ),
    );
  }
}
