import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/session.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploading = false;

  // Pick profile image from device gallery and upload to server permanently
  Future<void> _pickAndUploadImage(
      BuildContext context, AuthProvider authProvider) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    setState(() => _isUploading = true);

    try {
      final token = ApiService.instance.token ?? '';

      // Using ApiService baseUrl or dynamic matching your server IP
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.60.43.92:5000/api/upload'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('image', pickedFile.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final uploadedPath = data['filePath'] ?? data['url'];

        final updateRes = await http.put(
          Uri.parse('http://10.60.43.92:5000/api/profile'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'name': authProvider.user?.name ?? '',
            'phone': authProvider.user?.phone ?? '',
            'avatar': uploadedPath,
          }),
        );

        if (updateRes.statusCode == 200) {
          await authProvider.fetchUserData();
          if (context.mounted) {
            showSnack(context, 'Profile picture updated & saved permanently!');
          }
        }
      } else {
        if (context.mounted) {
          showSnack(context, 'Failed to upload image', error: true);
        }
      }
    } catch (e) {
      if (context.mounted) {
        showSnack(context, 'Error: $e', error: true);
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // Help & Support Dialog
  void _showHelpDialog(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: context.border),
        ),
        title: Text(
          'Help & Support',
          style: TextStyle(color: context.primary, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need assistance with BookStore?',
              style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              'Email: support@bookstore.pk',
              style: TextStyle(color: context.muted),
            ),
            const SizedBox(height: 6),
            Text(
              'We are here to help you 24/7 with your orders and account.',
              style: TextStyle(color: context.muted, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: TextStyle(color: context.primary)),
          ),
        ],
      ),
    );
  }

  // About App Dialog
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: context.border),
        ),
        title: Text(
          'About BookStore',
          style: TextStyle(color: context.primary, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'BookStore is your modern digital bookstore. Explore curated titles, discover new stories, and enjoy fast doorstep delivery across Pakistan.',
          style: TextStyle(color: context.muted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: TextStyle(color: context.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final cartCount = context.watch<CartProvider>().cart.items.length;
    final user = authProvider.user;
    final pad = Responsive.pad(context);
    final isSmallWidth = MediaQuery.sizeOf(context).width < 360;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    Widget sectionTitle(String title) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 8, left: 4),
        child: Text(
          title,
          style: TextStyle(
            color: context.primary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      );
    }

    Widget statCard({
      required IconData icon,
      required String title,
      required String value,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.border.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: context.primary, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget menuItem({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
      String? badgeCount,
      Color? iconColor,
    }) {
      final accent = iconColor ?? context.primary;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border.withValues(alpha: 0.65)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ListTile(
          onTap: onTap,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
            ),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.muted,
              fontSize: 12,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badgeCount != null)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeCount,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: context.muted,
                size: 14,
              ),
            ],
          ),
        ),
      );
    }

    final String? serverAvatar = user?.avatar?.isNotEmpty == true ? user!.avatar : null;
    final String effectiveAvatarUrl = serverAvatar != null && serverAvatar.startsWith('http')
        ? serverAvatar
        : (serverAvatar != null ? 'http://10.60.43.92:5000$serverAvatar' : '');

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: user == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 28),
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isSmallWidth ? 18 : 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F4C81),
                      Color(0xFF1976D2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1976D2)
                          .withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: CircleAvatar(
                            radius: isSmallWidth ? 40 : 46,
                            backgroundColor: const Color(0xFFE0F2FE),
                            child: ClipOval(
                              child: _isUploading
                                  ? const CircularProgressIndicator()
                                  : (effectiveAvatarUrl.isNotEmpty
                                  ? AppNetworkImage(
                                url: effectiveAvatarUrl,
                                radius: 46,
                                fallbackText: user.name,
                              )
                                  : Text(
                                user.name.isEmpty
                                    ? '?'
                                    : user.name[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F4C81),
                                ),
                              )),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _pickAndUploadImage(context, authProvider),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF0F4C81),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallWidth ? 20 : 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    if (user.phone.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        user.phone,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              user.addresses.isNotEmpty
                                  ? (user.addresses.first.city ??
                                  'Hyderabad, Sindh')
                                  : 'Hyderabad, Sindh, Pakistan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        // 👇 یہاں EditProfileScreen پر جانے کے لیے ڈائریکٹ نیویگیشن لگا دی گئی ہے[cite: 4]
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const Text(
                          'Edit Profile',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0F4C81),
                          padding:
                          const EdgeInsets.symmetric(horizontal: 22),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: statCard(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Cart Items',
                      value: '$cartCount',
                      onTap: () => mainTab.value = 2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: statCard(
                      icon: Icons.location_on_outlined,
                      title: 'Addresses',
                      value: '${user.addresses.length}',
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.addresses),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: statCard(
                      icon: Icons.credit_card_rounded,
                      title: 'Cards',
                      value: '${user.paymentMethods.length}',
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.payments),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              sectionTitle('My Activity'),
              menuItem(
                icon: Icons.receipt_long_outlined,
                title: 'My Orders',
                subtitle: 'Track and view your order history',
                onTap: () => mainTab.value = 3,
              ),
              menuItem(
                icon: Icons.favorite_border_rounded,
                title: 'My Wishlist',
                subtitle: 'Your saved favourite books',
                iconColor: Colors.pinkAccent,
                onTap: () => mainTab.value = 1,
              ),
              menuItem(
                icon: Icons.location_on_outlined,
                title: 'Addresses & Live Location',
                subtitle: 'Manage delivery addresses',
                badgeCount: '${user.addresses.length}',
                onTap: () =>
                    Navigator.pushNamed(context, Routes.addresses),
              ),
              menuItem(
                icon: Icons.credit_card_rounded,
                title: 'Payment Methods',
                subtitle: 'Saved cards & payment options',
                badgeCount: '${user.paymentMethods.length}',
                onTap: () =>
                    Navigator.pushNamed(context, Routes.payments),
              ),
              sectionTitle('Preferences & Support'),
              menuItem(
                icon: Icons.settings_outlined,
                title: 'App Settings',
                subtitle: 'Dark mode, notifications & security',
                onTap: () =>
                    Navigator.pushNamed(context, Routes.settings),
              ),
              menuItem(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'Get assistance with your account',
                onTap: () => _showHelpDialog(context),
              ),
              menuItem(
                icon: Icons.info_outline_rounded,
                title: 'About BookStore',
                subtitle: 'Learn more about our app',
                onTap: () => _showAboutDialog(context),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (await confirmDialog(
                      context,
                      'Logout',
                      'Do you want to logout?',
                      confirm: 'Logout',
                    )) {
                      if (context.mounted) performLogout(context);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'BOOKSTORE • Version 1.0.0',
                  style: TextStyle(
                    color: context.muted.withValues(alpha: 0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}