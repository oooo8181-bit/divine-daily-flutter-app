import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/god_home.dart';
import 'screens/god_select.dart';
import 'services/god_repository.dart';
import 'services/local_store.dart';
import 'services/notifications.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadEnv();
  runApp(const DivineDailyApp());
  unawaited(_initializeServices());
}

Future<void> _loadEnv() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The app has offline fallbacks and can run before API keys are added.
  }
}

Future<void> _initializeServices() async {
  try {
    await NotificationService().initialize();
  } catch (_) {
    // Never block the app shell because a device/plugin rejects notification setup.
  }
}

class DivineDailyApp extends StatelessWidget {
  const DivineDailyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Divine Daily',
      debugShowCheckedModeBanner: false,
      theme: DivineTheme.theme(),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _openNext();
  }

  Future<void> _openNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final selectedId = await LocalStore().getSelectedGodId();
    if (!mounted) return;
    if (selectedId == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const GodSelectScreen()),
      );
      return;
    }

    final god = await GodRepository().loadGod(selectedId);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => GodHomeScreen(god: god)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [DivineTheme.blue, DivineTheme.deepBlue],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    color: DivineTheme.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: DivineTheme.gold, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Text('ॐ', style: TextStyle(fontSize: 58)),
                ),
                const SizedBox(height: 22),
                const Text(
                  'DIVINE DAILY',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: DivineTheme.gold,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Daily blessings, stories, prayers',
                  style: TextStyle(color: DivineTheme.ivory, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
