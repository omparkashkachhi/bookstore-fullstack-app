import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

const _filters = ['All', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrderProvider>();
    final pad = Responsive.pad(context);

    Widget body;
    if (p.loading && p.orders.isEmpty) {
      body = const LoadingView();
    } else if (p.error != null && p.orders.isEmpty) {
      body = ErrorView(message: p.error!, onRetry: () => p.load());
    } else if (p.orders.isEmpty) {
      body = EmptyView(
        icon: Icons.receipt_long_outlined,
        title: AppStrings.emptyOrders,
        subtitle: p.filter == 'All' ? 'Your orders will appear here' : 'No ${p.filter.toLowerCase()} orders',
        buttonText: p.filter == 'All' ? 'Start Shopping' : null,
        onPressed: () => mainTab.value = 0,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => p.load(),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
          itemCount: p.orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _OrderTile(order: p.orders[i]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: const Text('My Orders')),
      body: ResponsiveCenter(
        maxWidth: 800,
        child: Column(children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final sel = p.filter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: sel,
                  showCheckmark: false,
                  backgroundColor: context.surface,
                  selectedColor: context.primary,
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => p.load(status: f),
                );
              },
            ),
          ),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;
  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final first = order.items.isNotEmpty ? order.items.first : null;
    final color = statusColor(order.status);
    final textColor = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, Routes.orderDetails, arguments: order.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.border),
        ),
        child: Row(children: [
          SizedBox(
            width: 58,
            height: 82,
            child: AppNetworkImage(url: first?.coverImage ?? '', radius: 10, fallbackText: first?.title),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                '#${order.orderNumber}',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: textColor),
              ),
              const SizedBox(height: 2),
              Text(
                order.items.length > 1 ? '${first?.title ?? ''} +${order.items.length - 1} more' : (first?.title ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.muted, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${money(order.totalAmount)} • ${formatDate(order.createdAt)}',
                style: TextStyle(color: context.muted, fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    order.status, // Yeh yahan par user ko show karega ke order 'Processing' hai ya 'Shipped'
                    style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
                Text(
                  'Track Order ›',
                  style: TextStyle(color: context.primary, fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}