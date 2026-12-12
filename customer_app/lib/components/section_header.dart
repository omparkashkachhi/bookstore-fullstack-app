import 'package:flutter/material.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/context_ext.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
            if (onSeeAll != null)
              InkWell(
                onTap: onSeeAll,
                child: Text('${AppStrings.seeAll} →',
                    style: TextStyle(color: context.primary, fontWeight: FontWeight.w600, fontSize: 13)),
              ),
          ],
        ),
      );
}
