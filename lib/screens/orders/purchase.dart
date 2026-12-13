import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../widgets/common.dart';
import 'order_screen.dart';

/// Creates (or reuses) the order for [course] and opens its payment screen.
Future<void> purchaseCourse(BuildContext context, Course course) async {
  final session = SessionScope.of(context, listen: false);
  final navigator = Navigator.of(context);

  try {
    final json = await session.api.post('/courses/${course.slug}/orders') as Json;
    final order = Order.fromJson(json['data'] as Json);

    if (order.isPaid) {
      session.touchData();
      if (context.mounted) showMessage(context, 'Bu kurs allaqachon sizda ochiq.');
      return;
    }

    await navigator.push(MaterialPageRoute(builder: (_) => OrderScreen(orderId: order.id)));
  } on ApiException catch (error) {
    if (context.mounted) showMessage(context, error.message);
  }
}
