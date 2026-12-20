import 'package:material_ui/material_ui.dart';
import 'package:undercoverleague/theme/hextech_colors.dart';

/// The lobby's toggle chip: gold outline when off, filled gold with dark
/// text when on, dimmed when [enabled] is false. [dense] uses the smaller
/// label for long rows of options (tiers, classes, regions).
///
/// Drawn by hand rather than as a Material `FilterChip`, at the same size and
/// spacing (the 30/34 px chip centred in a 40/48 px tap target, the label
/// 18.7 px in): a FilterChip carries four animation controllers, ink, focus
/// and tooltip machinery, and the champion filters build ~40 of them at once,
/// which cost a 30 ms frame on every open and close.
class HextechChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final bool dense;
  final IconData? icon;

  /// A short trailing count ("· 170"), shown next to the label.
  final String? badge;
  final ValueChanged<bool>? onSelected;

  const HextechChip({
    super.key,
    required this.label,
    required this.selected,
    this.enabled = true,
    this.dense = false,
    this.icon,
    this.badge,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hextech = context.hextech;
    final on = selected && enabled;
    final tappable = enabled && onSelected != null;
    final foreground = on
        ? HextechColors.abyss
        : enabled
            ? hextech.accent
            : hextech.textDisabled;
    final style = (dense ? textTheme.labelSmall : textTheme.labelMedium)?.copyWith(color: foreground);
    final chipHeight = dense ? 30.0 : 34.0;
    final targetHeight = dense ? 40.0 : 48.0;

    final chip = Container(
      height: chipHeight,
      // The 1 px border adds to this padding, giving the FilterChip's 18.7.
      padding: EdgeInsets.only(left: icon == null ? 17.7 : 12, right: 17.7),
      decoration: BoxDecoration(
        color: on ? hextech.accent : hextech.panel,
        border: Border.all(color: on ? hextech.accent : hextech.panelBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 9.7),
          ],
          Text.rich(
            TextSpan(
              text: label.toUpperCase(),
              children: [
                if (badge != null)
                  TextSpan(
                    text: ' $badge',
                    style: style?.copyWith(color: on ? HextechColors.abyss.withValues(alpha: 0.7) : hextech.textSecondary),
                  ),
              ],
            ),
            style: style,
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      selected: on,
      enabled: tappable,
      child: MouseRegion(
        cursor: tappable ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tappable ? () => onSelected!(!selected) : null,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: (targetHeight - chipHeight) / 2),
            child: chip,
          ),
        ),
      ),
    );
  }
}

/// A small uppercase, letter-spaced heading over a group of controls.
class HextechSectionLabel extends StatelessWidget {
  final String text;
  final bool enabled;

  const HextechSectionLabel(this.text, {super.key, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final hextech = context.hextech;
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: enabled ? hextech.textSecondary : hextech.textDisabled,
            letterSpacing: 2,
          ),
    );
  }
}
