import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _name.text.trim(),
      _email.text.trim(),
      _pass.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      showSnack(context, 'Account created successfully. Welcome!');
      Navigator.pushNamedAndRemoveUntil(context, Routes.main, (r) => false);
    } else {
      showSnack(context, auth.error ?? 'Sign up failed', error: true);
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

    // کی بورڈ کھلنے پر اوپر کا فاصلہ خودکار طور پر کم ہو جائے گا تاکہ فارم اسکرین پر فٹ رہے
    final double keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final double topSpacing = keyboardHeight > 0
        ? 15.0
        : (size.height * 0.12).clamp(40.0, 140.0);

    // Ocean Fresh Light & Dark Theme-aware colors
    final Color cardBgColor = isDark
        ? context.surface.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.82);
    final Color cardBorderColor = isDark
        ? context.border.withValues(alpha: 0.7)
        : Colors.white.withValues(alpha: 0.9);
    final Color headingColor =
    isDark ? Colors.white : const Color(0xFF173653);
    final Color subHeadingColor =
    isDark ? context.muted : const Color(0xFF607D98);
    final Color footerTextColor =
    isDark ? context.primary : const Color(0xFF24577D);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor:
      isDark ? const Color(0xFF061121) : const Color(0xFFEAF6FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // FULL BACKGROUND IMAGE (فکسڈ رہے گی، ہلے گی نہیں)
          Positioned.fill(
            child: Image.asset(
              'assets/images/auth_image/signup_background.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color:
                isDark ? const Color(0xFF061121) : const Color(0xFFEAF6FF),
              ),
            ),
          ),

          // Theme-aware subtle overlay
          Positioned.fill(
            child: Container(
              color: isDark
                  ? const Color(0xFF061121).withValues(alpha: 0.50)
                  : Colors.white.withValues(alpha: 0.04),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallWidth ? 16 : 20,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // BACK BUTTON (صرف اس وقت دکھائیں جب کی بورڈ بند ہو)
                      if (keyboardHeight == 0) ...[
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
                              onPressed: () {
                                Navigator.maybePop(context);
                              },
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: headingColor,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: topSpacing),
                      ] else ...[
                        const SizedBox(height: 10),
                      ],

                      // RESPONSIVE GLASS SIGNUP FORM CARD
                      ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallWidth ? 16 : 22,
                              vertical: 24,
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
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // HEADING
                                  Center(
                                    child: Text(
                                      AppStrings.createAccount,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: isSmallWidth ? 23 : 27,
                                        fontWeight: FontWeight.bold,
                                        color: headingColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Center(
                                    child: Text(
                                      AppStrings.signupSub,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: subHeadingColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // FULL NAME FIELD
                                  _buildLabel(
                                      AppStrings.fullName, headingColor),
                                  const SizedBox(height: 6),
                                  CustomTextField(
                                    controller: _name,
                                    hint: 'Enter your full name',
                                    icon: Icons.person_outline_rounded,
                                    action: TextInputAction.next,
                                    validator: (v) =>
                                        Validators.required(v, 'Name'),
                                  ),
                                  const SizedBox(height: 14),

                                  // EMAIL FIELD
                                  _buildLabel(AppStrings.email, headingColor),
                                  const SizedBox(height: 6),
                                  CustomTextField(
                                    controller: _email,
                                    hint: 'Enter your email',
                                    icon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    action: TextInputAction.next,
                                    validator: Validators.email,
                                  ),
                                  const SizedBox(height: 14),

                                  // PASSWORD FIELD
                                  _buildLabel(
                                      AppStrings.password, headingColor),
                                  const SizedBox(height: 6),
                                  CustomTextField(
                                    controller: _pass,
                                    hint: 'Enter your password',
                                    icon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    action: TextInputAction.done,
                                    validator: Validators.password,
                                    onSubmitted: (_) => _submit(),
                                  ),
                                  const SizedBox(height: 22),

                                  // SIGNUP BUTTON
                                  CustomButton(
                                    text: AppStrings.signUp,
                                    icon: Icons.arrow_forward_rounded,
                                    trailingIcon: true,
                                    onPressed: _submit,
                                    loading: loading,
                                  ),
                                  const SizedBox(height: 16),

                                  // ALREADY HAVE AN ACCOUNT? LOGIN
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                    WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'Already have an account? ',
                                        style: TextStyle(
                                          color: subHeadingColor,
                                          fontSize: 13,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: Text(
                                          AppStrings.login,
                                          style: TextStyle(
                                            color: context.primary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTTOM TAGLINE
                      if (keyboardHeight == 0)
                        Text(
                          'Discover • Read • Explore',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: footerTextColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}