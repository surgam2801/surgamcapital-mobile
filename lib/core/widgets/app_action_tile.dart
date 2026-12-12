import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class AppActionTile extends StatelessWidget {
  const AppActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.status,
    this.showArrow = true,
    this.compact = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final String? status;
  final bool showArrow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.secondaryText : AppColors.blue;
    return Pressable(
      child: Card(
        margin: compact ? EdgeInsets.zero : null,
        elevation: compact ? 0 : null,
        clipBehavior: Clip.antiAlias,
        shape: compact
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: AppColors.border),
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: compact
                // Compact tiles sit in fixed-height slots and are centred.
                ? const EdgeInsets.symmetric(horizontal: AppSpace.sm)
                : EdgeInsets.all(
                    AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
                        ? AppSpace.md
                        : AppSpace.lg,
                  ),
            child: compact
                ? Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .1),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.xs),
                          child: Icon(icon, color: color, size: 16),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: status == null ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(height: status == null ? null : 1),
                            ),
                            if (status != null)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  status!,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(fontSize: 11, height: 1),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (showArrow) ...[
                        const SizedBox(width: AppSpace.xs),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: color,
                          size: 16,
                        ),
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: color, size: 20),
                          const Spacer(),
                          if (showArrow)
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: color,
                              size: 16,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      if (status != null) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          status!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
