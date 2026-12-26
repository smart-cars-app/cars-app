import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/order_model.dart';
import '../../orders/providers/orders_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final allOrders = ref.watch(ordersProvider);
    final bookingOrders = allOrders
        .where((o) => o.type == OrderType.booking)
        .toList(growable: false);
    final financingOrders = allOrders
        .where((o) => o.type == OrderType.financing)
        .toList(growable: false);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.scaffold,
        appBar: AppBar(
          title: const Text('طلباتي'),
          bottom: TabBar(
            labelColor: colors.primary,
            unselectedLabelColor: colors.textSecondary,
            indicatorColor: colors.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'حجوزات السيارات (${bookingOrders.length})'),
              Tab(text: 'طلبات التمويل (${financingOrders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrdersListView(
              orders: bookingOrders,
              emptyTitle: 'لا توجد حجوزات سيارات حالياً',
              emptySubtitle:
                  'يمكنك حجز أي سيارة من صفحة التفاصيل ومتابعة حالة حجزك هنا.',
              emptyIcon: Icons.directions_car_outlined,
            ),
            _OrdersListView(
              orders: financingOrders,
              emptyTitle: 'لا توجد طلبات تمويل حالياً',
              emptySubtitle:
                  'استخدم حاسبة التمويل لحساب قسطك وتقديم طلبك عبر البنوك المعتمدة.',
              emptyIcon: Icons.account_balance_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersListView extends StatelessWidget {
  const _OrdersListView({
    required this.orders,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
  });

  final List<OrderModel> orders;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(emptyIcon, size: 40, color: colors.primary),
              ),
              const SizedBox(height: 16),
              Text(
                emptyTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) => _OrderCard(order: orders[index]),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderModel order;

  Color _statusForeground(OrderStatus status, AppColorPalette colors) {
    switch (status) {
      case OrderStatus.underReview:
        return AppColors.warmAmber;
      case OrderStatus.confirmed:
        return colors.primary;
      case OrderStatus.completed:
        return AppColors.success;
    }
  }

  Color _statusBackground(OrderStatus status, AppColorPalette colors) {
    switch (status) {
      case OrderStatus.underReview:
        return colors.amberSoft;
      case OrderStatus.confirmed:
        return colors.primarySoft;
      case OrderStatus.completed:
        return colors.successSoft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final formattedDate =
        DateFormat('yyyy/MM/dd', 'en_US').format(order.createdAt);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusBackground(order.status, colors),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.status.label,
                  style: textTheme.labelSmall?.copyWith(
                    color: _statusForeground(order.status, colors),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 74,
                  height: 58,
                  child: CachedNetworkImage(
                    imageUrl: order.carImage,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        Container(color: colors.surfaceMuted),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.midnightSurface,
                      child: const Icon(
                        Icons.directions_car_filled_rounded,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.carName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatSar(order.totalPriceSar),
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'تاريخ الطلب: $formattedDate',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (order.type == OrderType.financing &&
              order.monthlyInstallmentSar != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (order.partnerName != null)
                    _OrderDetailChip(
                      icon: Icons.account_balance_rounded,
                      label: order.partnerName!,
                    ),
                  _OrderDetailChip(
                    icon: Icons.payments_outlined,
                    label: CurrencyFormatter.formatMonthlySar(
                      order.monthlyInstallmentSar!,
                    ),
                  ),
                  if (order.months != null)
                    _OrderDetailChip(
                      icon: Icons.schedule_rounded,
                      label: '${order.months} شهراً',
                    ),
                ],
              ),
            ),
          ],
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              order.notes!,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderDetailChip extends StatelessWidget {
  const _OrderDetailChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
