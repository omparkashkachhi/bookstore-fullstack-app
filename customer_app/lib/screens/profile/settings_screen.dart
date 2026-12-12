import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_config.dart';
import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _changePassword(BuildContext context) {
    final form = GlobalKey<FormState>();
    final current = TextEditingController();
    final next = TextEditingController();
    final textColor = Theme.of(context).colorScheme.onSurface;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'Change Password',
              style: ctx.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textColor),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: current,
              hint: 'Current password',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: next,
              hint: 'New password',
              icon: Icons.lock_reset_rounded,
              isPassword: true,
              validator: Validators.password,
            ),
            const SizedBox(height: 20),
            Consumer<AuthProvider>(
              builder: (_, auth, __) => CustomButton(
                text: 'Update Password',
                icon: Icons.check_rounded,
                loading: auth.loading,
                onPressed: () async {
                  if (!form.currentState!.validate()) return;
                  final ok = await auth.changePassword(current.text.trim(), next.text.trim());
                  if (!context.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx);
                    showSnack(context, 'Password updated successfully');
                  } else {
                    showSnack(context, auth.error ?? 'Failed to update password', error: true);
                  }
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final pad = Responsive.pad(context);
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
        child: ResponsiveCenter(
          maxWidth: 600,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Appearance Section
            Text(
              'Appearance',
              style: context.tt.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: textColor),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                  ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.phone_android_rounded), label: Text('System')),
                ],
                selected: {theme.mode},
                onSelectionChanged: (s) => theme.setMode(s.first),
              ),
            ),
            const SizedBox(height: 24),

            // Security Section
            Text(
              'Security',
              style: context.tt.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: textColor),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.border),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                leading: Icon(Icons.lock_outline_rounded, color: context.primary),
                title: Text('Change Password', style: TextStyle(fontWeight: FontWeight.w500, color: textColor)),
                trailing: Icon(Icons.chevron_right_rounded, color: context.muted),
                onTap: () => _changePassword(context),
              ),
            ),
            const SizedBox(height: 24),

            // About Section
            Text(
              'About',
              style: context.tt.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: textColor),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  '${AppConfig.appName}  v1.0.0',
                  style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(AppConfig.tagline, style: TextStyle(color: context.muted, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.dns_rounded, size: 14, color: context.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Server: ${AppConfig.baseUrl}',
                        style: TextStyle(color: context.muted, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}