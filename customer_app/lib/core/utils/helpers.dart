import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_config.dart';
import '../constants/app_colors.dart';

String money(num v) => '${AppConfig.currency}${v.toStringAsFixed(2)}';

String formatDate(DateTime? d) => d == null ? '' : DateFormat('dd MMM yyyy').format(d.toLocal());
String formatDateTime(DateTime? d) => d == null ? '' : DateFormat('dd MMM yyyy, hh:mm a').format(d.toLocal());

void showSnack(BuildContext context, String message, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: error ? AppColors.danger : AppColors.success,
    duration: const Duration(seconds: 3),
  ));
}

Color statusColor(String status) {
  switch (status) {
    case 'Delivered':
      return AppColors.success;
    case 'Shipped':
    case 'Out for Delivery':
      return AppColors.primaryLight;
    case 'Cancelled':
      return AppColors.danger;
    default:
      return AppColors.warning; // Processing
  }
}

Color hexColor(String hex, {Color fallback = AppColors.primaryLight}) {
  try {
    final h = hex.replaceAll('#', '');
    return Color(int.parse(h.length == 6 ? 'FF$h' : h, radix: 16));
  } catch (_) {
    return fallback;
  }
}

IconData categoryIcon(String key) {
  switch (key) {
    case 'fiction':
      return Icons.auto_stories_rounded;
    case 'science':
      return Icons.science_rounded;
    case 'technology':
      return Icons.computer_rounded;
    case 'selfhelp':
      return Icons.self_improvement_rounded;
    case 'business':
      return Icons.business_center_rounded;
    case 'history':
      return Icons.account_balance_rounded;
    default:
      return Icons.menu_book_rounded;
  }
}

Future<bool> confirmDialog(BuildContext context, String title, String message, {String confirm = 'Yes'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirm, style: const TextStyle(color: AppColors.danger)),
        ),
      ],
    ),
  );
  return r ?? false;
}
