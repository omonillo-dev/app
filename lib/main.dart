import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'screens/auth/welcome_screen.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding/path_screen.dart';
import 'state/session.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';
import 'widgets/fx.dart';
import 'widgets/logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light));
  final session = Session()..restore();
  runApp(CholponApp(session: session));
}

class CholponApp extends StatefulWidget {
  const CholponApp({super.key, required this.session});

  final Session session;

  @override
  State<CholponApp> createState() => _CholponAppState();
}

class _CholponAppState extends State<CholponApp> {
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  late SessionStatus _status;

  @override
  void initState() {
    super.initState();
    // Read eagerly: a lazy initializer would capture the status *after* a change.
    _status = widget.session.status;
    widget.session.addListener(_onSession);
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    super.dispose();
  }

  /// Sign-in, sign-out or an expired token swaps the root screen; drop any
  /// screens pushed on top of the old one (login form, course page…).
  void _onSession() {
    final status = widget.session.status;
    if (status == _status) return;
    _status = status;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: widget.session,
      child: MaterialApp(
        title: 'Cholpon Academy',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigator,
        theme: AppTheme.light(),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOutCubic,
      child: KeyedSubtree(
        key: ValueKey('${session.status}|${session.user?.hasPath}'),
        child: _screen(session),
      ),
    );
  }

  Widget _screen(Session session) {
    switch (session.status) {
      case SessionStatus.loading:
        return const _Splash();
      case SessionStatus.offline:
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 32),
                const CholponLogo(size: 40).animate().fadeIn(duration: 400.ms),
                Expanded(child: ErrorView(message: session.restoreError ?? 'Server bilan aloqa yo‘q.', onRetry: session.restore)),
                TextButton(onPressed: session.logout, child: const Text('Hisobdan chiqish')),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      case SessionStatus.signedOut:
        return const WelcomeScreen();
      case SessionStatus.signedIn:
        return session.user!.hasPath ? const HomeShell() : const PathScreen(onboarding: true);
    }
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      body: AuroraBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CholponMark(size: 84)
                  .animate()
                  .scaleXY(begin: 0.6, end: 1, duration: 700.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms)
                  .then()
                  .shimmer(duration: 1200.ms, color: AppColors.brassBright.withValues(alpha: 0.6)),
              const SizedBox(height: 22),
              const Text(
                'Cholpon',
                style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8),
              ).animate(delay: 250.ms).fadeIn(duration: 500.ms).slideY(begin: 0.3, end: 0),
              const SizedBox(height: 4),
              const Text(
                'ACADEMY',
                style: TextStyle(color: AppColors.brassBright, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 5),
              ).animate(delay: 400.ms).fadeIn(duration: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}
