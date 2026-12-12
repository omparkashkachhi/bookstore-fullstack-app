import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';

/// Two steps: 1) enter email -> receive a 6-digit code  2) enter code + new password
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _pass = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();

    if (!_codeSent) {
      final ok = await auth.forgotPassword(_email.text.trim());
      if (!mounted) return;
      if (ok) {
        setState(() => _codeSent = true);
        // In development the API returns the code so you can test without e-mail.
        if (auth.devResetCode != null) _code.text = auth.devResetCode!;
        showSnack(context, 'Reset code sent to your email');
      } else {
        showSnack(context, auth.error ?? 'Failed to send reset code', error: true);
      }
    } else {
      final ok = await auth.resetPassword(
        _email.text.trim(),
        _code.text.trim(),
        _pass.text.trim(),
      );
      if (!mounted) return;
      if (ok) {
        showSnack(context, 'Password reset successful. Please login.');
        Navigator.pop(context);
      } else {
        showSnack(context, auth.error ?? 'Failed to reset password', error: true);
      }
    }
  }

  Widget _buildLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthProvider, bool>((a) => a.loading);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.sizeOf(context);
    final isSmallWidth = size.width < 360;

    // Responsive top spacing matching Login & Signup screens
    final double topSpacing = _codeSent
        ? (size.height * 0.08).clamp(30.0, 80.0)
        : (size.height * 0.16).clamp(70.0, 160.0);

    final Color cardBgColor = isDark
        ? context.surface.withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.85);
    final Color cardBorderColor = isDark
        ? context.border.withValues(alpha: 0.7)
        : Colors.white.withValues(alpha: 0.9);
    final Color headingColor =
    isDark ? Colors.white : const Color(0xFF15365B);
    final Color subHeadingColor =
    isDark ? context.muted : const Color(0xFF54718D);

    return Scaffold(
      backgroundColor:
      isDark ? const Color(0xFF061121) : const Color(0xFFEAF6FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // BACKGROUND IMAGE (Matches Login Screen)
          Image.asset(
            'assets/images/login_background.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color:
              isDark ? const Color(0xFF061121) : const Color(0xFFEAF6FF),
            ),
          ),

          // Theme contrast overlay
          Container(
            color: isDark
                ? const Color(0xFF061121).withValues(alpha: 0.50)
                : Colors.white.withValues(alpha: 0.05),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallWidth ? 16 : 22,
                vertical: 12,
              ),
              child: Column(
                children: [
                  // BACK BUTTON
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? context.surface.withValues(alpha: 0.90)
                            : Colors.white.withValues(alpha: 0.90),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? context.border : Colors.transparent,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: headingColor,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: topSpacing),

                  // RESPONSIVE GLASS CARD
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallWidth ? 18 : 22,
                              vertical: 26,
                            ),
                            decoration: BoxDecoration(
                              color: cardBgColor,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: cardBorderColor,
                                width: 1.3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isDark
                                      ? Colors.black
                                      : const Color(0xFF1769AA))
                                      .withValues(alpha: isDark ? 0.35 : 0.10),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Form(
                              key: _form,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ICON BADGE
                                  Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: context.primary
                                            .withValues(alpha: 0.14),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.lock_reset_rounded,
                                        size: 32,
                                        color: context.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // HEADING
                                  Center(
                                    child: Text(
                                      'Reset Password',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: isSmallWidth ? 23 : 26,
                                        fontWeight: FontWeight.bold,
                                        color: headingColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),

                                  // SUBTITLE
                                  Center(
                                    child: Text(
                                      _codeSent
                                          ? 'Enter the 6-digit code sent to your email and choose your new password'
                                          : "Enter your email address and we'll send you a recovery code",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        color: subHeadingColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // EMAIL ADDRESS FIELD
                                  _buildLabel('Email Address', headingColor),
                                  const SizedBox(height: 7),
                                  CustomTextField(
                                    controller: _email,
                                    hint: 'Enter your email',
                                    icon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    enabled: !_codeSent,
                                    action: _codeSent
                                        ? TextInputAction.next
                                        : TextInputAction.done,
                                    validator: Validators.email,
                                    onSubmitted: (_) {
                                      if (!_codeSent) _submit();
                                    },
                                  ),

                                  if (_codeSent) ...[
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: loading
                                            ? null
                                            : () {
                                          setState(() {
                                            _codeSent = false;
                                            _code.clear();
                                            _pass.clear();
                                          });
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          'Change email',
                                          style: TextStyle(
                                            color: context.primary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // 6-DIGIT VERIFICATION CODE FIELD
                                    _buildLabel(
                                        'Verification Code', headingColor),
                                    const SizedBox(height: 7),
                                    CustomTextField(
                                      controller: _code,
                                      hint: '6-digit code',
                                      icon: Icons.pin_outlined,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      action: TextInputAction.next,
                                      validator: (v) =>
                                      (v == null || v.trim().length != 6)
                                          ? 'Enter a valid 6-digit code'
                                          : null,
                                    ),
                                    const SizedBox(height: 14),

                                    // NEW PASSWORD FIELD
                                    _buildLabel('New Password', headingColor),
                                    const SizedBox(height: 7),
                                    CustomTextField(
                                      controller: _pass,
                                      hint: 'Enter new password',
                                      icon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      action: TextInputAction.done,
                                      validator: Validators.password,
                                      onSubmitted: (_) => _submit(),
                                    ),
                                  ],

                                  const SizedBox(height: 24),

                                  // SUBMIT ACTION BUTTON
                                  CustomButton(
                                    text: _codeSent
                                        ? 'Reset Password'
                                        : 'Send Code',
                                    icon: _codeSent
                                        ? Icons.check_rounded
                                        : Icons.send_rounded,
                                    onPressed: _submit,
                                    loading: loading,
                                  ),
                                  const SizedBox(height: 18),

                                  // BACK TO LOGIN LINK
                                  Center(
                                    child: GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Text(
                                        'Back to Login',
                                        style: TextStyle(
                                          color: context.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}