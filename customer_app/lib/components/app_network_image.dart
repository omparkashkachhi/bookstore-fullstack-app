import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../app/app_config.dart';

/// Network image with cache, loading placeholder and a nice fallback cover.
class AppNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double radius;
  final String? fallbackText;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.radius = 0,
    this.fallbackText,
  });

  // Yeh function check karega ke URL relative hai ya absolute
  String get _formattedUrl {
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url; // Agar pehle se poora URL hai toh wahi use ho ga
    }
    // Agar sirf relative path hai (maslan '/uploads/...'), toh sath AppConfig.rootUrl jor dein
    // Note: AppConfig ke andar rootUrl ya base URL ka variable hona chahiye (jaise 'http://10.60.43.92:5000')
    return '${AppConfig.rootUrl}$url';
  }

  Widget _fallback() => Container(
    width: width,
    height: height,
    alignment: Alignment.center,
    padding: const EdgeInsets.all(8),
    decoration: const BoxDecoration(gradient: AppColors.gradient),
    child: fallbackText == null
        ? const Icon(Icons.menu_book_rounded, color: Colors.white70, size: 36)
        : Text(
      fallbackText!,
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final finalUrl = _formattedUrl; // Yahan formatted URL use hoga

    final child = finalUrl.isEmpty
        ? _fallback()
        : CachedNetworkImage(
      imageUrl: finalUrl,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, __) => Container(
        width: width,
        height: height,
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
      errorWidget: (_, __, ___) => _fallback(),
    );
    return radius > 0 ? ClipRRect(borderRadius: BorderRadius.circular(radius), child: child) : child;
  }
}