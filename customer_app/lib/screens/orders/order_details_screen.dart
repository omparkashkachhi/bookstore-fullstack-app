import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/app_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

const _flow = ['Processing', 'Shipped', 'Out for Delivery', 'Delivered'];

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderModel? _order;
  String? _error;
  bool _loading = true;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final o = await context.read<OrderProvider>().fetch(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = o;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _cancel() async {
    if (!await confirmDialog(context, 'Cancel order', 'Are you sure you want to cancel this order?', confirm: 'Cancel order')) return;
    setState(() => _cancelling = true);
    try {
      final o = await context.read<OrderProvider>().cancel(widget.orderId);
      if (!mounted) return;
      setState(() => _order = o);
      showSnack(context, 'Order cancelled');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _cancelling = false);
  }

  Widget _card(BuildContext context, String title, Widget child) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: textColor)),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }

  /// Vertical tracking timeline built from the standard delivery flow.
  Widget _timeline(BuildContext context, OrderModel o) {
    final cancelled = o.status == 'Cancelled';
    final steps = cancelled ? ['Processing', 'Cancelled'] : _flow;
    final current = steps.indexOf(o.status);
    final textColor = Theme.of(context).colorScheme.onSurface;

    TrackingStep? stepInfo(String s) {
      for (final t in o.tracking.reversed) {
        if (t.status == s) return t;
      }
      return null;
    }

    return Column(children: [
      for (int i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= current ? (cancelled && i == current ? AppColors.danger : AppColors.success) : Colors.transparent,
                  border: Border.all(color: i <= current ? Colors.transparent : context.border, width: 2),
                ),
                child: i <= current ? Icon(cancelled && i == current ? Icons.close : Icons.check, size: 15, color: Colors.white) : null,
              ),
              if (i < steps.length - 1)
                Expanded(child: Container(width: 2, color: i < current ? AppColors.success : context.border)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    steps[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: i <= current ? textColor : context.muted,
                    ),
                  ),
                  if (stepInfo(steps[i]) != null) ...[
                    const SizedBox(height: 2),
                    Text(stepInfo(steps[i])!.note, style: TextStyle(color: context.muted, fontSize: 12)),
                    Text(formatDateTime(stepInfo(steps[i])!.date), style: TextStyle(color: context.muted, fontSize: 11)),
                  ],
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.pad(context);
    final textColor = Theme.of(context).colorScheme.onSurface;

    if (_loading) return Scaffold(appBar: AppBar(title: const Text('Order Details')), body: const LoadingView());
    if (_error != null || _order == null) {
      return Scaffold(appBar: AppBar(title: const Text('Order Details')), body: ErrorView(message: _error ?? 'Not found', onRetry: _load));
    }
    final o = _order!;
    final color = statusColor(o.status);

    return Scaffold(
      appBar: AppBar(title: Text('Order #${o.orderNumber}')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
          child: ResponsiveCenter(
            maxWidth: 700,
            child: Column(children: [
              _card(
                context,
                'Order Status',
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                      child: Text(o.status, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                    const Spacer(),
                    Text(formatDate(o.createdAt), style: TextStyle(color: context.muted, fontSize: 12)),
                  ]),
                  const SizedBox(height: 16),
                  _timeline(context, o),
                ]),
              ),
              _card(
                context,
                'Items (${o.totalQuantity})',
                Column(children: [
                  for (final i in o.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        SizedBox(width: 46, height: 64, child: AppNetworkImage(url: i.coverImage, radius: 8, fallbackText: i.title)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(
                              i.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                            ),
                            const SizedBox(height: 2),
                            Text('${money(i.price)} × ${i.quantity}', style: TextStyle(color: context.muted, fontSize: 12)),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        Text(money(i.price * i.quantity), style: TextStyle(fontWeight: FontWeight.w700, color: textColor)),
                      ]),
                    ),
                  Divider(height: 24, color: context.border),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: textColor)),
                    Text(money(o.totalAmount), style: TextStyle(color: context.primary, fontWeight: FontWeight.w800, fontSize: 19)),
                  ]),
                ]),
              ),
              _card(
                context,
                'Delivery Address',
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.location_on_rounded, color: context.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        '${o.shippingAddress.fullName} • ${o.shippingAddress.phone}',
                        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                      ),
                      const SizedBox(height: 4),
                      Text(o.shippingAddress.oneLine, style: TextStyle(color: context.muted, fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
              _card(
                context,
                'Payment',
                Row(children: [
                  Icon(
                    o.paymentMethod == 'CARD' ? Icons.credit_card_rounded : Icons.payments_outlined,
                    color: context.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      o.paymentInfo.isEmpty ? o.paymentMethod : o.paymentInfo,
                      style: TextStyle(fontWeight: FontWeight.w500, color: textColor),
                    ),
                  ),
                ]),
              ),
              if (o.canCancel) ...[
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _cancelling ? null : _cancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  icon: _cancelling
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.danger))
                      : const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Order', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}