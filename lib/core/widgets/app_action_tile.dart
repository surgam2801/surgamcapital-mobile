import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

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
    return Card(
      margin: compact ? EdgeInsets.zero : null,
      elevation: compact ? 0 : null,
      clipBehavior: Clip.antiAlias,
      shape: compact
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: AppColors.border),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
              : EdgeInsets.all(
                  AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
                      ? 10
                      : 12,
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
                        padding: const EdgeInsets.all(3),
                        child: Icon(icon, color: color, size: 13),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: status == null ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  fontSize: 9,
                                  height: 1.05,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                          ),
                          if (status != null)
                            Text(
                              status!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    fontSize: 8,
                                    height: 1,
                                    color: AppColors.secondaryText,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    if (showArrow) ...[
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded, color: color, size: 13),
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
                    const SizedBox(height: 8),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    if (status != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        status!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
