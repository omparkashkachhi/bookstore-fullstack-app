import 'package:flutter/material.dart';
import '../core/utils/context_ext.dart';

class QuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final VoidCallback? onPressed;
  final bool busy;

  const QuantityStepper({
    super.key,
    required this.value,
    this.onChanged,
    this.onPressed,
    this.min = 1,
    this.max = 99,
    this.busy = false,
  });

  Widget _btn(BuildContext c, IconData icon, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: onTap == null ? c.border : c.primary),
      ),
      child: Icon(icon, size: 18, color: onTap == null ? c.muted : c.primary),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _btn(
        context,
        Icons.remove,
        (busy || value <= min) ? null : () {
          if (onChanged != null) onChanged!(value - 1);
          if (onPressed != null) onPressed!();
        },
      ),
      SizedBox(
        width: 36,
        child: Center(
          child: Text(
            '$value',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
      _btn(
        context,
        Icons.add,
        (busy || value >= max) ? null : () {
          if (onChanged != null) onChanged!(value + 1);
          if (onPressed != null) onPressed!();
        },
      ),
    ],
  );
}