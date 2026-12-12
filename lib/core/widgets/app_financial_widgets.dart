import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

const _tabular = [FontFeature.tabularFigures()];

class AppSpotlightPanel extends StatelessWidget {
  const AppSpotlightPanel({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    this.trailing,
    this.compact = false,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final showIllustration = !compact && !isMobile;
    return Container(
      padding: EdgeInsets.all(
        compact
            ? AppSpace.lg
            : isMobile
            ? AppSpace.xl
            : AppSpace.xxl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.heroAccent.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(icon, size: 16, color: AppColors.heroAccent),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Text(
                      eyebrow.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.heroAccent,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? AppSpace.md : AppSpace.lg),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontSize: isMobile || compact ? 22 : 26,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.heroMuted),
                ),
                if (trailing != null) ...[
                  SizedBox(height: isMobile ? AppSpace.md : AppSpace.lg),
                  trailing!,
                ],
              ],
            ),
          ),
          if (showIllustration) ...[
            const SizedBox(width: 16),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.heroAccent.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(icon, color: AppColors.heroAccent, size: 30),
            ),
          ],
        ],
      ),
    );
  }
}

class AppMetricTile extends StatelessWidget {
  const AppMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.accent = false,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final background = accent ? AppColors.hero : AppColors.surface;
    final foreground = accent ? Colors.white : AppColors.navy;
    final secondary = accent ? AppColors.heroMuted : AppColors.secondaryText;
    return Container(
      padding: EdgeInsets.all(isMobile ? AppSpace.md : AppSpace.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: accent ? AppColors.hero : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: secondary,
                    letterSpacing: .7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (icon != null)
                Icon(
                  icon,
                  size: 16,
                  color: accent ? AppColors.heroAccent : AppColors.blue,
                ),
            ],
          ),
          SizedBox(height: isMobile ? 6 : 8),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              fontFeatures: _tabular,
            ),
          ),
          if (caption != null) ...[
            SizedBox(height: isMobile ? 4 : 5),
            Text(
              caption!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: secondary),
            ),
          ],
        ],
      ),
    );
  }
}

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = AppStatusTone.neutral,
  });

  final String label;
  final IconData? icon;
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final color = switch (tone) {
      AppStatusTone.success => AppColors.success,
      AppStatusTone.warning => AppColors.warning,
      AppStatusTone.error => AppColors.error,
      AppStatusTone.info => AppColors.info,
      AppStatusTone.neutral => AppColors.secondaryText,
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: isMobile ? 5 : 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum AppStatusTone { neutral, success, warning, error, info }

class AppSourceNote extends StatelessWidget {
  const AppSourceNote({
    super.key,
    required this.source,
    required this.caption,
    this.tone = AppStatusTone.info,
    this.compact = false,
  });

  final String source;
  final String caption;
  final AppStatusTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final color = tone == AppStatusTone.warning
        ? AppColors.warning
        : AppColors.info;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact
            ? 8
            : isMobile
            ? 10
            : 12,
        vertical: compact
            ? 5
            : isMobile
            ? 8
            : 10,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: .14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined, size: compact ? 14 : 17, color: color),
          SizedBox(width: compact ? 6 : 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: compact
                    ? Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        height: 1.2,
                      )
                    : Theme.of(context).textTheme.bodySmall,
                children: [
                  TextSpan(
                    text: '$source  ',
                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two or three headline figures in one compact card.
class AppSummaryStrip extends StatelessWidget {
  const AppSummaryStrip(this.items, {super.key});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          for (final (label, value) in items)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Rows in one card, separated by dividers.
class AppRecordCard extends StatelessWidget {
  const AppRecordCard(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    child: rows.isEmpty
        ? const AppEmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: 'Nothing to show for this filter.',
          )
        : Column(
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) const Divider(height: 1, indent: 16),
                row,
              ],
            ],
          ),
  );
}

/// One record: title and details on the left, amount and status on the right.
class AppRecordRow extends StatelessWidget {
  const AppRecordRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.badge,
    this.below,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String amount;
  final Widget? badge;
  final Widget? below;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    onTap: onTap,
    title: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleSmall,
    ),
    subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          amount,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontFeatures: _tabular),
        ),
        ?below,
        if (badge != null) ...[const SizedBox(height: 2), badge!],
      ],
    ),
  );
}

/// Label on the left, value on the right; used for facts lists.
class AppFactRow extends StatelessWidget {
  const AppFactRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.secondaryText)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontFeatures: _tabular,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Empty, filtered-out or not-yet-available content: a tinted icon, a short
/// title, an optional line of help and an optional action.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.message,
    this.actionLabel,
    this.onAction,
    this.primaryAction = true,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// Same as [body]; kept for existing callers.
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Tonal button when true, text button when false.
  final bool primaryAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = body ?? message;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.xxl,
        vertical: AppSpace.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.blue, size: 24),
          ),
          const SizedBox(height: AppSpace.md),
          Text(title, textAlign: TextAlign.center, style: textTheme.titleSmall),
          if (text != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              text,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpace.lg),
            primaryAction
                ? FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  )
                : TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
