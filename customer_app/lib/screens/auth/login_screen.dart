import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_email.text.trim(), _pass.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.main, (r) => false);
    } else {
      showSnack(context, auth.error ?? 'Login failed', error: true);
    }
  }

  // 👇 رئیل ٹائم گوگل سائن ان ہینڈلر
  Future<void> _handleSocialLogin(String providerName) async {
    if (providerName != 'Google') {
      showSnack(context, '$providerName sign-in will be configured soon.');
      return;
    }

    final auth = context.read<AuthProvider>();

    try {
      showSnack(context, 'Connecting to Google...');

      // گوگل سائن ان پاپ-আপ اوپن کرنا
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut(); // تاکہ پچھلا سیشن کلیئر رہے اور اکاؤنٹ سلیکشن ونڈو شو ہو
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // اگر یوزر نے پاپ-আপ کینسل کر دیا
        return;
      }

      final String email = googleUser.email;
      final String name = googleUser.displayName ?? 'Google User';

      // بیک اینڈ کے /api/auth/social اینڈ پوائنٹ پر رئیل ڈیٹا بھیجنا
      final success = await auth.socialLogin('google', email, name);

      if (!mounted) return;

      if (success) {
        showSnack(context, 'Google Login Successful!');
        Navigator.pushNamedAndRemoveUntil(context, Routes.main, (r) => false);
      } else {
        showSnack(context, auth.error ?? 'Social login failed on server', error: true);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Error: $e', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthProvider, bool>((a) => a.loading);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.sizeOf(context);
    final isSmallWidth = size.width < 360;

    final double keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final double topSpacing = keyboardHeight > 0
        ? 20.0
        : (size.height * 0.22).clamp(100.0, 200.0);

    final Color cardColor = isDark
        ? context.surface.withValues(alpha: 0.90)
        : Colors.white.withValues(alpha: 0.88);
    final Color titleColor = isDark ? Colors.white : const Color(0xFF15365B);
    final Color subtitleColor = isDark ? context.muted : const Color(0xFF54718D);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/auth_image/login_background.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: isDark ? const Color(0xFF061121) : const Color(0xFFE0F2FE),
              ),
            ),
          ),
          if (isDark)
            Positioned.fill(
              child: Container(
                color: const Color(0xFF061121).withValues(alpha: 0.45),
              ),
            ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallWidth ? 16 : 25,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (keyboardHeight == 0) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: Icon(Icons.arrow_back_ios_new, color: titleColor),
                          ),
                        ),
                        SizedBox(height: topSpacing),
                      ] else ...[
                        const SizedBox(height: 10),
                      ],
                      Container(
                        padding: EdgeInsets.all(isSmallWidth ? 16 : 22),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isDark
                                ? context.border.withValues(alpha: 0.6)
                                : Colors.white.withValues(alpha: 0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _form,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppStrings.welcomeBack,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isSmallWidth ? 22 : 26,
                                  fontWeight: FontWeight.bold,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppStrings.loginSub,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: subtitleColor,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 18),
                              CustomTextField(
                                controller: _email,
                                hint: AppStrings.email,
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                action: TextInputAction.next,
                                validator: Validators.email,
                              ),
                              const SizedBox(height: 14),
                              CustomTextField(
                                controller: _pass,
                                hint: AppStrings.password,
                                icon: Icons.lock_outline_rounded,
                                isPassword: true,
                                action: TextInputAction.done,
                                validator: Validators.password,
                                onSubmitted: (_) => _submit(),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => Navigator.pushNamed(
                                      context, Routes.forgot),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    AppStrings.forgotPassword,
                                    style: TextStyle(
                                      color: context.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              CustomButton(
                                text: AppStrings.login,
                                icon: Icons.login_rounded,
                                onPressed: _submit,
                                loading: loading,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: Divider(color: context.border)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'OR',
                                      style: TextStyle(
                                        color: context.muted,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: context.border)),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // 👇 اورجنل برانڈ لوگوز والے سوشل بٹنز
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 18,
                                runSpacing: 10,
                                children: [
                                  _SocialButton(
                                    icon: FontAwesomeIcons.google,
                                    color: const Color(0xFFEA4335),
                                    size: 22,
                                    onTap: () => _handleSocialLogin('Google'),
                                  ),
                                  _SocialButton(
                                    icon: FontAwesomeIcons.facebookF,
                                    color: const Color(0xFF1877F2),
                                    size: 22,
                                    onTap: () => _handleSocialLogin('Facebook'),
                                  ),
                                  _SocialButton(
                                    icon: FontAwesomeIcons.apple,
                                    color: isDark ? Colors.white : Colors.black,
                                    size: 24,
                                    onTap: () => _handleSocialLogin('Apple'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account? ",
                                    style: TextStyle(
                                      color: subtitleColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pushNamed(
                                        context, Routes.signup),
                                    child: Text(
                                      AppStrings.signUp,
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
                      const SizedBox(height: 20),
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

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final double size;

  const _SocialButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 46,
        width: 60,
        decoration: BoxDecoration(
          color: isDark ? context.surface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? context.border : const Color(0xFFD6E7F5),
          ),
        ),
        child: Center(
          child: FaIcon(
            icon,
            size: size,
            color: color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}