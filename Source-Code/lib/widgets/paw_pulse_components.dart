import 'package:material_ui/material_ui.dart';

import '../theme/paw_pulse_colors.dart';
import '../theme/paw_pulse_styles.dart';

/// Soft circular icon container used across PawPulse cards and tiles.
class PawPulseIconBadge extends StatelessWidget {
  const PawPulseIconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(PawPulseRadii.md),
      ),
      child: Icon(
        icon,
        size: size * 0.52,
        color: foreground ?? scheme.onPrimaryContainer,
      ),
    );
  }
}

/// Consistent white rounded surface with optional icon, title and subtitle.
class PawPulseCard extends StatelessWidget {
  const PawPulseCard({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(PawPulseSpacing.lg),
    this.child,
    this.onTap,
  });

  final IconData? icon;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Widget? child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null ||
              title != null ||
              subtitle != null ||
              trailing != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  PawPulseIconBadge(icon: icon!),
                  const SizedBox(width: PawPulseSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          style: PawPulseTextStyles.sectionTitle(
                            scheme.onSurface,
                          ),
                        ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            subtitle!,
                            style: PawPulseTextStyles.caption(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          if (icon != null ||
              title != null ||
              subtitle != null ||
              trailing != null)
            if (child != null) const SizedBox(height: PawPulseSpacing.md),
          ?child,
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap != null ? InkWell(onTap: onTap, child: content) : content,
    );
  }
}

/// Pill-shaped teal primary action matching the PawPulse theme.
class PawPulsePrimaryButton extends StatelessWidget {
  const PawPulsePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Section heading with an optional trailing text action.
class PawPulseSectionHeader extends StatelessWidget {
  const PawPulseSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionPressed,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: PawPulseTextStyles.sectionTitle(scheme.onSurface),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onActionPressed, child: Text(actionLabel!)),
      ],
    );
  }
}

/// Compact care highlight tile (icon badge + label + supporting line).
class PawPulseCareTile extends StatelessWidget {
  const PawPulseCareTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final badgeBg = tint ?? scheme.primaryContainer;
    return Container(
      padding: const EdgeInsets.all(PawPulseSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(PawPulseRadii.lg),
        border: Border.all(color: scheme.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PawPulseIconBadge(
            icon: icon,
            size: 40,
            background: badgeBg,
            foreground: tint == PawPulseColors.coralSoft
                ? PawPulseColors.coral
                : scheme.onPrimaryContainer,
          ),
          const SizedBox(height: PawPulseSpacing.sm),
          Text(
            value,
            style: PawPulseTextStyles.brandTitle(scheme.onSurface, 18),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: PawPulseTextStyles.caption(scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
