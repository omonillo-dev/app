import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import 'order_screen.dart';
import '../../widgets/app_icons.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = SessionScope.of(context, listen: false).api;

    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtmalarim')),
      body: AsyncLoader<List<Order>>(
        load: () async => ((await api.get('/orders') as Json)['data'] as List).cast<Json>().map(Order.fromJson).toList(),
        builder: (context, orders, reload) => RefreshIndicator(
          onRefresh: reload,
          child: orders.isEmpty
              ? ListView(
                  children: [
                    EmptyView(
                      icon: AppIcons.receiptDuotone,
                      title: 'Buyurtmalar yo‘q',
                      message: 'Kurs sotib olganingizda cheklar shu yerda saqlanadi.',
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: orders.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Pressable(
                      scale: 0.98,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderScreen(orderId: order.id))),
                      child: Container(
                        decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(22), boxShadow: AppShadows.soft),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconBadge(
                                    icon: AppIcons.receiptDuotone,
                                    color: order.isPaid ? AppColors.success : order.isPending ? AppColors.brassDeep : AppColors.danger,
                                    size: 42,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      order.courseTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OrderStatusPill(order: order),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Glyph(AppIcons.calendarBlankDuotone, size: 15, color: AppColors.haze),
                                  const SizedBox(width: 5),
                                  Text(
                                    order.createdAt == null ? order.reference : formatDate(order.createdAt!),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatMoney(order.amount, order.currency),
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 16),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).entrance(index.clamp(0, 8));
                  },
                ),
        ),
      ),
    );
  }
}
