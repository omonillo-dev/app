import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_theme.dart';
import '../../widgets/fx.dart';
import '../../widgets/logo.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../../widgets/app_icons.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.night,
      body: AuroraBackground(
        stars: 60,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CholponLogo(size: 40, light: true).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 24),
                      const Center(child: _HeroOrbit()),
                      const Spacer(),
                      const SizedBox(height: 20),
                      const _Eyebrow().entrance(1),
                      const SizedBox(height: 16),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Yangi davlatda\n'),
                            const TextSpan(text: 'ishonch bilan', style: TextStyle(color: AppColors.brassBright)),
                            const TextSpan(text: ' so‘zlang.'),
                          ],
                        ),
                        style: theme.textTheme.headlineLarge?.copyWith(color: Colors.white, height: 1.1, fontSize: 34),
                      ).entrance(2),
                      const SizedBox(height: 14),
                      Text(
                        'Yashayotgan davlatingiz tili va kasbingiz so‘zlari — qisqa videodarslarda, telefoningizda.',
                        style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                      ).entrance(3),
                      const SizedBox(height: 22),
                      _Feature(icon: AppIcons.translateDuotone, text: 'Nemis, ingliz, koreys, turk, arab va rus tillari').entrance(4),
                      _Feature(icon: AppIcons.briefcaseDuotone, text: 'Hamshira, quruvchi, oshpaz, haydovchi uchun darslar').entrance(5),
                      _Feature(icon: AppIcons.lockOpenDuotone, text: 'Birinchi darslar bepul, to‘lov Payme orqali').entrance(6),
                      const SizedBox(height: 24),
                      GradientButton(
                        label: 'Bepul boshlash',
                        icon: AppIcons.arrowRightBold,
                        iconAfter: true,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      ).entrance(7),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.2), width: 1.2),
                            backgroundColor: Colors.white.withValues(alpha: 0.04),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
                          child: const Text('Hisobim bor — kirish'),
                        ),
                      ).entrance(8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mark floating in the middle of orbiting language/profession icons.
class _HeroOrbit extends StatefulWidget {
  const _HeroOrbit();

  @override
  State<_HeroOrbit> createState() => _HeroOrbitState();
}

class _HeroOrbitState extends State<_HeroOrbit> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  static final _icons = [
    AppIcons.translateDuotone,
    AppIcons.firstAidDuotone,
    AppIcons.hardHatDuotone,
    AppIcons.cookingPotDuotone,
    AppIcons.steeringWheelDuotone,
    AppIcons.globeHemisphereEastDuotone,
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 230.0;
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * 3.141592653589793;
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final r in [size * 0.5, size * 0.34])
                Container(
                  width: r * 2,
                  height: r * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                  ),
                ),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [AppColors.brass.withValues(alpha: 0.4), Colors.transparent]),
                ),
              ),
              const CholponMark(size: 72),
              for (var i = 0; i < _icons.length; i++)
                Builder(builder: (context) {
                  final outer = i.isEven;
                  final radius = outer ? size * 0.5 - 20 : size * 0.34 - 2;
                  final angle = (outer ? t : -t * 1.3) + i * 3.141592653589793 / 3;
                  return Transform.translate(
                    offset: Offset(radius * _cos(angle), radius * _sin(angle)),
                    child: GlassPanel(
                      radius: 14,
                      opacity: 0.1,
                      padding: const EdgeInsets.all(8),
                      child: Glyph(_icons[i], size: outer ? 20 : 16, color: AppColors.brassBright),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 700.ms).scaleXY(begin: 0.85, end: 1, curve: Curves.easeOutBack, duration: 800.ms);
  }

  static double _cos(double a) => Offset.fromDirection(a).dx;
  static double _sin(double a) => Offset.fromDirection(a).dy;
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 99,
      opacity: 0.08,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Glyph(AppIcons.sparkleFill, size: 14, color: AppColors.brassBright)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .rotate(begin: -0.05, end: 0.05, duration: 900.ms)
              .scaleXY(begin: 0.85, end: 1.1),
          const SizedBox(width: 8),
          Text('Kasbiy til akademiyasi',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.brass.withValues(alpha: 0.25), AppColors.brass.withValues(alpha: 0.06)]),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.brass.withValues(alpha: 0.25)),
            ),
            child: Center(child: Glyph(icon, size: 20, color: AppColors.brassBright)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
