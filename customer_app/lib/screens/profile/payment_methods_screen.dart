import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/auth_provider.dart';

/// Saved cards (display info only: brand, last 4 digits, holder, expiry).
class PaymentMethodsScreen extends StatelessWidget {
  final bool selectMode;
  const PaymentMethodsScreen({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final list = auth.user?.paymentMethods ?? [];
    final pad = Responsive.pad(context);

    return Scaffold(
      appBar: AppBar(title: Text(selectMode ? 'Select Card' : 'Payment Methods')),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: list.isEmpty
            ? EmptyView(
          icon: Icons.credit_card_off_outlined,
          title: 'No saved cards',
          subtitle: 'Add a card for faster checkout',
          buttonText: 'Add Card',
          onPressed: () => _showForm(context),
        )
            : ListView.separated(
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 100),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, i) {
            final p = list[i];
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: selectMode ? () => Navigator.pop(context, p) : null,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: AppColors.bannerGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Subtle background card watermark
                    Positioned(
                      right: -16,
                      bottom: -16,
                      child: Icon(
                        Icons.credit_card_rounded,
                        size: 130,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      p.brand,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                    ),
                                    if (selectMode) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Tap to select',
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  '••••  ••••  ••••  ${p.last4}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p.holderName.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'EXP ${p.expiry}',
                                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove card',
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                            onPressed: () async {
                              if (await confirmDialog(context, 'Remove card', 'Remove this card?', confirm: 'Remove')) {
                                if (context.mounted) {
                                  await context.read<AuthProvider>().deletePayment(p.id);
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: list.isEmpty
          ? null
          : FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        backgroundColor: context.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_card_rounded),
        label: const Text('Add Card', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      builder: (_) => const _CardForm(),
    );
  }
}

class _CardForm extends StatefulWidget {
  const _CardForm();
  @override
  State<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<_CardForm> {
  final _form = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  String _brand(String n) {
    if (n.startsWith('4')) return 'Visa';
    if (n.startsWith('5') || n.startsWith('2')) return 'Mastercard';
    if (n.startsWith('3')) return 'Amex';
    return 'Card';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final digits = _number.text.replaceAll(RegExp(r'\D'), '');
    final auth = context.read<AuthProvider>();
    // Security: only brand + last 4 digits leave the device. Full number / CVV are never sent or stored.
    final ok = await auth.addPayment({
      'brand': _brand(digits),
      'last4': digits.substring(digits.length - 4),
      'holderName': _holder.text.trim(),
      'expiry': _expiry.text.trim(),
    });
    if (!mounted) return;
    if (ok) {
      showSnack(context, 'Card saved successfully');
      Navigator.pop(context);
    } else {
      showSnack(context, auth.error ?? 'Failed to save card', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthProvider, bool>((a) => a.loading);
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Add Card',
                  style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textColor),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _holder,
                hint: 'Card holder name',
                icon: Icons.person_outline_rounded,
                validator: (v) => Validators.required(v, 'Name'),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _number,
                hint: 'Card number',
                icon: Icons.credit_card_rounded,
                keyboardType: TextInputType.number,
                maxLength: 19,
                formatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d ]'))],
                validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length < 13 ? 'Enter a valid card number' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _expiry,
                hint: 'Expiry (MM/YY)',
                icon: Icons.date_range_outlined,
                keyboardType: TextInputType.datetime,
                maxLength: 5,
                validator: (v) => RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(v ?? '') ? null : 'Use MM/YY format',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.lock_outline_rounded, size: 15, color: context.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'We only keep the card brand and last 4 digits.',
                      style: TextStyle(color: context.muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              CustomButton(text: 'Save Card', icon: Icons.check_rounded, loading: loading, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}