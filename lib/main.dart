import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/supabase_service.dart';
import 'state/nshop_state.dart';
import 'theme/nshop_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NShopSupabaseService.initialize()
        .timeout(const Duration(seconds: 3));
  } catch (_) {}
  runApp(const NShopApp());
}

class NShopApp extends StatefulWidget {
  const NShopApp({super.key});

  @override
  State<NShopApp> createState() => _NShopAppState();
}

class _NShopAppState extends State<NShopApp> {
  final NShopState _state = NShopState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NShopScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            title: 'NShop',
            debugShowCheckedModeBanner: false,
            theme: buildNShopTheme(),
            home: _state.isSignedIn
                ? const NShopMainShell()
                : const NShopOnboardingScreen(),
          );
        },
      ),
    );
  }
}
