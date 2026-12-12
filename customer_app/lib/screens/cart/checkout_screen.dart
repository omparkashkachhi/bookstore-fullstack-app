import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Address? _address;
  PaymentMethod? _card;
  String _method = 'COD'; // 'COD', 'CARD', 'JAZZCASH', 'EASYPAISA'
  bool _placing = false;

  // Controllers for Mobile Wallet accounts (JazzCash / EasyPaisa)
  final _walletPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _address = context.read<AuthProvider>().user?.defaultAddress;
  }

  @override
  void dispose() {
    _walletPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAddress() async {
    final a = await Navigator.pushNamed(context, Routes.addresses, arguments: true);
    if (a is Address) setState(() => _address = a);
    if (!mounted) return;
    final list = context.read<AuthProvider>().user?.addresses ?? [];
    if (_address != null && !list.any((e) => e.id == _address!.id)) {
      setState(() => _address = context.read<AuthProvider>().user?.defaultAddress);
    }
  }

  Future<void> _pickCard() async {
    final c = await Navigator.pushNamed(context, Routes.payments, arguments: true);
    if (c is PaymentMethod) {
      setState(() {
        _card = c;
        _method = 'CARD';
      });
    }
  }

  Future<void> _place() async {
    if (_address == null) {
      return showSnack(context, 'Please add a shipping address', error: true);
    }
    if (_method == 'CARD' && _card == null) {
      return showSnack(context, 'Please select a card', error: true);
    }
    if ((_method == 'JAZZCASH' || _method == 'EASYPAISA') &&
        _walletPhoneController.text.trim().length < 10) {
      return showSnack(context, 'Please enter a valid mobile account number', error: true);
    }

    setState(() => _placing = true);
    try {
      final order = await context.read<OrderProvider>().place(
        addressId: _address!.id,
        paymentMethod: _method,
        paymentId: _method == 'CARD'
            ? _card!.id
            : _walletPhoneController.text.trim(),
      );
      if (!mounted) return;
      await context.read<CartProvider>().load();
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: context.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: context.border),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 72),
              const SizedBox(height: 12),
              Text(
                'Order Placed!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your order #${order.orderNumber} has been placed successfully via $_method.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.muted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Track my order',
                style: TextStyle(color: context.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
      if (!mounted) return;
      mainTab.value = 3;
      Navigator.popUntil(context, (r) => r.settings.name == Routes.main || r.isFirst);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _placing = false);
  }

  Widget _section(String title, Widget child, {VoidCallback? action, String? actionText}) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              if (action != null)
                TextButton(
                  onPressed: action,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    actionText ?? 'Change',
                    style: TextStyle(
                      color: context.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  /// Responsive Payment Tile with Asset Image Logo Badge
  Widget _paymentOptionTile({
    required String value,
    required String title,
    required String subtitle,
    required String assetPath,
    required IconData fallbackIcon,
    required Color fallbackColor,
    required bool isSmallScreen,
    VoidCallback? onTapOverride,
  }) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final isSelected = _method == value;
    final logoBoxWidth = isSmallScreen ? 44.0 : 52.0;
    final logoBoxHeight = isSmallScreen ? 32.0 : 36.0;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        setState(() => _method = value);
        if (onTapOverride != null) onTapOverride();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? context.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? context.primary : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: _method,
              activeColor: context.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (v) {
                if (v == null) return;
                setState(() => _method = v);
                if (onTapOverride != null) onTapOverride();
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: isSmallScreen ? 14 : 15,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 12,
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Clean white badge so logos look sharp in both Dark & Light modes
            Container(
              width: logoBoxWidth,
              height: logoBoxHeight,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.border.withValues(alpha: 0.4)),
              ),
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  fallbackIcon,
                  color: fallbackColor,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().cart;
    final pad = Responsive.pad(context);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final isSmallScreen = MediaQuery.sizeOf(context).width < 360;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
        child: ResponsiveCenter(
          maxWidth: 700,
          child: Column(
            children: [
              // Shipping Address Section
              _section(
                'Shipping Address',
                _address == null
                    ? Text(
                  'No address selected. Tap "Add" to add one.',
                  style: TextStyle(color: context.muted),
                )
                    : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: context.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_address!.fullName}\n${_address!.phone}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _address!.oneLine,
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                action: _pickAddress,
                actionText: _address == null ? 'Add' : 'Change',
              ),

              // Payment Methods Section
              _section(
                'Payment Method',
                Column(
                  children: [
                    _paymentOptionTile(
                      value: 'COD',
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when you receive your books',
                      assetPath: 'assets/images/cart_image/cod.jpg',
                      fallbackIcon: Icons.payments_outlined,
                      fallbackColor: Colors.blueAccent,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 6),
                    _paymentOptionTile(
                      value: 'JAZZCASH',
                      title: 'JazzCash Mobile Account',
                      subtitle: 'Instant wallet payment',
                      assetPath: 'assets/images/cart_image/jazzcash.png',
                      fallbackIcon: Icons.account_balance_wallet_rounded,
                      fallbackColor: Colors.orange,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 6),
                    _paymentOptionTile(
                      value: 'EASYPAISA',
                      title: 'EasyPaisa Mobile Account',
                      subtitle: 'Pay via EasyPaisa app or number',
                      assetPath: 'assets/images/cart_image/easypaisa.png',
                      fallbackIcon: Icons.phone_android_rounded,
                      fallbackColor: Colors.green,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 6),
                    _paymentOptionTile(
                      value: 'CARD',
                      title: _card == null
                          ? 'Credit / Debit Card'
                          : '${_card!.brand} •••• ${_card!.last4}',
                      subtitle: 'Visa / MasterCard supported',
                      assetPath: 'assets/images/cart_image/visa.png',
                      fallbackIcon: Icons.credit_card_rounded,
                      fallbackColor: Colors.lightBlueAccent,
                      isSmallScreen: isSmallScreen,
                      onTapOverride: () {
                        if (_card == null) _pickCard();
                      },
                    ),

                    // Conditional Input for JazzCash / EasyPaisa Phone Number
                    if (_method == 'JAZZCASH' || _method == 'EASYPAISA') ...[
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _walletPhoneController,
                        hint:
                        'Enter ${_method == 'JAZZCASH' ? 'JazzCash' : 'EasyPaisa'} Number (03XXXXXXXXX)',
                        icon: Icons.phone_iphone_rounded,
                        keyboardType: TextInputType.phone,
                        action: TextInputAction.done,
                      ),
                    ],

                    if (_method == 'CARD')
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _pickCard,
                          icon: Icon(
                            Icons.add_card_rounded,
                            size: 18,
                            color: context.primary,
                          ),
                          label: Text(
                            'Select / add card',
                            style: TextStyle(
                              color: context.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Order Summary Section
              _section(
                'Order Summary',
                Column(
                  children: [
                    for (final i in cart.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${i.book.title}  ×${i.quantity}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: textColor, fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              money(i.lineTotal),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Divider(height: 24, color: context.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Shipping',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: context.muted,
                          ),
                        ),
                        const Text(
                          'Free',
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                        Text(
                          money(cart.totalAmount),
                          style: TextStyle(
                            color: context.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              CustomButton(
                text: 'Place Order',
                icon: Icons.check_rounded,
                loading: _placing,
                onPressed: cart.items.isEmpty ? null : _place,
              ),
            ],
          ),
        ),
      ),
    );
  }
}