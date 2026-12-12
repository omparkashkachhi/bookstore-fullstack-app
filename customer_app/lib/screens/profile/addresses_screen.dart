import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/state_views.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';

/// Manage shipping addresses. With [selectMode] a tap returns the chosen address (used by Checkout).
class AddressesScreen extends StatelessWidget {
  final bool selectMode;
  const AddressesScreen({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final list = auth.user?.addresses ?? [];
    final pad = Responsive.pad(context);
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: Text(selectMode ? 'Select Address' : 'My Addresses')),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: list.isEmpty
            ? EmptyView(
          icon: Icons.location_off_outlined,
          title: 'No addresses yet',
          subtitle: 'Add a shipping address to place orders',
          buttonText: 'Add Address',
          onPressed: () => showAddressForm(context),
        )
            : ListView.separated(
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 100),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final a = list[i];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: selectMode ? () => Navigator.pop(context, a) : null,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: a.isDefault ? context.primary : context.border,
                    width: a.isDefault ? 1.6 : 1,
                  ),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      a.label == 'Work' ? Icons.work_outline_rounded : Icons.home_outlined,
                      color: context.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(
                          a.label,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: textColor),
                        ),
                        if (a.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: context.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Default',
                              style: TextStyle(color: context.primary, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        '${a.fullName} • ${a.phone}',
                        style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(a.oneLine, style: TextStyle(color: context.muted, fontSize: 13)),
                    ]),
                  ),
                  PopupMenuButton<String>(
                    iconColor: context.muted,
                    onSelected: (v) async {
                      if (v == 'edit') {
                        showAddressForm(context, existing: a);
                      } else if (v == 'delete') {
                        if (await confirmDialog(context, 'Delete address', 'Remove this address?', confirm: 'Delete')) {
                          if (context.mounted) {
                            final ok = await context.read<AuthProvider>().deleteAddress(a.id);
                            if (!ok && context.mounted) showSnack(context, auth.error ?? 'Failed', error: true);
                          }
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.danger))),
                    ],
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      floatingActionButton: list.isEmpty
          ? null
          : FloatingActionButton.extended(
        onPressed: () => showAddressForm(context),
        backgroundColor: context.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add Address', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

void showAddressForm(BuildContext context, {Address? existing}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.surface,
    builder: (_) => _AddressForm(existing: existing),
  );
}

class _AddressForm extends StatefulWidget {
  final Address? existing;
  const _AddressForm({this.existing});
  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.fullName ?? context.read<AuthProvider>().user?.name ?? '');
  late final _phone = TextEditingController(text: widget.existing?.phone ?? context.read<AuthProvider>().user?.phone ?? '');
  late final _street = TextEditingController(text: widget.existing?.street ?? '');
  late final _city = TextEditingController(text: widget.existing?.city ?? '');
  late final _state = TextEditingController(text: widget.existing?.state ?? '');
  late final _zip = TextEditingController(text: widget.existing?.postalCode ?? '');
  late final _country = TextEditingController(text: widget.existing?.country ?? 'Pakistan');
  late String _label = widget.existing?.label ?? 'Home';
  late bool _default = widget.existing?.isDefault ?? false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _street, _city, _state, _zip, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final body = {
      'label': _label,
      'fullName': _name.text.trim(),
      'phone': _phone.text.trim(),
      'street': _street.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      'postalCode': _zip.text.trim(),
      'country': _country.text.trim(),
      'isDefault': _default,
    };
    final auth = context.read<AuthProvider>();
    final ok = widget.existing == null ? await auth.addAddress(body) : await auth.updateAddress(widget.existing!.id, body);
    if (!mounted) return;
    if (ok) {
      showSnack(context, 'Address saved successfully');
      Navigator.pop(context);
    } else {
      showSnack(context, auth.error ?? 'Failed to save', error: true);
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
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
              child: Text(
                widget.existing == null ? 'Add Address' : 'Edit Address',
                style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textColor),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final l in ['Home', 'Work', 'Other'])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(l),
                      selected: _label == l,
                      showCheckmark: false,
                      backgroundColor: context.surface,
                      selectedColor: context.primary,
                      labelStyle: TextStyle(
                        color: _label == l ? Colors.white : textColor,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() => _label = l),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _name,
              hint: 'Full name',
              icon: Icons.person_outline_rounded,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _phone,
              hint: 'Phone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _street,
              hint: 'Street address',
              icon: Icons.home_outlined,
              validator: (v) => Validators.required(v, 'Street'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: CustomTextField(controller: _city, hint: 'City', validator: (v) => Validators.required(v, 'City'))),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _state, hint: 'State / Province')),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: CustomTextField(controller: _zip, hint: 'Postal code', keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _country, hint: 'Country')),
            ]),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: context.primary,
              title: Text('Set as default address', style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
              value: _default,
              onChanged: (v) => setState(() => _default = v),
            ),
            const SizedBox(height: 12),
            CustomButton(text: 'Save Address', icon: Icons.check_rounded, loading: loading, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}