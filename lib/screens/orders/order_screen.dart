import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../courses/course_detail_screen.dart';
import '../../widgets/app_icons.dart';

/// One order: amount, status and the Payme checkout. The status is re-read
/// when the student comes back to the app from the Payme page.
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with WidgetsBindingObserver {
  Order? _order;
  String? _error;
  bool _paying = false;
  bool _checking = false;
  bool _awaitingPayment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awaitingPayment) _load();
  }

  Future<void> _load() async {
    final session = SessionScope.of(context, listen: false);
    setState(() => _checking = true);
    try {
      final json = await session.api.get('/orders/${widget.orderId}') as Json;
      final order = Order.fromJson(json['data'] as Json);
      final becamePaid = order.isPaid && !(_order?.isPaid ?? false) && _order != null;
      if (!mounted) return;
      setState(() {
        _order = order;
        _error = null;
      });
      if (order.isPaid) _awaitingPayment = false;
      if (becamePaid) session.touchData();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (_order == null) {
        setState(() => _error = error.message);
      } else {
        showMessage(context, error.message);
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _pay() async {
    final session = SessionScope.of(context, listen: false);
    setState(() => _paying = true);
    try {
      final json = await session.api.post('/orders/${widget.orderId}/checkout') as Json;
      final data = json['data'] as Json;
      setState(() => _order = Order.fromJson(data['order'] as Json));
      final opened = await launchUrl(Uri.parse('${data['checkout_url']}'), mode: LaunchMode.externalApplication);
      if (!mounted) return;
      if (opened) {
        setState(() => _awaitingPayment = true);
      } else {
        showMessage(context, 'Payme sahifasini ochib bo‘lmadi.');
      }
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtma')),
      body: order == null
          ? (_error == null ? const LoadingView() : ErrorView(message: _error!, onRetry: _load))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _Summary(order: order).entrance(0),
                  const SizedBox(height: 20),
                  (order.isPaid ? _Paid(order: order) : order.canPay ? _payBlock(order) : _Cancelled()).entrance(1),
                ],
              ),
            ),
    );
  }

  Widget _payBlock(Order order) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_awaitingPayment)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.brassSoft, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Glyph(AppIcons.hourglassMediumDuotone, color: AppColors.brassText),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'To‘lovni Payme’da yakunlang. Ilovaga qaytganingizda holat avtomatik yangilanadi.',
                    style: TextStyle(color: AppColors.brassText, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        GradientButton(
          label: _awaitingPayment ? 'Payme sahifasini qayta ochish' : 'Payme orqali to‘lash',
          icon: AppIcons.creditCardBold,
          gradient: const LinearGradient(colors: [Color(0xFF2ED3C9), AppColors.payme], begin: Alignment.topLeft, end: Alignment.bottomRight),
          foreground: Colors.white,
          busy: _paying,
          onPressed: _pay,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _checking ? null : _load,
          icon: Glyph(AppIcons.arrowClockwiseBold, size: 18),
          label: const Text('To‘lov holatini tekshirish'),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Glyph(AppIcons.shieldCheckFill, size: 16, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Uzcard yoki Humo karta bilan Payme’ning xavfsiz sahifasida to‘laysiz. To‘lov tasdiqlangach kurs darhol ochiladi.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(26), boxShadow: AppShadows.soft),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: AppIcons.receiptDuotone, gradient: AppGradients.night, color: AppColors.navy, size: 48),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text(order.courseTitle, style: theme.textTheme.titleMedium)),
                const SizedBox(width: 10),
                OrderStatusPill(order: order),
              ],
            ),
            const SizedBox(height: 16),
            _Line(label: 'Chek', value: order.reference, mono: true),
            if (order.createdAt != null) _Line(label: 'Sana', value: formatDateTime(order.createdAt!)),
            if (order.paidAt != null) _Line(label: 'To‘langan', value: formatDateTime(order.paidAt!)),
            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: _DashedLine()),
            Row(
              children: [
                const Text('Kurs narxi', style: TextStyle(color: AppColors.mist)),
                const Spacer(),
                Text(formatMoney(order.amount, order.currency), style: theme.textTheme.headlineSmall),
              ],
            ),
            if (order.paymeAmountSum != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text('Payme orqali', style: TextStyle(color: AppColors.mist)),
                  const Spacer(),
                  Text(formatSum(order.paymeAmountSum!), style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: AppColors.mist))),
          Expanded(
            child: SelectableText(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w600, fontFamily: mono ? 'monospace' : null, fontSize: mono ? 12.5 : null),
            ),
          ),
        ],
      ),
    );
  }
}

class _Paid extends StatelessWidget {
  const _Paid({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(26)),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.success, boxShadow: AppShadows.glow(AppColors.success, alpha: 0.45)),
            child: Glyph(AppIcons.checkBold, color: Colors.white, size: 38),
          ).animate().scaleXY(begin: 0, end: 1, curve: Curves.elasticOut, duration: 900.ms),
          const SizedBox(height: 14),
          Text('To‘lov qabul qilindi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('Kurs sizda ochiq. Darslarni boshlashingiz mumkin.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.mist)),
          if (order.courseSlug != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Kursga o‘tish',
                icon: AppIcons.arrowRightBold,
                iconAfter: true,
                gradient: AppGradients.success,
                foreground: Colors.white,
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => CourseDetailScreen(slug: order.courseSlug!)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Cancelled extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EmptyView(
      icon: AppIcons.xCircleDuotone,
      title: 'Buyurtma bekor qilingan',
      message: 'Kursni qayta olish uchun kurs sahifasiga o‘ting.',
    );
  }
}

class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    if (order.isPaid) {
      return Pill(label: order.statusLabel, icon: AppIcons.checkCircleFill, background: AppColors.success.withValues(alpha: 0.1), foreground: AppColors.success);
    }
    if (order.isPending) {
      return Pill(label: order.statusLabel, icon: AppIcons.hourglassMediumFill, background: AppColors.brassSoft, foreground: AppColors.brassText);
    }
    return Pill(label: order.statusLabel, icon: AppIcons.xCircleFill, background: AppColors.danger.withValues(alpha: 0.08), foreground: AppColors.danger);
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final count = (c.maxWidth / 10).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) => Container(width: 5, height: 1.5, color: AppColors.line)),
        );
      },
    );
  }
}
