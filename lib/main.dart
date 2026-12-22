import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_setup_screen.dart';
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
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = _state.isSignedIn;
    _state.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (_state.isSignedIn && !_wasSignedIn) {
      _wasSignedIn = true;
      _navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => _state.profileCompleted
              ? const NShopMainShell()
              : const NShopProfileSetupScreen(),
        ),
        (route) => false,
      );
    } else if (!_state.isSignedIn && _wasSignedIn) {
      _wasSignedIn = false;
    }
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NShopScope(
      state: _state,
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'NShop',
        debugShowCheckedModeBanner: false,
        theme: buildNShopTheme(),
        home: _state.isSignedIn
            ? (_state.profileCompleted
                ? const NShopMainShell()
                : const NShopProfileSetupScreen())
            : const NShopOnboardingScreen(),
      ),
    );
  }
}
