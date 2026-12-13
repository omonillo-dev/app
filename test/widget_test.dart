import 'package:cholpon/models/models.dart';
import 'package:cholpon/screens/auth/welcome_screen.dart';
import 'package:cholpon/theme/app_theme.dart';
import 'package:cholpon/utils/format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a course with lessons from the API', () {
    final course = Course.fromJson({
      'id': 3,
      'slug': 'oshxonada-turk-tili',
      'title': 'Oshxonada turk tili',
      'price': '35.00',
      'currency': 'USD',
      'level': {'value': 'boshlangich', 'label': 'Boshlang‘ich'},
      'lessons_count': 2,
      'completed_lessons_count': 1,
      'progress': 0.5,
      'is_enrolled': true,
      'country': {'id': 5, 'name': 'Turkiya', 'code': 'TR'},
      'lessons': [
        {'id': 1, 'title': 'Salom', 'is_preview': true, 'is_locked': false, 'is_completed': true, 'playback': {'type': 'iframe', 'src': 'https://x'}},
        {'id': 2, 'title': 'Menyu', 'is_preview': false, 'is_locked': true, 'is_completed': false, 'playback': null},
      ],
    });

    expect(course.lessons, hasLength(2));
    expect(course.lessons.last.playback, isNull);
    expect(formatMoney(course.price, course.currency), r'$35');
  });

  test('formats money, sums and minutes', () {
    expect(formatMoney('1250.50', 'EUR'), '€1250.50');
    expect(formatSum(437500), '437 500 so‘m');
    expect(formatMinutes(75), '1 soat 15 daq');
  });

  testWidgets('welcome screen offers sign up and sign in', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const WelcomeScreen()));
    // Let the staggered entrance animations finish.
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Bepul boshlash'), findsOneWidget);
    expect(find.text('Hisobim bor — kirish'), findsOneWidget);
  });
}
