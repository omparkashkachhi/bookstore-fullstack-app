import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../components/custom_button.dart';
import '../../components/custom_textfield.dart';
import '../../components/app_network_image.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _avatar;

  bool _isUploading = false; // 👈 گیلری سے فوٹو اپلوڈنگ کے دوران لوڈنگ انڈیکیٹر کے لیے

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user!;
    _name = TextEditingController(text: u.name);
    _phone = TextEditingController(text: u.phone);
    _email = TextEditingController(text: u.email);
    _avatar = TextEditingController(text: u.avatar ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _avatar.dispose();
    super.dispose();
  }

  // 👇 ڈیوائس گیلری سے تصویر سلیکٹ کر کے سرور پر اپلوڈ کرنے کا فنکشن
  Future<void> _pickAndUploadImage(AuthProvider authProvider) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    setState(() => _isUploading = true);

    try {
      final token = ApiService.instance.token ?? '';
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

        setState(() {
          _avatar.text = uploadedPath; // 👈 کنٹرولر میں پاتھ سیٹ ہو جائے گا تاکہ لائیو پریویو شو ہو
        });

        if (mounted) {
          showSnack(context, 'Profile picture uploaded successfully!');
        }
      } else {
        if (mounted) {
          showSnack(context, 'Failed to upload image', error: true);
        }
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Error: $e', error: true);
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();

    // Pass updated details including avatar to backend via AuthProvider
    final ok = await auth.updateProfile(
      _name.text.trim(),
      _phone.text.trim(),
      avatar: _avatar.text.trim().isNotEmpty ? _avatar.text.trim() : null,
    );

    if (!mounted) return;
    if (ok) {
      // Real-time fetch to ensure UI syncs immediately across the app
      await auth.fetchUserData();
      if (!mounted) return;
      showSnack(context, 'Profile updated successfully in real-time!');
      Navigator.pop(context);
    } else {
      showSnack(context, auth.error ?? 'Update failed', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final loading = context.select<AuthProvider, bool>((a) => a.loading);
    final pad = Responsive.pad(context);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;

    final String? serverAvatar = _avatar.text.trim().isNotEmpty ? _avatar.text.trim() : null;
    final String effectiveAvatarUrl = serverAvatar != null && serverAvatar.startsWith('http')
        ? serverAvatar
        : (serverAvatar != null ? 'http://10.60.43.92:5000$serverAvatar' : '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 16, pad, 28),
        child: ResponsiveCenter(
          maxWidth: 500,
          child: Form(
            key: _form,
            child: Column(
              children: [
                // Live Avatar Preview Header with Gallery Picker Trigger
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: primaryColor.withValues(alpha: 0.15),
                          child: ClipOval(
                            child: _isUploading
                                ? const CircularProgressIndicator()
                                : (effectiveAvatarUrl.isNotEmpty
                                ? AppNetworkImage(
                              url: effectiveAvatarUrl,
                              radius: 46,
                              fallbackText: _name.text,
                            )
                                : Text(
                              _name.text.isNotEmpty ? _name.text[0].toUpperCase() : '?',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            )),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _pickAndUploadImage(authProvider),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: surfaceColor, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Info Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: primaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap the camera icon above to pick a new profile picture from your gallery. Changes will sync in real-time.',
                          style: TextStyle(fontSize: 12.5, color: onSurfaceColor, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),

                // Name Field
                CustomTextField(
                  controller: _name,
                  hint: 'Full Name',
                  icon: Icons.person_outline_rounded,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                const SizedBox(height: 16),

                // Email Field (Disabled for security)
                CustomTextField(
                  controller: _email,
                  hint: 'Email Address',
                  icon: Icons.email_outlined,
                  enabled: false,
                ),
                const SizedBox(height: 16),

                // Phone Field
                CustomTextField(
                  controller: _phone,
                  hint: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 28),

                // Save Button
                CustomButton(
                  text: 'Save Changes',
                  icon: Icons.save_rounded,
                  loading: loading,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}