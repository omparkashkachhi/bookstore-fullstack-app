import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool trailingIcon;
  final bool outlined;
  final Color? color;
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.trailingIcon = false,
    this.outlined = false,
    this.color,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    final label = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null && !trailingIcon) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Flexible(child: Text(text, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
        if (icon != null && trailingIcon) ...[const SizedBox(width: 8), Icon(icon, size: 20)],
      ],
    );

    if (outlined) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: disabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(height),
            foregroundColor: color,
            side: color != null ? BorderSide(color: color!) : null,
          ),
          child: loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : label,
        ),
      );
    }

    return Opacity(
      opacity: disabled ? 0.6 : 1,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: color == null ? AppColors.gradient : null,
          color: color,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [BoxShadow(color: (color ?? AppColors.primary).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(height / 2),
            onTap: disabled ? null : onPressed,
            child: Center(
              child: loading
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : DefaultTextStyle(style: const TextStyle(color: Colors.white), child: IconTheme(data: const IconThemeData(color: Colors.white), child: label)),
            ),
          ),
        ),
      ),
    );
  }
}
