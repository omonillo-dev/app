import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../home_shell.dart';
import '../mentor/mentor_screen.dart';
import '../onboarding/path_screen.dart';
import '../orders/orders_screen.dart';
import '../../widgets/app_icons.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final session = SessionScope.of(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hisobdan chiqasizmi?'),
        content: const Text('Qayta kirish uchun email va parolingiz kerak bo‘ladi.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Bekor qilish')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Chiqish'),
          ),
        ],
      ),
    );
    if (confirmed == true) await session.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionScope.of(context).user;
    if (user == null) return const SizedBox.shrink();

    void push(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    String show(String? value) => value == null || value.isEmpty ? '—' : value;

    var i = 0;
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 10, 16, MediaQuery.paddingOf(context).bottom + kTabBarHeight + 24),
      children: [
        const ScreenTitle(title: 'Profil').entrance(i++),
        const SizedBox(height: 16),
        // The account card, like the Apple Account row at the top of Settings.
        InsetGroup(
          children: [
            GroupRow(
              onTap: () => push(const PathScreen()),
              leading: _Avatar(initials: user.initials),
              title: user.name,
              subtitle: user.email,
            ),
          ],
        ).entrance(i++),
        const SizedBox(height: 28),
        InsetGroup(
          header: 'O‘quv yo‘nalishi',
          dividerIndent: 58,
          children: [
            GroupRow(
              leading: AppIconTile(icon: AppIcons.translateDuotone, color: AppColors.indigoAccent),
              title: 'Til',
              value: show(user.language?.name),
            ),
            GroupRow(
              leading: AppIconTile(icon: AppIcons.globeHemisphereEastDuotone, color: AppColors.success),
              title: 'Davlat',
              value: show(user.country?.name),
            ),
            GroupRow(
              leading: AppIconTile(icon: AppIcons.briefcaseDuotone, color: const Color(0xFFA2845E)),
              title: 'Kasb',
              value: show(user.profession?.name),
            ),
            GroupRow(
              title: 'Yo‘nalishni o‘zgartirish',
              titleColor: AppColors.accent,
              onTap: () => push(const PathScreen()),
              chevron: false,
            ),
          ],
        ).entrance(i++),
        const SizedBox(height: 28),
        InsetGroup(
          children: [
            GroupRow(
              leading: AppIconTile(icon: AppIcons.receiptDuotone, color: AppColors.warning),
              title: 'Buyurtmalarim',
              onTap: () => push(const OrdersScreen()),
            ),
            GroupRow(
              leading: AppIconTile(icon: AppIcons.chalkboardTeacherDuotone, color: AppColors.accent),
              title: 'Mentorga savol',
              onTap: () => push(const MentorScreen()),
            ),
            GroupRow(
              leading: AppIconTile(icon: AppIcons.globeDuotone, color: const Color(0xFF30B0C7)),
              title: 'Saytni ochish',
              value: AppConfig.baseUrl.replaceFirst(RegExp(r'^https?://'), ''),
              trailing: Glyph(AppIcons.arrowUpRightBold, size: 14, color: AppColors.textFaint),
              onTap: () => launchUrl(Uri.parse(AppConfig.baseUrl), mode: LaunchMode.externalApplication),
            ),
          ],
        ).entrance(i++),
        const SizedBox(height: 28),
        InsetGroup(
          children: [
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => _logout(context),
                highlightColor: const Color(0xFFE5E5EA),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Center(
                    child: Text('Hisobdan chiqish', style: TextStyle(color: AppColors.danger, fontSize: 16.5, letterSpacing: -0.3)),
                  ),
                ),
              ),
            ),
          ],
        ).entrance(i++),
        const SizedBox(height: 22),
        Text(
          'Cholpon Academy · v${AppConfig.appVersion}${kDebugMode ? ' · debug' : ''}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFFA5A5AD), Color(0xFF85858C)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: Text(initials, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
    );
  }
}
